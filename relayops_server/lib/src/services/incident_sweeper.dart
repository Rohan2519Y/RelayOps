import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'assignment_service.dart';
import 'escalation_service.dart';
import 'incident_state_machine.dart';
import 'triage_service.dart';

/// Picks up reports whose triage or assignment did not finish, and tasks whose
/// escalation did not run, so nothing is left behind.
class IncidentSweeper {
  static const stuckAfter = Duration(seconds: 60);
  static const maxRetries = 3;

  /// [triage] and [assign] can be replaced in tests to make a step fail.
  static Future<void> sweep(
    Session session, {
    Future<Object?> Function(Session, int) triage = TriageService.apply,
    Future<Object?> Function(Session, int) assign = AssignmentService.assign,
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
  }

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
