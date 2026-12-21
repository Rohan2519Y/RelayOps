// ignore_for_file: avoid_print
// Checks a deployed server with the public demo logins: live events, a lost
// and restored connection, and escalation of a task nobody accepts.
//
//   dart run tool/cloud_check.dart [server url]
//
// It adds two reports to the demo workspace and resets the demo at the end.
import 'dart:async';

import 'package:relayops_client/relayops_client.dart';

const _password = 'Demo-RelayOps-2026!';

class _Bearer implements ClientAuthKeyProvider {
  _Bearer(this.token);

  final String token;

  @override
  Future<String?> get authHeaderValue async =>
      wrapAsBearerAuthHeaderValue(token);
}

final _clock = Stopwatch()..start();
void _log(String message) => print(
  '[${(_clock.elapsedMilliseconds / 1000).toStringAsFixed(1).padLeft(6)}s] $message',
);

Future<Client> _login(String url, String email) async {
  final anonymous = Client(url, connectionTimeout: const Duration(seconds: 60));
  final auth = await anonymous.emailIdp.login(
    email: email,
    password: _password,
  );
  return Client(url, connectionTimeout: const Duration(seconds: 60))
    ..authKeyProvider = _Bearer(auth.token);
}

Future<void> main(List<String> args) async {
  final url = args.isEmpty
      ? 'https://relayops.api.serverpod.space/'
      : args.first;
  var failures = 0;
  void check(bool ok, String what) {
    _log('${ok ? 'PASS' : 'FAIL'}  $what');
    if (!ok) failures++;
  }

  _log('Logging in to $url (a sleeping server can take a while)');
  final admin = await _login(url, 'demo-admin@example.com');
  final reporter = await _login(url, 'demo-reporter@example.com');
  final workspace = (await admin.workspace.listMyWorkspaces()).firstWhere(
    (w) => w.name == 'Greenfield Campus',
  );
  final ws = workspace.workspaceId;
  _log('Demo workspace $ws found');

  // 1. Live events reach an admin.
  final events = <String>[];
  var connections = 0;
  StreamSubscription<WorkspaceEvent> watch() =>
      admin.workspaceStream.watchWorkspace(ws).listen((e) {
        if (e.eventType == 'connected') connections++;
        events.add(e.eventType);
        _log('  event: ${e.eventType}');
      });
  var subscription = watch();
  await _until(() => connections == 1, 30);
  check(connections == 1, 'stream connects and says "connected"');

  final first = await reporter.incident.createIncident(
    ws,
    'Water leaking from the ceiling near the lift',
    'Lobby',
  );
  _log('Reported #${first.id} (${first.status.name})');
  await _until(() => events.any((e) => e != 'connected'), 20);
  check(
    events.any((e) => e != 'connected'),
    'admin receives a live event within seconds of a new report',
  );

  // 2. A lost connection: events are missed, then the stream comes back.
  await subscription.cancel();
  _log('Connection dropped on purpose');
  final second = await reporter.incident.createIncident(
    ws,
    'Trash overflowing near the main gate',
    'Parking',
  );
  _log('Reported #${second.id} while the admin was offline');
  events.clear();
  subscription = watch();
  await _until(() => connections == 2, 30);
  check(connections == 2, 'stream reconnects and says "connected" again');
  final listed = await admin.incident.listIncidents(ws);
  check(
    listed.any((i) => i.id == second.id),
    'the report made while offline is there after the refetch',
  );
  final third = await reporter.incident.createIncident(
    ws,
    'Switch board humming in the lobby office',
    'Lobby',
  );
  events.clear();
  await reporter.incident.cancelIncident(ws, third.id!);
  await _until(() => events.isNotEmpty, 20);
  check(events.isNotEmpty, 'live events keep arriving after the reconnect');

  // 3. Escalation: nobody accepts the task, so it must be taken back.
  var detail = await admin.incident.getIncident(ws, first.id!);
  final firstTask = detail.task;
  _log(
    'Incident #${first.id}: ${detail.incident.status.name}, '
    'assigned to ${detail.assigneeName}, accept deadline '
    '${firstTask?.acceptDeadline.toLocal()}',
  );
  check(firstTask != null, 'the report was assigned to someone');
  if (firstTask != null) {
    final waitUntil = firstTask.acceptDeadline.add(const Duration(minutes: 3));
    var escalated = false;
    while (DateTime.now().isBefore(waitUntil) && !escalated) {
      await Future<void>.delayed(const Duration(seconds: 15));
      detail = await admin.incident.getIncident(ws, first.id!);
      escalated = detail.timeline.any((t) => t.eventType == 'timed_out');
      _log(
        '  waiting: status ${detail.incident.status.name}, '
        '${detail.timeline.length} timeline entries',
      );
    }
    check(escalated, 'the unaccepted task timed out and was taken back');
    for (final entry in detail.timeline) {
      _log(
        '  timeline: ${entry.createdAt.toLocal().toIso8601String().substring(11, 19)} '
        '${entry.eventType}: ${entry.message}',
      );
    }
    final after = detail.incident;
    check(
      after.status == IncidentStatus.assigned &&
              detail.task?.id != firstTask.id ||
          after.needsManualAssignment,
      'it was assigned again (new task) or flagged for manual assignment',
    );
  }

  // 4. Put the demo back as it was.
  await subscription.cancel();
  await admin.admin.resetDemo(ws);
  _log('Demo reset');
  final after = await admin.incident.listIncidents(ws, limit: 50);
  check(after.length == 23, 'demo has its 23 reports again (${after.length})');

  _log(failures == 0 ? 'ALL CHECKS PASSED' : '$failures CHECK(S) FAILED');
}

Future<void> _until(bool Function() done, int seconds) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!done() && DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
