import 'dart:io';

import 'package:relayops_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart' show Constant;
import 'package:test/test.dart';

import '../integration/test_tools/serverpod_test_tools.dart';
import '../integration/workflow_test.dart' show Person, Team;

/// A load run against the real endpoints and the test database: many
/// reporters file reports at the same moment, then everyone reads.
///
/// It is skipped unless `RELAYOPS_LOAD=1`, because it takes a while:
///
///     RELAYOPS_LOAD=1 dart test test/load --concurrency=1
///
/// `LOAD_REPORTERS` (default 200) and `LOAD_RESPONDERS` (default 30) change
/// the size. A second phase makes one call at a time and counts the
/// statements each call sends, which needs pg_stat_statements on the test
/// database (set up in docker-compose.yaml). The calls go straight to the endpoint methods, so the numbers
/// cover the server logic and the database but not the network.
final _enabled = Platform.environment['RELAYOPS_LOAD'] == '1';
int _size(String name, int fallback) =>
    int.tryParse(Platform.environment[name] ?? '') ?? fallback;

void main() {
  if (!_enabled) {
    test('load test', () {}, skip: 'Set RELAYOPS_LOAD=1 to run it');
    return;
  }
  final reporterCount = _size('LOAD_REPORTERS', 200);
  final responderCount = _size('LOAD_RESPONDERS', 30);

  withServerpod(
    'Given a busy workspace',
    // Real concurrent transactions need the rollback switched off, so the
    // workspace is deleted by hand at the end (everything in it cascades).
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      late Team team;
      final reporters = <Person>[];
      final responders = <Person>[];

      setUp(() async {
        team = Team(sessionBuilder, endpoints);
        await team.create();
        for (var i = 0; i < responderCount; i++) {
          responders.add(
            await team.responder(
              skills: const ['plumbing', 'electrical', 'cleaning'],
              zone: _zones[i % _zones.length],
            ),
          );
        }
        for (var i = 0; i < reporterCount; i++) {
          reporters.add(await team.join());
        }
      });

      tearDown(() async {
        await RateLimit.db.deleteWhere(
          sessionBuilder.build(),
          where: (_) => Constant.bool(true),
        );
        await Workspace.db.deleteWhere(
          sessionBuilder.build(),
          where: (t) => t.id.equals(team.workspaceId),
        );
      });

      test(
        'when everyone reports at once then it stays correct and quick',
        () async {
          final results = <String, List<int>>{};
          Future<T> timed<T>(String name, Future<T> Function() call) async {
            final clock = Stopwatch()..start();
            final value = await call();
            (results[name] ??= []).add(clock.elapsedMilliseconds);
            return value;
          }

          final wall = Stopwatch()..start();
          final created = await Future.wait([
            for (var i = 0; i < reporters.length; i++)
              timed(
                'createIncident',
                () => endpoints.incident.createIncident(
                  reporters[i].session,
                  team.workspaceId,
                  _texts[i % _texts.length],
                  _zones[(i ~/ 3) % _zones.length],
                ),
              ),
          ]);
          final createdIn = wall.elapsedMilliseconds;
          // Let Postgres finish the write burst, so the reads below are
          // measured on their own and not mixed with its tail.
          await Future<void>.delayed(const Duration(seconds: 3));

          await Future.wait([
            for (final reporter in reporters)
              timed(
                'listIncidents (reporter)',
                () => endpoints.incident.listIncidents(
                  reporter.session,
                  team.workspaceId,
                ),
              ),
            for (var i = 0; i < 100; i++)
              timed(
                'listIncidents (admin, search)',
                () => endpoints.incident.listIncidents(
                  team.admin.session,
                  team.workspaceId,
                  search: 'leak',
                ),
              ),
            for (var i = 0; i < 100; i++)
              timed(
                'dashboardSummary',
                () => endpoints.admin.dashboardSummary(
                  team.admin.session,
                  team.workspaceId,
                ),
              ),
            for (final incident in created.take(100))
              timed(
                'getIncident',
                () => endpoints.incident.getIncident(
                  team.admin.session,
                  team.workspaceId,
                  incident.id!,
                ),
              ),
          ]);

          // Correctness first: no report lost, and every responder's counter
          // matches the tasks they really hold.
          final all = await Incident.db.find(
            sessionBuilder.build(),
            where: (t) => t.workspaceId.equals(team.workspaceId),
          );
          expect(all, hasLength(reporterCount));
          final live = all.where(
            (i) =>
                i.duplicateOfId == null &&
                i.assignedMemberId != null &&
                i.status == IncidentStatus.assigned,
          );
          final perMember = <int, int>{};
          for (final incident in live) {
            perMember.update(
              incident.assignedMemberId!,
              (n) => n + 1,
              ifAbsent: () => 1,
            );
          }
          for (final worker in responders) {
            expect(
              await team.activeTasks(worker),
              perMember[worker.id] ?? 0,
              reason: 'active task count of responder ${worker.id}',
            );
          }

          // One call at a time in a fresh workspace: the cost of a single
          // call without any queueing, and how many statements it sends.
          final solo = await _soloRun(sessionBuilder, endpoints);

          final report = StringBuffer(
            '\nOne call at a time (no other load)\n'
            '${'call'.padRight(32)}  count     p50     p95   statements\n'
            '$solo'
            '\nBurst: $reporterCount reporters, $responderCount '
            'responders, ${all.length} reports '
            '(${all.where((i) => i.duplicateOfId == null).length} originals, '
            '${all.where((i) => i.duplicateOfId != null).length} merged as '
            'duplicates, ${all.where((i) => i.needsManualAssignment).length} '
            'left for an admin)\n'
            'All reports created in $createdIn ms\n'
            '${'call'.padRight(32)}  count     p50     p95     max (ms)\n',
          );
          for (final MapEntry(:key, :value) in results.entries) {
            value.sort();
            int at(double q) => value[((value.length - 1) * q).round()];
            report.writeln(
              '${key.padRight(32)}  ${'${value.length}'.padLeft(5)}  '
              '${'${at(0.5)}'.padLeft(6)}  ${'${at(0.95)}'.padLeft(6)}  '
              '${'${value.last}'.padLeft(6)}',
            );
          }
          // ignore: avoid_print
          print(report);
          File('test/load/last_run.txt').writeAsStringSync(report.toString());
        },
        timeout: const Timeout(Duration(minutes: 5)),
      );
    },
  );
}

