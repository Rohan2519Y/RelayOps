import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/assignment_service.dart';
import '../services/event_bus.dart';
import '../services/incident_state_machine.dart';
import '../services/task_service.dart';
import '../services/workspace_guard.dart';
import '../util/validators.dart';

/// What a responder does with their own tasks.
class TaskEndpoint extends Endpoint {
  static const maxNoteLength = 500;

  @override
  bool get requireLogin => true;

  /// The caller's open tasks, or with [history] their latest closed ones.
  Future<List<TaskItem>> myTasks(
    Session session,
    int workspaceId, {
    bool? history,
  }) async {
    final member = await WorkspaceGuard.requireRole(session, workspaceId, {
      MemberRole.responder,
    });
    final tasks = await Task.db.find(
      session,
      where: (t) {
        final open = t.status.inSet(openTaskStatuses);
        return t.workspaceId.equals(workspaceId) &
            t.assigneeMemberId.equals(member.id!) &
            (history == true ? t.status.equals(TaskStatus.completed) : open);
      },
      orderBy: (t) => t.id.desc(),
      limit: 30,
    );
    if (tasks.isEmpty) return [];
    final incidents = await Incident.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          t.id.inSet({for (final task in tasks) task.incidentId}),
    );
    final byId = {for (final incident in incidents) incident.id!: incident};
    return [
      for (final task in tasks)
        TaskItem(task: task, incident: byId[task.incidentId]!),
    ];
  }

  /// Takes on a new task, before its deadline passes.
  Future<void> acceptTask(Session session, int workspaceId, int taskId) =>
      _act(session, workspaceId, taskId, (member, incident, task, tx, events) {
        _require(task.status == TaskStatus.pending);
        if (task.acceptDeadline.isBefore(DateTime.now())) {
          throw RelayException(
            code: RelayErrorCode.conflict,
            message: 'The time to accept this task has run out.',
          );
        }
        return _move(
          session,
          member,
          incident,
          task.copyWith(
            status: TaskStatus.accepted,
            acceptedAt: DateTime.now(),
          ),
          IncidentStatus.accepted,
          from: task.status,
          eventType: 'accepted',
          message: 'Accepted',
          publishAs: 'task_accepted',
          transaction: tx,
          events: events,
        );
      });

  /// Hands the incident to the next responder.
  Future<void> declineTask(
    Session session,
    int workspaceId,
    int taskId,
    String reason,
  ) async {
    final why = reason.trim();
    if (why.length > maxNoteLength) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'The reason can be at most $maxNoteLength characters.',
      );
    }
    final incidentId = await _act(
      session,
      workspaceId,
      taskId,
      (member, incident, task, tx, events) {
        _require(task.status == TaskStatus.pending);
        return returnToQueue(
          session,
          incident,
          task,
          as: TaskStatus.declined,
          eventType: 'declined',
          message: why.isEmpty ? 'Declined' : 'Declined: $why',
          publishAs: 'task_declined',
          actorMemberId: member.id,
          transaction: tx,
          events: events,
        );
      },
    );
    await AssignmentService.assign(session, incidentId);
  }

  /// Says that work on an accepted task has begun.
  Future<void> startTask(Session session, int workspaceId, int taskId) =>
      _act(session, workspaceId, taskId, (member, incident, task, tx, events) {
        _require(task.status == TaskStatus.accepted);
        return _move(
          session,
          member,
          incident,
          task.copyWith(
            status: TaskStatus.inProgress,
            startedAt: DateTime.now(),
          ),
          IncidentStatus.inProgress,
          from: task.status,
          eventType: 'started',
          message: 'Work started',
          publishAs: 'status_changed',
          transaction: tx,
          events: events,
        );
      });

  /// Finishes the work and hands it in for checking.
  ///
  /// Needs at least one proof photo, attached beforehand.
  Future<void> resolveTask(
    Session session,
    int workspaceId,
    int taskId,
    String note,
  ) {
    final text = requireText(
      note,
      field: 'The note',
      minLength: 3,
      maxLength: maxNoteLength,
    );
    return _act(session, workspaceId, taskId, (
      member,
      incident,
      task,
      tx,
      events,
    ) async {
      _require(task.status == TaskStatus.inProgress);
      if (task.proofPhotoUrls.isEmpty) {
        throw RelayException(
          code: RelayErrorCode.invalidInput,
          message: 'Add a proof photo first.',
        );
      }
      await _move(
        session,
        member,
        incident.copyWith(resolvedAt: DateTime.now()),
        task.copyWith(
          status: TaskStatus.completed,
          completedAt: DateTime.now(),
          resolutionNote: text,
        ),
        IncidentStatus.resolved,
        from: task.status,
        eventType: 'resolved',
        message: 'Resolved: $text',
        publishAs: 'resolved',
        transaction: tx,
        events: events,
      );
    });
  }

  /// Saves the task, recounts the responder's work and moves the incident.
  Future<void> _move(
    Session session,
    WorkspaceMember member,
    Incident incident,
    Task task,
    IncidentStatus to, {
    required TaskStatus from,
    required String eventType,
    required String message,
    required String publishAs,
    required Transaction transaction,
    required Events events,
  }) async {
    await Task.db.updateRow(session, task, transaction: transaction);
    // The counter holds open tasks; accepting or starting keeps a task open,
    // so it only needs counting again when a task opens or closes.
    if (openTaskStatuses.contains(from) !=
        openTaskStatuses.contains(task.status)) {
      await refreshTaskCount(session, member.id!, transaction);
    }
    await IncidentStateMachine.transition(
      session,
      incident,
      to,
      eventType: eventType,
      message: message,
      publishAs: publishAs,
      actorMemberId: member.id,
      taskId: task.id,
      transaction: transaction,
      events: events,
    );
  }

  /// Runs [change] on a task that is the caller's own, with its incident
  /// locked. Anyone else's task is "not found". Returns the incident id.
  Future<int> _act(
    Session session,
    int workspaceId,
    int taskId,
    Future<void> Function(
      WorkspaceMember member,
      Incident incident,
      Task task,
      Transaction transaction,
      Events events,
    )
    change,
  ) async {
    final member = await WorkspaceGuard.requireRole(session, workspaceId, {
      MemberRole.responder,
    });
    Future<Task> ownTask([Transaction? transaction]) async {
      final task = await Task.db.findFirstRow(
        session,
        where: (t) =>
            t.id.equals(taskId) &
            t.workspaceId.equals(workspaceId) &
            t.assigneeMemberId.equals(member.id!),
        transaction: transaction,
      );
      if (task == null) throw WorkspaceGuard.notFound('Task');
      return task;
    }

    final incidentId = (await ownTask()).incidentId;
    await EventBus.transaction(session, (transaction, events) async {
      final incident = await lockIncident(
        session,
        workspaceId,
        incidentId,
        transaction,
      );
      await change(
        member,
        incident,
        await ownTask(transaction),
        transaction,
        events,
      );
    });
    return incidentId;
  }

  static void _require(bool condition) {
    if (!condition) {
      throw RelayException(
        code: RelayErrorCode.conflict,
        message: 'This task has already moved on. Refresh and try again.',
      );
    }
  }
}
