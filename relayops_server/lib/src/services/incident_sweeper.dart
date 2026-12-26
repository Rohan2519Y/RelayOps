import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seed/demo_seed.dart';
import '../util/rate_limiter.dart';
import 'assignment_service.dart';
import 'escalation_service.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'notifier.dart';
import 'targets.dart';
import 'triage_service.dart';

/// Picks up reports whose triage or assignment did not finish, and tasks whose
/// escalation did not run, so nothing is left behind. Also raises the alarm
/// when a report passes its target time.
///
/// Safe with several server instances: each sweep runs under a Postgres
/// advisory lock, so one instance sweeps at a time and the others skip that
/// tick instead of repeating the same work.
class IncidentSweeper {
  static const stuckAfter = Duration(seconds: 60);
  static const maxRetries = 3;

  /// Identifies the sweep to Postgres. Not tied to any row.
  static const _lockKey = 7301;

  /// Returns false when another instance is sweeping right now.
  ///
  /// [triage] and [assign] can be replaced in tests to make a step fail.
  static Future<bool> sweep(
    Session session, {
    Future<Object?> Function(Session, int) triage = TriageService.apply,
    Future<Object?> Function(Session, int) assign = AssignmentService.assign,
    DateTime? now,
  }) => session.db.transaction((transaction) async {
    // Held until this transaction ends, even if the sweep throws. The work
    // below uses its own transactions, so nothing it touches is blocked.
    final rows = await session.db.unsafeQuery(
      'SELECT pg_try_advisory_xact_lock(@key) AS got',
      parameters: QueryParameters.named({'key': _lockKey}),
      transaction: transaction,
    );
    if (rows.first.toColumnMap()['got'] != true) return false;
    await AttemptLimiter.cleanUp(session);
    await Notice.db.deleteWhere(
      session,
      where: (t) =>
          t.createdAt < (now ?? DateTime.now()).subtract(Notifier.keepFor),
    );
    await _sweepOnce(session, triage: triage, assign: assign, now: now);
    try {
      await DemoSeed.resetIfQuiet(session, now: now);
    } catch (error, stackTrace) {
      // The demo must never get in the way of real work.
      session.log(
        'The demo was not reset',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
    return true;
  });

  static Future<void> _sweepOnce(
    Session session, {
    required Future<Object?> Function(Session, int) triage,
    required Future<Object?> Function(Session, int) assign,
    DateTime? now,
  }) async {
    final time = now ?? DateTime.now();
    final cutoff = time.subtract(stuckAfter);
    final stuck = await Incident.db.find(
      session,
      where: (t) =>
          t.status.inSet({IncidentStatus.reported, IncidentStatus.triaged}) &
          (t.updatedAt < cutoff) &
          t.duplicateOfId.equals(null) &
          t.needsManualAssignment.equals(false),
      orderBy: (t) => t.createdAt,
      limit: 50,
    );
    for (final incident in stuck) {
      try {
        if (incident.status == IncidentStatus.reported) {
          await triage(session, incident.id!);
        }
        await assign(session, incident.id!);
      } catch (error, stackTrace) {
        session.log(
          'Retry failed for incident ${incident.id}',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
        await _countFailure(session, incident);
      }
    }

    final overdue = await Task.db.find(
      session,
      where: (t) =>
          t.status.equals(TaskStatus.pending) & (t.acceptDeadline < time),
      orderBy: (t) => t.id,
      limit: 50,
    );
    for (final task in overdue) {
      await EscalationService.timeOut(session, task.id!, now: time);
    }

    final late = await Incident.db.find(
      session,
      where: (t) => _isLate(t, time),
      orderBy: (t) => t.dueAt,
      limit: 100,
    );
    for (final incident in late) {
      try {
        await _markOverdue(session, incident, time);
      } catch (error, stackTrace) {
        // The next sweep tries again.
        session.log(
          'Incident ${incident.id} was not marked overdue',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  static Expression _isLate(IncidentTable t, DateTime time) =>
      t.status.inSet(openIncidentStatuses) &
      (t.dueAt < time) &
      t.overdueAt.equals(null) &
      t.duplicateOfId.equals(null);

  /// Tells the admins and the assignee, once. `updatedAt` stays as it is,
  /// because nobody worked on the report.
  static Future<void> _markOverdue(
    Session session,
    Incident found,
    DateTime time,
  ) => EventBus.transaction(session, (transaction, events) async {
    final incident = await Incident.db.findFirstRow(
      session,
      // Checked again under the lock: it may just have been resolved.
      where: (t) => t.id.equals(found.id!) & _isLate(t, time),
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    );
    if (incident == null) return;
    final marked = await Incident.db.updateRow(
      session,
      incident.copyWith(overdueAt: time),
      transaction: transaction,
    );
    await IncidentStateMachine.record(
      session,
      marked,
      eventType: 'overdue',
      message: 'Past its target time. The admins were told.',
      transaction: transaction,
    );
    events.add(EventBus.about('overdue', marked));
    await Notifier.tell(
      session,
      marked,
      NoticeType.overdue,
      admins: true,
      members: {?marked.assignedMemberId},
      transaction: transaction,
      events: events,
    );
  });

  /// After [maxRetries] an admin has to look at it.
  static Future<void> _countFailure(Session session, Incident stuck) =>
      session.db.transaction((transaction) async {
        final incident = await lockIncident(
          session,
          stuck.workspaceId,
          stuck.id!,
          transaction,
        );
        final retries = incident.sweeperRetryCount + 1;
        final giveUp = retries >= maxRetries;
        await Incident.db.updateRow(
          session,
          incident.copyWith(
            sweeperRetryCount: retries,
            needsManualAssignment: giveUp,
          ),
          transaction: transaction,
        );
        if (!giveUp) return;
        await IncidentStateMachine.record(
          session,
          incident,
          eventType: 'escalated',
          message: 'Could not be sorted or assigned automatically',
          transaction: transaction,
        );
      });
}
