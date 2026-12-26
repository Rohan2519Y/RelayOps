// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/core/strings.dart';
import 'package:relayops/features/incidents/incident_providers.dart';
import 'package:relayops/features/incidents/incident_screen.dart';
import 'package:relayops/features/live/live_provider.dart';
import 'package:relayops_client/relayops_client.dart';

import 'prefetch_test.dart' show detail, incident;

void main() {
  testWidgets('an open report that is removed says so, one that fails to '
      'refresh stays', (tester) async {
    Object? failure;
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        liveProvider.overrideWithBuild((ref, notifier) => true),
        incidentProvider.overrideWith((ref, key) async {
          if (failure case final error?) throw error;
          return detail(incident(key.incidentId));
        }),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: IncidentScreen(workspaceId: 7, incidentId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Water leak'), findsOneWidget);

    failure = StateError('offline');
    container.invalidate(incidentProvider);
    await tester.pumpAndSettle();
    expect(find.text('Water leak'), findsOneWidget);

    failure = RelayException(
      code: RelayErrorCode.notFound,
      message: 'Incident not found.',
    );
    container.invalidate(incidentProvider);
    await tester.pumpAndSettle();
    expect(find.text('Water leak'), findsNothing);
    expect(find.text(Strings.reportGone), findsOneWidget);
  });
}
