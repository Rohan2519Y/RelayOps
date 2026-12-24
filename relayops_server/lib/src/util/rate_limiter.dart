import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Allows [limit] attempts per key in each [window].
///
/// The count is one row in the database, changed by one statement, so the
/// limit holds however many server instances run, and survives a restart.
/// Expired rows are removed by the sweeper ([cleanUp]).
class AttemptLimiter {
  const AttemptLimiter(
    this.name, {
    required this.limit,
    required this.window,
  });

  final String name;
  final int limit;
  final Duration window;

  /// Records an attempt for [key], or throws when the limit is used up.
  ///
  /// Call it outside a transaction: a rollback would forget the attempt.
  Future<void> acquire(Session session, String key) async {
    final rows = await session.db.unsafeQuery(
      '''
      INSERT INTO rate_limit AS r (key, hits, "resetsAt")
      VALUES (@key, 1, (now() AT TIME ZONE 'utc') + make_interval(secs => @seconds))
      ON CONFLICT (key) DO UPDATE SET
        hits = CASE WHEN r."resetsAt" <= (now() AT TIME ZONE 'utc')
                    THEN 1 ELSE r.hits + 1 END,
        "resetsAt" = CASE WHEN r."resetsAt" <= (now() AT TIME ZONE 'utc')
                          THEN excluded."resetsAt" ELSE r."resetsAt" END
      RETURNING hits
      ''',
      parameters: QueryParameters.named({
        'key': '$name:$key',
        'seconds': window.inSeconds.toDouble(),
      }),
    );
    if ((rows.first.toColumnMap()['hits'] as int) <= limit) return;
    throw RelayException(
      code: RelayErrorCode.rateLimited,
      message: 'Too many attempts. Please wait a few minutes and try again.',
    );
  }

  /// Gives back the latest attempt, so that successful calls do not count.
  Future<void> release(Session session, String key) => session.db.unsafeExecute(
    'UPDATE rate_limit SET hits = greatest(hits - 1, 0) WHERE key = @key',
    parameters: QueryParameters.named({'key': '$name:$key'}),
  );

  static Future<void> cleanUp(Session session) => session.db.unsafeExecute(
    'DELETE FROM rate_limit WHERE "resetsAt" < (now() AT TIME ZONE \'utc\')',
  );
}
