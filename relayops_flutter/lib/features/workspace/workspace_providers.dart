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

final workspaceProvider = FutureProvider.autoDispose
    .family<WorkspaceSummary, int>((ref, workspaceId) {
      ref.watch(authUserIdProvider);
      return ref.cached(client.workspace.getWorkspace(workspaceId));
    });