/// Times each call made alone, and counts the statements it sends to
/// Postgres (BEGIN and COMMIT included) through pg_stat_statements, which the
/// test database loads (docker-compose.yaml). Without it the count is "n/a".
Future<String> _soloRun(
  TestSessionBuilder sessionBuilder,
  TestEndpoints endpoints,
) async {
  final team = Team(sessionBuilder, endpoints);
  await team.create();
  try {
    final responders = [
      for (final zone in _zones)
        await team.responder(
          skills: const ['plumbing', 'electrical', 'cleaning'],
          zone: zone,
        ),
    ];
    // One reporter per report: a person may only file a few per minute.
    final reporters = [
      for (var i = 0; i < _zones.length * 3; i++) await team.join(),
    ];
    final reporter = reporters.first;
    final db = sessionBuilder.build().db;
    try {
      // The test database is recreated, so the extension is added here.
      await db.unsafeExecute(
        'CREATE EXTENSION IF NOT EXISTS pg_stat_statements',
      );
    } catch (_) {
      // Not loaded by this Postgres: the counts show as "n/a".
    }

    Future<int?> statements() async {
      try {
        final rows = await db.unsafeQuery(
          'SELECT sum(calls)::bigint FROM pg_stat_statements',
        );
        return rows.first.first as int;
      } catch (_) {
        return null;
      }
    }

    // The counting query itself shows up in the next reading.
    final a = await statements();
    final b = await statements();
    final overhead = a == null || b == null ? null : b - a;

    final times = <String, List<int>>{};
    final counts = <String, List<int>>{};
    Future<T> measure<T>(String name, Future<T> Function() call) async {
      final before = await statements();
      final clock = Stopwatch()..start();
      final value = await call();
      final ms = clock.elapsedMilliseconds;
      final after = await statements();
      (times[name] ??= []).add(ms);
      if (before != null && after != null && overhead != null) {
        (counts[name] ??= []).add(after - before - overhead);
      }
      return value;
    }

    // Three kinds of problem in every zone: each report is an original, so
    // each one goes all the way through triage and assignment.
    final created = <Incident>[];
    for (final zone in _zones) {
      for (final text in _texts.take(3)) {
        created.add(
          await measure(
            'createIncident',
            () => endpoints.incident.createIncident(
              reporters[created.length].session,
              team.workspaceId,
              text,
              zone,
            ),
          ),
        );
      }
    }
    for (final incident in created) {
      await measure(
        'listIncidents (reporter)',
        () => endpoints.incident.listIncidents(
          reporter.session,
          team.workspaceId,
        ),
      );
      await measure(
        'listIncidents (admin, search)',
        () => endpoints.incident.listIncidents(
          team.admin.session,
          team.workspaceId,
          search: 'leak',
        ),
      );
      await measure(
        'dashboardSummary',
        () => endpoints.admin.dashboardSummary(
          team.admin.session,
          team.workspaceId,
        ),
      );
      await measure(
        'getIncident',
        () => endpoints.incident.getIncident(
          team.admin.session,
          team.workspaceId,
          incident.id!,
        ),
      );
    }
    for (final responder in responders) {
      final items = await measure(
        'myTasks',
        () => endpoints.task.myTasks(responder.session, team.workspaceId),
      );
      for (final item in items) {
        await measure(
          'acceptTask',
          () => endpoints.task.acceptTask(
            responder.session,
            team.workspaceId,
            item.task.id!,
          ),
        );
      }
    }

    final out = StringBuffer();
    for (final MapEntry(:key, :value) in times.entries) {
      value.sort();
      int at(double q) => value[((value.length - 1) * q).round()];
      final n = counts[key]?..sort();
      final statements = n == null || n.isEmpty ? 'n/a' : '${n[n.length ~/ 2]}';
      out.writeln(
        '${key.padRight(32)}  ${'${value.length}'.padLeft(5)}  '
        '${'${at(0.5)}'.padLeft(6)}  ${'${at(0.95)}'.padLeft(6)}  '
        '${statements.padLeft(11)}',
      );
    }
    return out.toString();
  } finally {
    await RateLimit.db.deleteWhere(
      sessionBuilder.build(),
      where: (_) => Constant.bool(true),
    );
    await Workspace.db.deleteWhere(
      sessionBuilder.build(),
      where: (t) => t.id.equals(team.workspaceId),
    );
  }
}

const _zones = ['Lobby', 'Block A', 'Block B', 'Parking', 'Cafeteria'];

const _texts = [
  'Water leaking from the ceiling',
  'Socket sparking in the print room',
  'Trash overflowing near the kitchen',
  'Tap running non-stop in the washroom',
  'Light flickering in the corridor',
  'Spilled coffee and broken glass',
  'Blocked drain flooding the floor',
  'Switch burning smell in the office',
];
