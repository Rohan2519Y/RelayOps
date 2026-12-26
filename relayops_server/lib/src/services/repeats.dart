import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'event_bus.dart';
import 'notifier.dart';

/// Finds problems that keep coming back: the same category in the same zone.
/// Merged and cancelled reports do not count, nor does the "general" category,
/// which says nothing about the cause.
class Repeats {
  static const window = Duration(days: 30);
  static const threshold = 3;
  static const _uncategorized = 'general';

  /// Told at the third report, then at every fifth, so it stays news.
  static bool isNews(int count) =>
      count == threshold || (count > threshold && count % 5 == 0);

  /// Tells the admins when a new, not merged [incident] makes it a pattern.
  static Future<void> check(
    Session session,
    Incident incident,
    Transaction transaction,
    Events events,
  ) async {
    final category = incident.categoryKey;
    final zone = incident.zoneName;
    if (incident.duplicateOfId != null ||
        zone == null ||
        category == null ||
        category == _uncategorized) {
      return;
    }
    final since = DateTime.now().subtract(window);
    final count = await Incident.db.count(
      session,
      where: (t) =>
          t.workspaceId.equals(incident.workspaceId) &
          t.zoneName.equals(zone) &
          t.categoryKey.equals(category) &
          (t.createdAt > since) &
          t.duplicateOfId.equals(null) &
          t.status.notEquals(IncidentStatus.cancelled),
      transaction: transaction,
    );
    if (!isNews(count)) return;
    await Notifier.tell(
      session,
      incident,
      NoticeType.repeatProblem,
      admins: true,
      detail: describe(zone, count),
      transaction: transaction,
      events: events,
    );
  }

  static String describe(String zone, int count) =>
      '$count reports in $zone in ${window.inDays} days';

  /// The problems that came back most often, for the analytics screen.
  static Future<List<RepeatProblem>> list(
    Session session,
    int workspaceId,
  ) async {
    final rows = await session.db.unsafeQuery(
      '''
      SELECT "zoneName" AS zone, "categoryKey" AS category, count(*) AS n
      FROM incident
      WHERE "workspaceId" = @workspace AND "createdAt" > @since
        AND "zoneName" IS NOT NULL AND "categoryKey" <> @general
        AND "duplicateOfId" IS NULL AND status <> 'cancelled'
      GROUP BY 1, 2
      HAVING count(*) >= @threshold
      ORDER BY n DESC, zone, category
      LIMIT 5
      ''',
      parameters: QueryParameters.named({
        'workspace': workspaceId,
        'since': DateTime.now().toUtc().subtract(window),
        'general': _uncategorized,
        'threshold': threshold,
      }),
    );
    return [
      for (final row in rows)
        if (row.toColumnMap() case final found)
          RepeatProblem(
            zoneName: found['zone'] as String,
            categoryKey: found['category'] as String,
            count: found['n'] as int,
          ),
    ];
  }
}
