import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../client.dart';
import '../analytics/analytics_screen.dart';
import '../incidents/incident_providers.dart';
import '../workspace/data_providers.dart';
import '../workspace/workspace_providers.dart';

/// One stream per open workspace. The state says whether it is connected.
///
/// Events are only hints: each one makes the screens read the database again,
/// and so does every reconnect.
final liveProvider = NotifierProvider.autoDispose
    .family<LiveNotifier, bool, int>(
      LiveNotifier.new,
    );

class LiveNotifier extends Notifier<bool> {
  LiveNotifier(this.workspaceId);

  final int workspaceId;

  StreamSubscription<WorkspaceEvent>? _events;
  Timer? _retry;
  Timer? _refresh;
  var _failures = 0;
  final _changed = <int>{};
  var _everything = false;

  @override
  bool build() {
    ref.watch(authUserIdProvider);
    ref.onDispose(() {
      _events?.cancel();
      _retry?.cancel();
      _refresh?.cancel();
    });
    _events?.cancel();
    _retry?.cancel();
    Future.microtask(_connect);
    return false;
  }

  void _connect() {
    if (!ref.mounted) return;
    _events = client.workspaceStream
        .watchWorkspace(workspaceId)
        .listen(
          _onEvent,
          onError: (Object _) => _reconnect(),
          onDone: _reconnect,
          cancelOnError: true,
        );
  }

  /// Waits longer after each failure, up to half a minute.
  void _reconnect() {
    if (!ref.mounted) return;
    state = false;
    _retry?.cancel();
    _retry = Timer(
      Duration(seconds: min(30, 1 << min(_failures, 5))),
      _connect,
    );
    _failures++;
  }

  void _onEvent(WorkspaceEvent event) {
    if (event.eventType == 'connected') {
      _failures = 0;
      state = true;
      _everything = true;
    }
    if (event.eventType == 'demo_reset') {
      // Every report was replaced, and so were roles: reload it all.
      _everything = true;
      ref.invalidate(workspaceProvider(workspaceId));
    }
    if (event.incidentId case final id?) _changed.add(id);
    final me = ref.read(workspaceProvider(workspaceId)).value?.memberId;
    if (event.memberId != null && event.memberId == me) {
      if (event.eventType == 'task_assigned') HapticFeedback.heavyImpact();
      if (event.eventType == 'member_availability_changed') {
        ref.invalidate(workspaceProvider(workspaceId));
      }
    }
    // One change often sends several events. Reload once for all of them.
    _refresh ??= Timer(const Duration(milliseconds: 250), _reload);
  }

  void _reload() {
    _refresh = null;
    if (!ref.mounted) return;
    ref.invalidate(incidentListProvider);
    ref.invalidate(myTasksProvider);
    ref.invalidate(myProfileProvider(workspaceId));
    ref.invalidate(dashboardProvider(workspaceId));
    ref.invalidate(membersProvider(workspaceId));
    ref.invalidate(candidatesProvider);
    ref.invalidate(analyticsProvider(workspaceId));
    if (_everything) {
      // Cached screens may have missed changes while disconnected.
      ref.invalidate(workspaceProvider(workspaceId));
      ref.invalidate(incidentProvider);
    } else {
      for (final id in _changed) {
        ref.invalidate(
          incidentProvider((workspaceId: workspaceId, incidentId: id)),
        );
      }
    }
    _changed.clear();
    _everything = false;
  }
}
