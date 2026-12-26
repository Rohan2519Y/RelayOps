import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'duplicate_rules.dart';
import 'event_bus.dart';
import 'incident_state_machine.dart';
import 'notifier.dart';
import 'repeats.dart';
import 'targets.dart';
import 'server_cache.dart';
import 'triage_rules.dart';

class TriageService {
  static const duplicateWindow = Duration(minutes: 30);

  /// Moves a reported incident to triaged and merges it if it repeats an open
  /// one, in one short transaction. Doing it again, or after a cancellation,
  /// changes nothing. New reports are triaged as they are saved (see
  /// [createTriaged]); this is for the sweeper and older rows.
  static Future<Incident> apply(Session session, int incidentId) async {
    final found = (await Incident.db.findById(session, incidentId))!;
    final categories = await activeCategories(session, found.workspaceId);
    final result = triageText(found.rawText, categories);
    return EventBus.transaction(session, (transaction, events) async {
      await lockSorting(
        session,
        found.workspaceId,
        found.zoneName,
        result.categoryKey,
        transaction,
      );
      final incident = await lockIncident(
        session,
        found.workspaceId,
        incidentId,
        transaction,
      );
      if (incident.status != IncidentStatus.reported) return incident;
      final triaged = await IncidentStateMachine.transition(
        session,
        incident.copyWith(
          categoryKey: result.categoryKey,
          priority: result.priority,
          requiredSkills: result.requiredSkills,
          summary: result.summary,
          triageSource: TriageSource.rules,
          dueAt: Targets.dueAt(incident.createdAt, result.priority),
        ),
        IncidentStatus.triaged,
        eventType: 'triaged',
        message: 'Triage rules applied',
        publishAs: 'incident_triaged',
        transaction: transaction,
        events: events,
      );
      final sorted = await _mergeDuplicate(
        session,
        triaged,
        transaction,
        events,
      );
      await _tellIfCritical(session, sorted, transaction, events);
      await Repeats.check(session, sorted, transaction, events);
      return sorted;
    });
  }

  /// Saves a new report already triaged, and merged if it repeats an open one,
  /// in one transaction. The rules only read the text, so they run before it.
  /// The timeline still shows both steps: reported, then triaged.
  static Future<Incident> createTriaged(
    Session session,
    Incident draft, {
    required int actorMemberId,
  }) async {
    final categories = await activeCategories(session, draft.workspaceId);
    final result = triageText(draft.rawText, categories);
    return EventBus.transaction(session, (transaction, events) async {
      await lockSorting(
        session,
        draft.workspaceId,
        draft.zoneName,
        result.categoryKey,
        transaction,
      );
      final saved = await Incident.db.insertRow(
        session,
        draft.copyWith(
          status: IncidentStatus.triaged,
          categoryKey: result.categoryKey,
          priority: result.priority,
          requiredSkills: result.requiredSkills,
          summary: result.summary,
          triageSource: TriageSource.rules,
          dueAt: Targets.dueAt(draft.createdAt, result.priority),
        ),
        transaction: transaction,
      );
      TimelineEvent entry({
        required String type,
        required String message,
        int? actor,
        IncidentStatus? from,
        required IncidentStatus to,
      }) => TimelineEvent(
        workspaceId: saved.workspaceId,
        incidentId: saved.id!,
        actorMemberId: actor,
        actorType: actor == null ? ActorType.system : ActorType.user,
        fromStatus: from,
        toStatus: to,
        eventType: type,
        message: message,
      );
      await TimelineEvent.db.insert(session, [
        entry(
          type: 'created',
          message: 'Reported in ${saved.zoneName}',
          actor: actorMemberId,
          to: IncidentStatus.reported,
        ),
        entry(
          type: 'triaged',
          message: 'Triage rules applied',
          from: IncidentStatus.reported,
          to: IncidentStatus.triaged,
        ),
      ], transaction: transaction);
      events
        ..add(EventBus.about('incident_created', saved))
        ..add(EventBus.about('incident_triaged', saved));
      final sorted = await _mergeDuplicate(session, saved, transaction, events);
      await _tellIfCritical(session, sorted, transaction, events);
      await Repeats.check(session, sorted, transaction, events);
      return sorted;
    });
  }

  /// Admins hear about every new critical problem, but not about each person
  /// who reports it again.
  static Future<void> _tellIfCritical(
    Session session,
    Incident incident,
    Transaction transaction,
    Events events,
  ) async {
    if (incident.priority != Priority.critical ||
        incident.duplicateOfId != null) {
      return;
    }
    await Notifier.tell(
      session,
      incident,
      NoticeType.criticalReport,
      admins: true,
      actorMemberId: incident.reporterMemberId,
      transaction: transaction,
      events: events,
    );
  }

  static Future<List<Category>> activeCategories(
    Session session,
    int workspaceId,
  ) async => (await ServerCache.rules(session, workspaceId)).categories;

  /// Reports that could be duplicates of each other (same zone and category)
  /// are sorted one at a time, so two reports of the same problem cannot both
  /// become originals. Reports of other kinds go on in parallel. The lock is a
  /// Postgres transaction lock, so it needs no row and ends with the
  /// transaction, and every server instance sees it.
  static Future<void> lockSorting(
    Session session,
    int workspaceId,
    String? zoneName,
    String? categoryKey,
    Transaction transaction,
  ) => session.db.unsafeExecute(
    'SELECT pg_advisory_xact_lock(@workspace, @kind)',
    parameters: QueryParameters.named({
      'workspace': workspaceId,
      'kind': sortingKey(zoneName, categoryKey),
    }),
    transaction: transaction,
  );

  /// A stable 32-bit hash (FNV-1a) of zone and category, the same in every
  /// process, as a signed int for Postgres.
  static int sortingKey(String? zoneName, String? categoryKey) {
    var hash = 0x811c9dc5;
    for (final unit
        in '${zoneName ?? ''}\u0000${categoryKey ?? ''}'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash >= 0x80000000 ? hash - 0x100000000 : hash;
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
      incident.copyWith(
        duplicateOfId: original.id,
        updatedAt: DateTime.now(),
      ),
      transaction: transaction,
    );
    final counted = await Incident.db.updateRow(
      session,
      original.copyWith(
        duplicateCount: original.duplicateCount + 1,
        updatedAt: DateTime.now(),
      ),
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
