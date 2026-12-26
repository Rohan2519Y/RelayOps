import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../client.dart';
import '../analytics/analytics_tab.dart';
import '../incidents/incident_providers.dart';
import '../notices/notice_providers.dart';
import '../workspace/data_providers.dart';
import '../workspace/workspace_providers.dart';

/// One stream per open workspace. The state says whether it is connected.
///
/// An event about a report carries the report, so the lists change at once and
/// without a request. Counters are read again, but at most every
/// [countersEvery], however busy the workspace is. A reconnect reads
/// everything again, because events may have been missed.
final liveProvider = NotifierProvider.autoDispose
    .family<LiveNotifier, bool, int>(
      LiveNotifier.new,
    );

const countersEvery = Duration(seconds: 4);

final _random = Random();

class LiveNotifier extends Notifier<bool> {
  LiveNotifier(this.workspaceId);

  final int workspaceId;

  StreamSubscription<WorkspaceEvent>? _events;
  Timer? _retry;
  Timer? _refresh;
  Timer? _counters;
  var _countersAt = DateTime(0);
  var _failures = 0;
  final _changed = <int>{};
  var _everything = false;
  var _lists = false;
  var _mine = false;
  var _members = false;

  @override
  bool build() {
    ref.watch(authUserIdProvider);
    ref.onDispose(() {
      _events?.cancel();
      _retry?.cancel();
      _refresh?.cancel();
      _counters?.cancel();
    });
    _events?.cancel();
    _retry?.cancel();
    Future.microtask(_connect);
    return false;
  }

  void _connect() {
    if (!ref.mounted) return;
    _events = client.workspaceStream
        .watchWorkspace(workspaceId, since: firstScreenLoadedAt(workspaceId))
        .listen(
          _onEvent,
          onError: (Object _) => _reconnect(),
          onDone: _reconnect,
          cancelOnError: true,
        );
  }

  /// Waits longer after each failure, up to half a minute, and never exactly as
  /// long as the others: after a server restart they must not all come back at
  /// the same moment.
  void _reconnect() {
    if (!ref.mounted) return;
    state = false;
    _retry?.cancel();
    _retry = Timer(
      Duration(seconds: min(30, 1 << min(_failures, 5))) *
          (0.5 + _random.nextDouble()),
      _connect,
    );
    _failures++;
  }

  void _onEvent(WorkspaceEvent event) {
    if (event.eventType == 'connected') {
      _failures = 0;
      state = true;
      // What the first screen showed is still current: nothing to read.
      if (event.changed == false) return;
      _everything = true;
    }
    if (event.notices case final notices?) {
      // The notices came with the event, so there is nothing to ask for.
      for (final notice in notices) {
        ref.read(unreadProvider(workspaceId).notifier).add();
        if (ref.read(noticesProvider(workspaceId).exists)) {
          ref.read(noticesProvider(workspaceId).notifier).add(notice);
        }
      }
      return;
    }
    // Every report was replaced, and so were roles: reload it all.
    if (event.eventType == 'demo_reset') _everything = true;

    final summary = ref.read(workspaceProvider(workspaceId)).value;
    final aboutMe =
        event.memberId != null && event.memberId == summary?.memberId;
    if (aboutMe) {
      if (event.eventType == 'task_assigned') HapticFeedback.heavyImpact();
      if (event.eventType == 'member_availability_changed') {
        ref.invalidate(workspaceProvider(workspaceId));
      }
      _mine = true;
    }
    if (event.memberId != null) _members = true;
    if (event.incidentId case final id?) {
      _changed.add(id);
      final incident = event.incident;
      if (incident != null && summary?.role != MemberRole.responder) {
        showChange(incident);
      } else if (event.eventType != 'comment_added') {
        // A responder's list also depends on their tasks: ask the server.
        _lists = true;
      }
    }
    // One change often sends several events. Reload once for all of them.
    _refresh ??= Timer(const Duration(milliseconds: 250), _reload);
  }

  void _reload() {
    _refresh = null;
    if (!ref.mounted) return;
    if (_everything) {
      // Cached screens may have missed changes while disconnected.
      ref.invalidate(workspaceProvider(workspaceId));
      ref.invalidate(incidentProvider);
      ref.invalidate(unreadProvider(workspaceId));
      ref.invalidate(noticesProvider(workspaceId));
    } else {
      for (final id in _changed) {
        ref.invalidate(
          incidentProvider((workspaceId: workspaceId, incidentId: id)),
        );
      }
    }
    if (_everything || _lists) ref.invalidate(incidentListProvider);
    if (_everything || _mine) {
      ref.invalidate(myTasksProvider);
      ref.invalidate(myProfileProvider(workspaceId));
    }
    _changed.clear();
    _everything = _lists = _mine = false;

    // The first change shows at once, a stream of them every few seconds.
    final wait = countersEvery - DateTime.now().difference(_countersAt);
    _counters ??= Timer(
      wait.isNegative ? Duration.zero : wait,
      _reloadCounters,
    );
  }

  /// Numbers made from many rows. Only those on screen are really read.
  void _reloadCounters() {
    _counters = null;
    if (!ref.mounted) return;
    _countersAt = DateTime.now();
    ref.invalidate(dashboardProvider(workspaceId));
    ref.invalidate(analyticsProvider(workspaceId));
    if (_members) {
      ref.invalidate(membersProvider(workspaceId));
      ref.invalidate(candidatesProvider);
    }
    _members = false;
  }
}
