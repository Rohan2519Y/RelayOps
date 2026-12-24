// ignore_for_file: avoid_print
// Runs two real server processes on one database and checks that they act as
// one: live updates, cached roles and rate limits. Uses a throwaway database.
//
//   cd relayops_server && docker compose --profile cluster up -d
//   cd ../relayops_flutter && dart run tool/cluster_check.dart
//
// `--no-redis` shows what goes wrong without Redis.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:relayops_client/relayops_client.dart';

late final String _db;
const _container = 'relayops_server-postgres_test-1';

class _Bearer implements ClientAuthKeyProvider {
  _Bearer(this.token);
  final String token;
  @override
  Future<String?> get authHeaderValue async =>
      wrapAsBearerAuthHeaderValue(token);
}

Future<void> _sql(String sql) => Process.run('docker', [
  'exec', _container, 'psql', '-U', 'postgres', '-c', sql, //
]);

/// `dart run` starts a second process, so stop the whole tree.
Future<void> _stop(Process server) async {
  if (Platform.isWindows) {
    await Process.run('taskkill', ['/PID', '${server.pid}', '/T', '/F']);
  } else {
    server.kill();
  }
  await server.exitCode;
}

Future<Process> _start(int port, {required bool redis}) async {
  final server = await Process.start(
    Platform.resolvedExecutable,
    ['run', 'bin/main.dart', '--mode', 'test', '--apply-migrations'],
    workingDirectory: '../relayops_server',
    environment: {
      'SERVERPOD_DATABASE_NAME': _db,
      'SERVERPOD_API_SERVER_PORT': '$port',
      'SERVERPOD_API_SERVER_PUBLIC_PORT': '$port',
      'SERVERPOD_REDIS_ENABLED': '$redis',
      'SERVERPOD_REDIS_HOST': 'localhost',
      'SERVERPOD_REDIS_PORT': '8091',
      'SERVERPOD_REDIS_PASSWORD': 'relayops_dev_redis',
    },
  );
  final log = <String>[];
  void keep(String line) {
    log.add(line);
    if (log.length > 40) log.removeAt(0);
  }

  server.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .listen(keep);
  server.stderr
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .listen(keep);
  // Ready when the demo account exists. Not tried by signing in: Serverpod
  // blocks an account after a few failed logins.
  final probe = Client('http://localhost:$port/');
  for (var i = 0; i < 45; i++) {
    await Future<void>.delayed(const Duration(seconds: 1));
    try {
      if (await probe.authCheck.isEmailRegistered(
        'demo-reporter@example.com',
      )) {
        return server;
      }
    } catch (_) {}
  }
  await _stop(server);
  throw StateError('Server on $port did not start:\n${log.join('\n')}');
}

Future<Client> _login(int port, String who) async {
  final url = 'http://localhost:$port/';
  final auth = await Client(url).emailIdp.login(
    email: 'demo-$who@example.com',
    password: 'Demo-RelayOps-2026!',
  );
  return Client(url)..authKeyProvider = _Bearer(auth.token);
}

Future<bool> _refused(RelayErrorCode code, Future<Object?> call) async {
  try {
    await call;
    return false;
  } on RelayException catch (error) {
    if (error.code != code) rethrow;
    return true;
  }
}

Future<void> main(List<String> args) async {
  final redis = !args.contains('--no-redis');
  // Separate names and ports, so both variants can run side by side.
  _db = redis ? 'relayops_cluster' : 'relayops_cluster_plain';
  final a = redis ? 8180 : 8181;
  final b = redis ? 8280 : 8281;
  var failed = 0;
  void check(bool ok, String what) {
    if (!ok) failed++;
    print('${ok ? 'ok  ' : 'FAIL'}  $what');
  }

  await _sql('DROP DATABASE IF EXISTS $_db WITH (FORCE)');
  await _sql('CREATE DATABASE $_db');
  final servers = <Process>[];
  try {
    servers.add(await _start(a, redis: redis));
    servers.add(await _start(b, redis: redis));
    print('Two servers up, Redis ${redis ? 'on' : 'off'}');

    final adminA = await _login(a, 'admin');
    final reporterB = await _login(b, 'reporter');
    final ws = (await adminA.workspace.listMyWorkspaces())
        .firstWhere((w) => w.name == 'Greenfield Campus')
        .workspaceId;
    final zone = (await reporterB.incident.listZones(ws)).first;

    // 1. A report filed on B reaches an admin connected to A, with its data.
    final arrived = Completer<Incident>();
    final connected = Completer<void>();
    final live = adminA.workspaceStream.watchWorkspace(ws).listen((event) {
      if (event.eventType == 'connected') connected.complete();
      if (event.eventType == 'incident_created' && !arrived.isCompleted) {
        arrived.complete(event.incident);
      }
    }, onError: (Object _) {});
    await connected.future;
    final clock = Stopwatch()..start();
    final filed = await reporterB.incident.createIncident(
      ws,
      'Projector broken in room 12',
      zone,
    );
    final got = await arrived.future
        .then<Incident?>((i) => i)
        .timeout(const Duration(seconds: 3), onTimeout: () => null);
    check(
      got?.id == filed.id,
      'report filed on B shows live on A (${clock.elapsedMilliseconds} ms)',
    );

    // 2. A role taken away on A is gone on B at once, though B cached it.
    final me = (await reporterB.workspace.getWorkspace(ws)).memberId;
    await adminA.member.updateMemberRole(ws, me, MemberRole.admin);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final promoted = await _refused(
      RelayErrorCode.forbidden,
      reporterB.admin.dashboardSummary(ws),
    );
    check(!promoted, 'new admin role works on B within 0.3 s');
    // Without Redis B only learns of it when its cached entry expires.
    if (promoted) await Future<void>.delayed(const Duration(seconds: 15));
    await reporterB.admin.dashboardSummary(ws);
    await adminA.member.updateMemberRole(ws, me, MemberRole.reporter);
    final since = Stopwatch()..start();
    while (!await _refused(
          RelayErrorCode.forbidden,
          reporterB.admin.dashboardSummary(ws),
        ) &&
        since.elapsed < const Duration(seconds: 20)) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    check(
      since.elapsedMilliseconds < 1000,
      'demoted admin refused on B after ${since.elapsedMilliseconds} ms',
    );

    // 3. The limit of 10 reports a minute counts both servers together.
    final reporterA = await _login(a, 'reporter');
    var accepted = 1;
    for (var i = 0; i < 14; i++) {
      final on = i.isEven ? reporterA : reporterB;
      if (await _refused(
        RelayErrorCode.rateLimited,
        on.incident.createIncident(ws, 'Lamp $i is broken', zone),
      )) {
        break;
      }
      accepted++;
    }
    check(accepted == 10, 'reports accepted in a minute over both: $accepted');
    await live.cancel();
  } finally {
    for (final server in servers) {
      await _stop(server);
    }
    await _sql('DROP DATABASE IF EXISTS $_db WITH (FORCE)');
  }
  print(failed == 0 ? 'All good.' : '$failed failed.');
  exit(failed == 0 ? 0 : 1);
}
