import 'package:relayops_server/src/generated/protocol.dart';
import 'package:relayops_server/src/util/rate_limiter.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'workflow_test.dart' show throwsRelay;

void main() {
  withServerpod(
    'Given a limit of three',
    (sessionBuilder, _) {
      const limiter = AttemptLimiter(
        'test',
        limit: 3,
        window: Duration(minutes: 1),
      );
      final blocked = throwsRelay(RelayErrorCode.rateLimited);

      tearDown(
        () => RateLimit.db.deleteWhere(
          sessionBuilder.build(),
          where: (t) => t.key.like('test:%'),
        ),
      );

      Future<void> expire(String key) async {
        final session = sessionBuilder.build();
        final row = await RateLimit.db.findFirstRow(
          session,
          where: (t) => t.key.equals('test:$key'),
        );
        await RateLimit.db.updateRow(
          session,
          row!.copyWith(
            resetsAt: DateTime.now().subtract(const Duration(seconds: 1)),
          ),
        );
      }

      test(
        'when many try at the same moment then exactly three pass',
        () async {
          final session = sessionBuilder.build();
          final passed = await Future.wait([
            for (var i = 0; i < 20; i++)
              limiter
                  .acquire(session, 'a')
                  .then((_) => true, onError: (Object _) => false),
          ]);
          expect(passed.where((ok) => ok), hasLength(3));
          // Someone else is not affected.
          await limiter.acquire(session, 'b');
        },
      );

      test('when the window ends then attempts are allowed again', () async {
        final session = sessionBuilder.build();
        for (var i = 0; i < 3; i++) {
          await limiter.acquire(session, 'a');
        }
        await expectLater(limiter.acquire(session, 'a'), blocked);
        await expire('a');
        await limiter.acquire(session, 'a');
      });

      test('when released then the attempt does not count', () async {
        final session = sessionBuilder.build();
        for (var i = 0; i < 5; i++) {
          await limiter.acquire(session, 'a');
          await limiter.release(session, 'a');
        }
      });

      test('when cleaned up then only expired rows go', () async {
        final session = sessionBuilder.build();
        await limiter.acquire(session, 'old');
        await limiter.acquire(session, 'new');
        await expire('old');
        await AttemptLimiter.cleanUp(session);
        final left = await RateLimit.db.find(
          session,
          where: (t) => t.key.like('test:%'),
        );
        expect(left.map((row) => row.key), ['test:new']);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
