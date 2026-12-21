import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'duplicate_rules.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'triage_rules.dart';

class TriageService {
  static const duplicateWindow = Duration(minutes: 30);

  /// Moves a reported incident to triaged and merges it if it repeats an open
  /// one, in one short transaction. Doing it again, or after a cancellation,
  /// changes nothing.
  static Future<Incident> apply(Session session, int incidentId) async {
    final found = (await Incident.db.findById(session, incidentId))!;
    return EventBus.transaction(session, (transaction, events) async {
      // Reports for one zone are sorted one at a time, so that two reports of
      // the same problem cannot both become originals.
      await Zone.db.lockRows(
        session,
        where: (t) =>
            t.workspaceId.equals(found.workspaceId) &
            t.name.equals(found.zoneName ?? ''),
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
      final incident = await lockIncident(
        session,
        found.workspaceId,
        incidentId,
        transaction,
      );
      if (incident.status != IncidentStatus.reported) return incident;

      final categories = await Category.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(incident.workspaceId) &
            t.isActive.equals(true),
        orderBy: (t) => t.id,
        transaction: transaction,
      );
      final result = triageText(incident.rawText, categories);
      final triaged = await IncidentStateMachine.transition(
        session,
        incident.copyWith(
          categoryKey: result.categoryKey,
          priority: result.priority,
          requiredSkills: result.requiredSkills,
          summary: result.summary,
          triageSource: TriageSource.rules,
        ),
        IncidentStatus.triaged,
        eventType: 'triaged',
        message: 'Triage rules applied',
        publishAs: 'incident_triaged',
        transaction: transaction,
        events: events,
      );
      return _mergeDuplicate(session, triaged, transaction, events);
    });
  }

  static Future<Incident> _mergeDuplicate(
    Session session,
    Incident incident,
    Transaction transaction,
    Events events,
  ) async {
    final since = incident.createdAt.subtract(duplicateWindow);
    final candidates = await Incident.db.find(
      session,
      where: (t) =>
          t.workspaceId.equals(incident.workspaceId) &
          t.zoneName.equals(incident.zoneName) &
          t.categoryKey.equals(incident.categoryKey) &
          (t.createdAt > since) &
          t.duplicateOfId.equals(null) &
          t.status.inSet({
            IncidentStatus.triaged,
            IncidentStatus.assigned,
            IncidentStatus.accepted,
            IncidentStatus.inProgress,
            IncidentStatus.resolved,
          }) &
          t.id.notEquals(incident.id!),
      orderBy: (t) => t.id,
      limit: 20,
      transaction: transaction,
    );
    final match = candidates
        .where(
          (other) => looksSame(
            text: incident.rawText,
            skills: incident.requiredSkills,
            otherText: other.rawText,
            otherSkills: other.requiredSkills,
          ),
        )
        .firstOrNull;
    if (match == null) return incident;

    final original = await lockIncident(
      session,
      incident.workspaceId,
      match.id!,
      transaction,
    );
    // It may have been closed while this report waited for the lock.
    if (original.status == IncidentStatus.cancelled ||
        original.status == IncidentStatus.verified) {
      return incident;
    }
    final merged = await Incident.db.updateRow(
      session,
      incident.copyWith(duplicateOfId: original.id),
      transaction: transaction,
    );
    final counted = await Incident.db.updateRow(
      session,
      original.copyWith(duplicateCount: original.duplicateCount + 1),
      transaction: transaction,
    );
    await IncidentStateMachine.record(
      session,
      merged,
      eventType: 'duplicate_merged',
      message: 'Already reported and being handled (report #${original.id})',
      transaction: transaction,
    );
    await IncidentStateMachine.record(
      session,
      counted,
      eventType: 'duplicate_merged',
      message: 'Reported again (report #${incident.id})',
      transaction: transaction,
    );
    events
      ..add(EventBus.about('duplicate_merged', merged))
      ..add(EventBus.about('duplicate_merged', counted));
    return merged;
  }
}
