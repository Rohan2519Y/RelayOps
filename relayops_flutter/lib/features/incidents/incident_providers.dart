import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relayops_client/relayops_client.dart';

import '../../core/cache.dart';
import '../../client.dart';
import '../workspace/workspace_providers.dart';

typedef IncidentPage = ({List<Incident> items, bool hasMore});

/// Loads the details of the first few reports on a list a moment after the
/// list shows, so opening one shows everything at once instead of waiting a
/// round trip. A report already loaded is left alone, and a failure is ignored:
/// the screen asks again when it opens.
void prefetchIncidents(Ref ref, Iterable<Incident> items, {int count = 3}) {
  Timer(const Duration(milliseconds: 400), () {
    if (!ref.mounted) return;
    for (final incident in items.take(count)) {
      final provider = incidentProvider((
        workspaceId: incident.workspaceId,
        incidentId: incident.id!,
      ));
      if (ref.read(provider.exists)) continue;
      // Held until it loads, so it is not dropped half way.
      final hold = ref.listen(provider, (_, _) {});
      ref
          .read(provider.future)
          .then<void>((_) {}, onError: (Object _) {})
          .whenComplete(hold.close);
    }
  });
}

/// Which incidents to list. The filters are for the admin dashboard.
typedef IncidentQuery = ({
  int workspaceId,
  IncidentStatus? status,
  Priority? priority,
  String? zone,
  String? category,
  bool attention,
  String search,
  bool oldest,
});

IncidentQuery allIncidents(int workspaceId) => (
  workspaceId: workspaceId,
  status: null,
  priority: null,
  zone: null,
  category: null,
  attention: false,
  search: '',
  oldest: false,
);

const _pageSize = 20;
const _maxPageSize = 50;

/// The newest incidents the signed-in member may see, a page at a time.
final incidentListProvider = AsyncNotifierProvider.autoDispose
    .family<IncidentListNotifier, IncidentPage, IncidentQuery>(
      IncidentListNotifier.new,
    );

class IncidentListNotifier extends AsyncNotifier<IncidentPage> {
  IncidentListNotifier(this.query);

  final IncidentQuery query;
  var _loadingMore = false;

  Future<IncidentPage> _fetch({int? beforeId, int limit = _pageSize}) async {
    final items = await client.incident.listIncidents(
      query.workspaceId,
      beforeId: beforeId,
      limit: limit,
      status: query.status,
      priority: query.priority,
      zoneName: query.zone,
      categoryKey: query.category,
      needsAttention: query.attention ? true : null,
      search: query.search.isEmpty ? null : query.search,
      oldestFirst: query.oldest ? true : null,
    );
    return (items: items, hasMore: items.length == limit);
  }

  @override
  Future<IncidentPage> build() {
    ref.watch(authUserIdProvider);
    // A live refresh keeps as many rows as are already on screen.
    final shown = state.value?.items.length ?? 0;
    // The first page of the unfiltered list came with the workspace.
    final first = shown == 0 && query == allIncidents(query.workspaceId)
        ? takeFirstScreen(query.workspaceId, 'incidents', (h) => h.incidents)
        : null;
    final page = first != null
        ? Future.value((items: first, hasMore: first.length == _pageSize))
        : _fetch(limit: min(max(shown, _pageSize), _maxPageSize));
    // The plain list is where people tap through to a report. Not the board
    // columns or search results, which would load many at a time.
    if (query == allIncidents(query.workspaceId)) {
      unawaited(
        page.then<void>(
          (loaded) => prefetchIncidents(ref, loaded.items),
          onError: (Object _) {},
        ),
      );
    }
    return ref.cached(page);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _fetch(beforeId: current.items.last.id);
      if (!ref.mounted) return;
      state = AsyncData((
        items: [...current.items, ...next.items],
        hasMore: next.hasMore,
      ));
    } finally {
      _loadingMore = false;
    }
  }
}

typedef IncidentKey = ({int workspaceId, int incidentId});

final incidentProvider = FutureProvider.autoDispose
    .family<IncidentDetail, IncidentKey>((ref, key) {
      ref.watch(authUserIdProvider);
      return ref.cached(
        client.incident.getIncident(key.workspaceId, key.incidentId),
      );
    });

typedef PhotoKey = ({int workspaceId, int incidentId, int index, bool proof});

/// Photo bytes come through a checked endpoint, never from a public address.
final photoProvider = FutureProvider.autoDispose.family<Uint8List, PhotoKey>((
  ref,
  key,
) async {
  ref.watch(authUserIdProvider);
  final data = await ref.cached(
    (key.proof ? client.upload.getProofPhoto : client.upload.getPhoto)(
      key.workspaceId,
      key.incidentId,
      key.index,
    ),
  );
  return Uint8List.sublistView(data);
});

final zonesProvider = FutureProvider.autoDispose.family<List<String>, int>((
  ref,
  workspaceId,
) {
  ref.watch(authUserIdProvider);
  return ref.cached(
    firstScreenOr(
      workspaceId,
      'zones',
      (home) => home.zones,
      () => client.incident.listZones(workspaceId),
    ),
  );
});
