import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../core/cache.dart';
import '../../client.dart';
import 'workspace_providers.dart';

/// The signed-in member's own settings in a workspace.
final myProfileProvider = FutureProvider.autoDispose.family<MemberInfo, int>((
  ref,
  workspaceId,
) {
  ref.watch(authUserIdProvider);
  return ref.cached(client.member.myProfile(workspaceId));
});

typedef TaskQuery = ({int workspaceId, bool history});

final myTasksProvider = FutureProvider.autoDispose
    .family<List<TaskItem>, TaskQuery>((ref, query) {
      ref.watch(authUserIdProvider);
      return ref.cached(
        client.task.myTasks(query.workspaceId, history: query.history),
      );
    });

final dashboardProvider = FutureProvider.autoDispose
    .family<DashboardSummary, int>((ref, workspaceId) {
      ref.watch(authUserIdProvider);
      return ref.cached(client.admin.dashboardSummary(workspaceId));
    });

final metadataProvider = FutureProvider.autoDispose
    .family<WorkspaceMetadata, int>((ref, workspaceId) {
      ref.watch(authUserIdProvider);
      return ref.cached(client.admin.workspaceMetadata(workspaceId));
    });

final membersProvider = FutureProvider.autoDispose
    .family<List<MemberInfo>, int>((ref, workspaceId) {
      ref.watch(authUserIdProvider);
      return ref.cached(client.member.listMembers(workspaceId));
    });

typedef CandidateQuery = ({int workspaceId, int incidentId});

final candidatesProvider = FutureProvider.autoDispose
    .family<List<Candidate>, CandidateQuery>((ref, query) {
      ref.watch(authUserIdProvider);
      return client.admin.listCandidates(query.workspaceId, query.incidentId);
    });

/// Whether this is the shared demo workspace (admins only), which can be reset.
final isDemoProvider = FutureProvider.autoDispose.family<bool, int>((
  ref,
  workspaceId,
) {
  ref.watch(authUserIdProvider);
  return ref.cached(client.admin.isDemoWorkspace(workspaceId));
});
