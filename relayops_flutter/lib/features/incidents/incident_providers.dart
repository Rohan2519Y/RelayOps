import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:relayops_client/relayops_client.dart';

import '../../core/cache.dart';
import '../../core/due.dart';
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
  bool overdue,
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
  overdue: false,
  search: '',
  oldest: false,
);

/// Reports that just changed, as the live stream delivers them. Every loaded
/// list puts them in place without asking the server.
final _changes = StreamController<Incident>.broadcast(sync: true);

void showChange(Incident incident) => _changes.add(incident);

/// Whether [incident] belongs on the list for [query]. The same rules as
/// `listIncidents` on the server.
bool matchesQuery(IncidentQuery query, Incident incident) {
  final search = query.search.trim().toLowerCase();
  return incident.workspaceId == query.workspaceId &&
      (query.status == null || incident.status == query.status) &&
      (query.priority == null || incident.priority == query.priority) &&
      (query.zone == null || incident.zoneName == query.zone) &&
      (query.category == null || incident.categoryKey == query.category) &&
      (!query.attention ||
          incident.status == IncidentStatus.resolved ||
          (incident.status == IncidentStatus.triaged &&
              incident.needsManualAssignment)) &&
      (!query.overdue || isOverdue(incident)) &&
      (search.isEmpty ||
          incident.title.toLowerCase().contains(search) ||
          incident.description.toLowerCase().contains(search));
}

/// [page] with [changed] put in, replaced or taken out. A report that belongs
/// after the last loaded row is left for "load more".
IncidentPage applyChange(
  IncidentPage page,
  IncidentQuery query,
  Incident changed,
) {
  final items = page.items;
  final at = items.indexWhere((item) => item.id == changed.id);
  if (at >= 0 && changed.updatedAt.isBefore(items[at].updatedAt)) return page;
  final rest = at < 0 ? items : ([...items]..removeAt(at));
  if (!matchesQuery(query, changed)) {
    return at < 0 ? page : (items: rest, hasMore: page.hasMore);
  }
  if (at >= 0) {
    return (items: [...items]..[at] = changed, hasMore: page.hasMore);
  }
  final id = changed.id!;
  final next = rest.indexWhere(
    (item) => query.oldest ? item.id! > id : item.id! < id,
  );
  if (next < 0 && page.hasMore) return page;
  return (
    items: [...rest]..insert(next < 0 ? rest.length : next, changed),
    hasMore: page.hasMore,
  );
}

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
      overdue: query.overdue ? true : null,
      search: query.search.isEmpty ? null : query.search,
      oldestFirst: query.oldest ? true : null,
    );
    return (items: items, hasMore: items.length == limit);
  }

  @override
  Future<IncidentPage> build() {
    ref.watch(authUserIdProvider);
    final changes = _changes.stream.listen(_onChange);
    ref.onDispose(changes.cancel);
    // A refresh keeps as many rows as are already on screen.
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

  void _onChange(Incident changed) {
    if (changed.workspaceId != query.workspaceId) return;
    // The answer on its way may be older than this change, so ask again.
    if (state.isLoading || _loadingMore) return ref.invalidateSelf();
    final page = state.value;
    if (page == null) return;
    final next = applyChange(page, query, changed);
    if (!identical(next, page)) state = AsyncData(next);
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

/// Photos are private: the server checks access before it gives a link or the
/// bytes.
final photoProvider = FutureProvider.autoDispose.family<Uint8List, PhotoKey>((
  ref,
  key,
) async {
  ref.watch(authUserIdProvider);
  return ref.cached(_loadPhoto(key));
});

final _http = http.Client();

/// Straight from storage through a short-lived link when there is one, so the
/// bytes do not take the detour through the server.
Future<Uint8List> _loadPhoto(PhotoKey key) async {
  try {
    final link = await client.upload.getPhotoLink(
      key.workspaceId,
      key.incidentId,
      key.index,
      proof: key.proof,
    );
    if (link != null) {
      final response = await _http
          .get(Uri.parse(link))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) return response.bodyBytes;
    }
  } on RelayException {
    // Not allowed or gone: the other way would say the same.
    rethrow;
  } catch (_) {
    // For example a network that blocks the storage address.
  }
  final data = await (key.proof
      ? client.upload.getProofPhoto
      : client.upload.getPhoto)(key.workspaceId, key.incidentId, key.index);
  return Uint8List.sublistView(data);
}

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
