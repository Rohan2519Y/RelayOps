import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'targets.dart';

/// "Me too": people with the same problem join a report instead of filing it
/// again.
class SupportService {
  static const _listed = 5;

  /// Every this many people raise the priority by one step.
  static const raiseEvery = 3;

  /// Never up to critical: that is for danger, not for popularity.
  static Priority raised(Priority priority) => switch (priority) {
    Priority.low => Priority.medium,
    Priority.medium => Priority.high,
    Priority.high || Priority.critical => priority,
  };

  /// Open reports in [zoneName] that [member] is not part of yet, or has
  /// joined. Their own, and those theirs was merged into, are left out.
  static Future<List<NearbyProblem>> nearby(
    Session session,
    WorkspaceMember member,
    String zoneName,
  ) async {
    final rows = await session.db.unsafeQuery(
      '''
      SELECT i.id, i.title, i."categoryKey" AS category, i.status,
             1 + i."duplicateCount" + i."supportCount" AS people,
             EXISTS (SELECT 1 FROM incident_support s
               WHERE s."incidentId" = i.id AND s."memberId" = @member) AS joined
      FROM incident i
      WHERE i."workspaceId" = @workspace AND i."zoneName" = @zone
        AND i.status = ANY(@open) AND i."duplicateOfId" IS NULL
        AND i."reporterMemberId" <> @member
        AND NOT EXISTS (SELECT 1 FROM incident d
          WHERE d."workspaceId" = @workspace AND d."reporterMemberId" = @member
            AND d."duplicateOfId" = i.id)
      ORDER BY people DESC, i.id DESC
      LIMIT $_listed
      ''',
      parameters: QueryParameters.named({
        'workspace': member.workspaceId,
        'zone': zoneName,
        'member': member.id,
        'open': [for (final status in openIncidentStatuses) status.name],
      }),
    );
    return [
      for (final row in rows)
        if (row.toColumnMap() case final found)
          NearbyProblem(
            incidentId: found['id'] as int,
            title: found['title'] as String,
            categoryKey: found['category'] as String?,
            status: IncidentStatus.values.byName(found['status'] as String),
            people: found['people'] as int,
            joined: found['joined'] as bool,
          ),
    ];
  }

  /// Adds [member] to the report. Doing it again changes nothing. Returns how
  /// many people have the problem now.
  static Future<int> join(
    Session session,
    WorkspaceMember member,
    int incidentId,
  ) => EventBus.transaction(session, (transaction, events) async {
    final incident = await lockIncident(
      session,
      member.workspaceId,
      incidentId,
      transaction,
    );
    int people(Incident i) => 1 + i.duplicateCount + i.supportCount;
    if (incident.duplicateOfId != null ||
        !openIncidentStatuses.contains(incident.status)) {
      throw RelayException(
        code: RelayErrorCode.conflict,
        message: 'This problem is already closed. Please report it again.',
      );
    }
    if (incident.reporterMemberId == member.id) return people(incident);
    // The incident is locked, so nobody can join twice at the same moment.
    final joined = await IncidentSupport.db.findFirstRow(
      session,
      where: (t) =>
          t.incidentId.equals(incidentId) & t.memberId.equals(member.id!),
      transaction: transaction,
    );
    if (joined != null) return people(incident);
    await IncidentSupport.db.insertRow(
      session,
      IncidentSupport(
        workspaceId: member.workspaceId,
        incidentId: incidentId,
        memberId: member.id!,
      ),
      transaction: transaction,
    );

    final count = incident.supportCount + 1;
    final priority = count % raiseEvery == 0
        ? raised(incident.priority)
        : incident.priority;
    final updated = await Incident.db.updateRow(
      session,
      Targets.apply(
        incident,
        priority,
      ).copyWith(supportCount: count, updatedAt: DateTime.now()),
      transaction: transaction,
    );
    await IncidentStateMachine.record(
      session,
      updated,
      eventType: 'supported',
      message: 'Has this problem too',
      actorMemberId: member.id,
      transaction: transaction,
    );
    if (priority != incident.priority) {
      await IncidentStateMachine.record(
        session,
        updated,
        eventType: 'priority_raised',
        message:
            'Priority raised to ${priority.name}: '
            '${people(updated)} people have this problem',
        transaction: transaction,
      );
    }
    events.add(EventBus.about('incident_supported', updated));
    return people(updated);
  });
}
