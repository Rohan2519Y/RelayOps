import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/features/incidents/incident_providers.dart';
import 'package:relayops_client/relayops_client.dart';

Incident report(
  int id, {
  IncidentStatus status = IncidentStatus.triaged,
  String title = 'Leak',
  int minute = 0,
  bool manual = false,
}) => Incident(
  id: id,
  workspaceId: 7,
  reporterMemberId: 1,
  title: title,
  description: 'Water on the floor',
  rawText: 'Water on the floor',
  requiredSkills: [],
  photoUrls: [],
  status: status,
  needsManualAssignment: manual,
  createdAt: DateTime(2026, 12, 24),
  updatedAt: DateTime(2026, 12, 24, 10, minute),
);

IncidentQuery query({
  IncidentStatus? status,
  String search = '',
  bool oldest = false,
  bool attention = false,
}) => (
  workspaceId: 7,
  status: status,
  priority: null,
  zone: null,
  category: null,
  attention: attention,
  overdue: false,
  search: search,
  oldest: oldest,
);

List<int?> ids(IncidentPage page) => [for (final i in page.items) i.id];

void main() {
  final page = (items: [report(9), report(5), report(2)], hasMore: true);

  test('a new report goes to its place in either order', () {
    expect(ids(applyChange(page, query(), report(10))), [10, 9, 5, 2]);
    expect(ids(applyChange(page, query(), report(7))), [9, 7, 5, 2]);
    final oldest = (items: [report(2), report(5)], hasMore: false);
    expect(ids(applyChange(oldest, query(oldest: true), report(4))), [2, 4, 5]);
    expect(ids(applyChange(oldest, query(oldest: true), report(8))), [2, 5, 8]);
  });

  test('a report beyond the loaded rows waits for "load more"', () {
    expect(ids(applyChange(page, query(), report(1))), [9, 5, 2]);
    final all = (items: page.items, hasMore: false);
    expect(ids(applyChange(all, query(), report(1))), [9, 5, 2, 1]);
  });

  test('a changed report is replaced, unless the change is older', () {
    final newer = report(5, status: IncidentStatus.assigned, minute: 5);
    final once = applyChange(page, query(), newer);
    expect(once.items[1].status, IncidentStatus.assigned);
    final late = applyChange(once, query(), report(5, minute: 1));
    expect(late.items[1].status, IncidentStatus.assigned);
  });

  test('a report moves between filtered lists when its status changes', () {
    final assigned = report(5, status: IncidentStatus.assigned, minute: 1);
    final triaged = query(status: IncidentStatus.triaged);
    expect(ids(applyChange(page, triaged, assigned)), [9, 2]);
    const empty = (items: <Incident>[], hasMore: false);
    final target = query(status: IncidentStatus.assigned);
    expect(ids(applyChange(empty, target, assigned)), [5]);
  });

  test('search and attention follow the server rules', () {
    expect(matchesQuery(query(search: ' WATER '), report(1)), isTrue);
    expect(matchesQuery(query(search: 'lamp'), report(1)), isFalse);
    expect(matchesQuery(query(attention: true), report(1)), isFalse);
    expect(
      matchesQuery(query(attention: true), report(1, manual: true)),
      isTrue,
    );
  });
}
