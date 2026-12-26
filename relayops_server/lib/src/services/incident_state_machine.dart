import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'event_bus.dart';
import 'notifier.dart';
import 'workspace_guard.dart';

/// Reads an incident of [workspaceId] and locks its row, so that two changes
/// to it cannot overwrite each other.
Future<Incident> lockIncident(
  Session session,
  int workspaceId,
  int incidentId,
  Transaction transaction,
) async {
  final incident = await Incident.db.findFirstRow(
    session,
    where: (t) => t.id.equals(incidentId) & t.workspaceId.equals(workspaceId),
    lockMode: LockMode.forUpdate,
    transaction: transaction,
  );
  if (incident == null) throw WorkspaceGuard.notFound('Incident');
  return incident;
}

/// The only place where an incident's status changes (PROMPT.md section 9).
class IncidentStateMachine {
  static const _allowed = <IncidentStatus, Set<IncidentStatus>>{
    IncidentStatus.reported: {IncidentStatus.triaged, IncidentStatus.cancelled},
    IncidentStatus.triaged: {IncidentStatus.assigned, IncidentStatus.cancelled},
    IncidentStatus.assigned: {
      IncidentStatus.accepted,
      IncidentStatus.triaged,
      IncidentStatus.cancelled,
    },
    IncidentStatus.accepted: {
      IncidentStatus.inProgress,
      IncidentStatus.triaged,
      IncidentStatus.cancelled,
    },
    IncidentStatus.inProgress: {
      IncidentStatus.resolved,
      IncidentStatus.triaged,
      IncidentStatus.cancelled,
    },
    IncidentStatus.resolved: {
      IncidentStatus.verified,
      IncidentStatus.inProgress,
    },
    // Only an admin reopens these (reopenIncident).
    IncidentStatus.verified: {IncidentStatus.triaged},
    IncidentStatus.rejected: {},
    IncidentStatus.cancelled: {IncidentStatus.triaged},
  };

  static bool isAllowed(IncidentStatus from, IncidentStatus to) =>
      _allowed[from]!.contains(to);

  /// Saves [incident] with its new status and a timeline entry. The caller
  /// holds a lock on the incident row, and passes other field changes already
  /// applied to [incident]. The event is named [publishAs], or [eventType].
  static Future<Incident> transition(
    Session session,
    Incident incident,
    IncidentStatus to, {
    required String eventType,
    required String message,
    required Transaction transaction,
    required Events events,
    int? actorMemberId,
    String? publishAs,
    int? memberId,
    int? taskId,
  }) async {
    final from = incident.status;
    if (!isAllowed(from, to)) {
      throw RelayException(
        code: RelayErrorCode.conflict,
        message: 'This incident has already moved on. Refresh and try again.',
      );
    }
    final updated = await Incident.db.updateRow(
      session,
      incident.copyWith(status: to, updatedAt: DateTime.now()),
      transaction: transaction,
    );
    await record(
      session,
      updated,
      eventType: eventType,
      message: message,
      actorMemberId: actorMemberId,
      from: from,
      to: to,
      transaction: transaction,
    );
    events.add(
      EventBus.about(
        publishAs ?? eventType,
        updated,
        memberId: memberId,
        taskId: taskId,
      ),
    );
    await Notifier.onTransition(
      session,
      updated,
      eventType,
      message: message,
      actorMemberId: actorMemberId,
      affectedMemberId: memberId,
      transaction: transaction,
      events: events,
    );
    return updated;
  }

  /// A timeline entry. Without [actorMemberId] the system did it.
  static Future<void> record(
    Session session,
    Incident incident, {
    required String eventType,
    required String message,
    required Transaction transaction,
    int? actorMemberId,
    IncidentStatus? from,
    IncidentStatus? to,
  }) => TimelineEvent.db.insertRow(
    session,
    TimelineEvent(
      workspaceId: incident.workspaceId,
      incidentId: incident.id!,
      actorMemberId: actorMemberId,
      actorType: actorMemberId == null ? ActorType.system : ActorType.user,
      fromStatus: from,
      toStatus: to,
      eventType: eventType,
      message: message,
    ),
    transaction: transaction,
  );
}
