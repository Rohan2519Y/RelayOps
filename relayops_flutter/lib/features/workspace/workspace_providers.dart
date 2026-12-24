import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../core/cache.dart';
import '../../client.dart';

/// The signed-in user's id. Data that belongs to a user watches this, so it is
/// reloaded when the account changes.
final authUserIdProvider = NotifierProvider<AuthUserIdNotifier, String?>(
  AuthUserIdNotifier.new,
);

class AuthUserIdNotifier extends Notifier<String?> {
  @override
  String? build() {
    final listenable = client.auth.authInfoListenable;
    String? current() => listenable.value?.authUserId.toString();
    void update() {
      if (current() == state) return;
      forgetCached();
      _firstScreens.clear();
      state = current();
    }

    listenable.addListener(update);
    ref.onDispose(() => listenable.removeListener(update));
    return current();
  }
}

final myWorkspacesProvider = FutureProvider<List<WorkspaceSummary>>((ref) {
  if (ref.watch(authUserIdProvider) == null) return [];
  return client.workspace.listMyWorkspaces();
});

/// Opening a workspace asks once for the workspace and its first screen
/// together. Later reloads, after live events, ask for the workspace alone.
final workspaceProvider = FutureProvider.autoDispose
    .family<WorkspaceSummary, int>((ref, workspaceId) async {
      ref.watch(authUserIdProvider);
      if (!ref.isFirstBuild) {
        return ref.cached(client.workspace.getWorkspace(workspaceId));
      }
      final home = await ref.cached(
        client.workspace.openWorkspace(workspaceId),
      );
      _firstScreens[workspaceId] = _FirstScreen(home);
      return home.summary;
    });

/// How long the first screen's data may stand in for its own request.
const _firstScreenFor = Duration(seconds: 30);

final _firstScreens = <int, _FirstScreen>{};

class _FirstScreen {
  _FirstScreen(this.home);

  final WorkspaceHome home;
  final at = DateTime.now();
  final taken = <String>{};
}

/// A part of the first screen that came with [workspaceProvider], or null if
/// it is missing, old or was used already. Each part is used once, so a
/// reload always asks the server.
T? takeFirstScreen<T extends Object>(
  int workspaceId,
  String part,
  T? Function(WorkspaceHome home) pick,
) {
  final first = _firstScreens[workspaceId];
  if (first == null ||
      DateTime.now().difference(first.at) > _firstScreenFor ||
      !first.taken.add(part)) {
    return null;
  }
  return pick(first.home);
}

/// Answers from the first screen when it can, else asks the server.
Future<T> firstScreenOr<T extends Object>(
  int workspaceId,
  String part,
  T? Function(WorkspaceHome home) pick,
  Future<T> Function() load,
) {
  final seeded = takeFirstScreen(workspaceId, part, pick);
  return seeded == null ? load() : Future.value(seeded);
}

/// Server time of the first screen's data, if it came just now. The live
/// stream uses it once, to learn whether anything changed since.
DateTime? firstScreenLoadedAt(int workspaceId) =>
    takeFirstScreen(workspaceId, 'loadedAt', (home) => home.loadedAt);
