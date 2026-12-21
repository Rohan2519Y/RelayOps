import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'assignment_service.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'task_service.dart';

/// Takes back tasks that were not accepted in time.
class EscalationService {
  /// Safe to call any number of times, and after the task was accepted,
  /// declined or cancelled: only an overdue pending task changes.
  static Future<void> timeOut(
    Session session,
    int taskId, {
    DateTime? now,
  }) async {
    final found = await Task.db.findById(session, taskId);
    if (found == null) return;
    final timedOut = await EventBus.transaction(session, (
      transaction,
      events,
    ) async {
      final incident = await lockIncident(
        session,
        found.workspaceId,
        found.incidentId,
        transaction,
      );
      final task = (await Task.db.findById(
        session,
        taskId,
        transaction: transaction,
      ))!;
      if (task.status != TaskStatus.pending ||
          task.acceptDeadline.isAfter(now ?? DateTime.now()) ||
          incident.status != IncidentStatus.assigned) {
        return false;
      }
      await returnToQueue(
        session,
        incident,
        task,
        as: TaskStatus.timedOut,
        eventType: 'timed_out',
        message: 'Not accepted in time',
        publishAs: 'task_timed_out',
        transaction: transaction,
        events: events,
      );
      return true;
    });
    if (timedOut) await AssignmentService.assign(session, found.incidentId);
  }
}
