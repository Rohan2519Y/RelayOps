// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/features/incidents/incident_card.dart';
import 'package:relayops_client/relayops_client.dart';

Incident incident({TriageSource? triageSource}) => Incident(
  id: 1,
  workspaceId: 1,
  reporterMemberId: 1,
  title: 'Water leaking',
  description: 'Water leaking',
  rawText: 'Water leaking',
  priority: Priority.high,
  triageSource: triageSource,
  categoryKey: triageSource == null ? null : 'crowd_control',
  zoneName: 'Lobby',
  requiredSkills: [],
  photoUrls: [],
);

Future<void> pumpCard(WidgetTester tester, Incident incident) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: IncidentCard(incident, onTap: () {})),
      ),
    );

void main() {
  testWidgets('shows no priority before triage', (tester) async {
    await pumpCard(tester, incident());

    expect(find.text('Water leaking'), findsOneWidget);
    expect(find.text('Reported'), findsOneWidget);
    expect(find.text('High'), findsNothing);
  });

  testWidgets('shows the priority once triaged', (tester) async {
    await pumpCard(tester, incident(triageSource: TriageSource.rules));

    expect(find.text('High'), findsOneWidget);
    expect(find.textContaining('Crowd control · Lobby'), findsOneWidget);
  });
}
