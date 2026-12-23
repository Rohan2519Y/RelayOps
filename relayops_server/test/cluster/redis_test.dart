// Needs Redis: `docker compose --profile cluster up -d redis`.
// Run with `RELAYOPS_REDIS=1 dart test test/cluster`.
import 'dart:async';
import 'dart:io';

import 'package:relayops_server/src/services/event_bus.dart';
import 'package:serverpod/src/redis/controller.dart';
import 'package:test/test.dart';

void main() {
  final enabled = Platform.environment['RELAYOPS_REDIS'] == '1';

  RedisController instance() => RedisController(
    host: 'localhost',
    port: 8091,
    password: 'relayops_dev_redis',
    requireSsl: false,
  );

  test(
    'when one instance publishes then another instance receives it',
    () async {
      final a = instance();
      final b = instance();
      await a.start();
      await b.start();
      addTearDown(() async {
        await a.stop();
        await b.stop();
      });

      final received = Completer<String>();
      // The channel name EventBus uses for a workspace's live events.
      final channel = EventBus.channel(42);
      await b.subscribe(channel, (name, message) {
        if (!received.isCompleted) received.complete('$name|$message');
      });
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final stopwatch = Stopwatch()..start();
      await a.publish(channel, 'task_assigned');
      final got = await received.future.timeout(const Duration(seconds: 3));

      expect(got, '$channel|task_assigned');
      // ignore: avoid_print
      print(
        'Redis hop between two instances: ${stopwatch.elapsedMilliseconds} ms',
      );
    },
    skip: enabled ? false : 'set RELAYOPS_REDIS=1 and start Redis',
  );
}
