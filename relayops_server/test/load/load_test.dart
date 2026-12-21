import 'dart:io';

import 'package:relayops_server/src/generated/protocol.dart';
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
/// the size. The calls go straight to the endpoint methods, so the numbers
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

          final report = StringBuffer(
            '\nLoad run: $reporterCount reporters, $responderCount '
            'responders, ${all.length} reports\n'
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
