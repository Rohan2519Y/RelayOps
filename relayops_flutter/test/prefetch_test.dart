import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/features/incidents/incident_providers.dart';
import 'package:relayops_client/relayops_client.dart';

Incident incident(int id) => Incident(
  id: id,
  workspaceId: 7,
  reporterMemberId: 1,
  title: 'Leak $id',
  description: 'Water leak',
  rawText: 'Water leak',
  requiredSkills: [],
  photoUrls: [],
  createdAt: DateTime(2026, 12, 23),
  updatedAt: DateTime(2026, 12, 23),
);

IncidentDetail detail(Incident incident) => IncidentDetail(
  incident: incident,
  reporterName: 'Asha',
  timeline: [],
  isAssignee: false,
  proofCount: 0,
  canCancel: false,
  canAddPhoto: false,
  canAssign: false,
  canReview: false,
  canEditTriage: false,
  canUnmerge: false,
  canReopen: false,
  canRate: false,
  canComment: true,
);

void main() {
  test(
    'when a list shows then only its first reports are loaded ahead',
    () async {
      final requested = <int>[];
      final container = ProviderContainer(
        overrides: [
          incidentProvider.overrideWith((ref, key) async {
            requested.add(key.incidentId);
            await Future<void>.delayed(const Duration(milliseconds: 200));
            return detail(incident(key.incidentId));
          }),
        ],
      );
      addTearDown(container.dispose);
      final ref = container.read(Provider<Ref>((ref) => ref));
      final items = [for (var i = 1; i <= 5; i++) incident(i)];

      prefetchIncidents(ref, items);
      // The same list shown again at once must not start the same loads twice.
      prefetchIncidents(ref, items);
      await Future<void>.delayed(const Duration(milliseconds: 500));

      expect(requested, [1, 2, 3]);
    },
  );

  test('when a load fails then the prefetch ignores it', () async {
    final container = ProviderContainer(
      overrides: [
        incidentProvider.overrideWith((ref, key) async {
          throw StateError('offline');
        }),
      ],
    );
    addTearDown(container.dispose);
    final ref = container.read(Provider<Ref>((ref) => ref));

    prefetchIncidents(ref, [incident(1)]);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    // Nothing was thrown out of the timer: the test would have failed.
    expect(true, isTrue);
  });
}
