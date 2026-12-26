// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/core/strings.dart';
import 'package:relayops/features/incidents/incident_providers.dart';
import 'package:relayops/features/notices/notices_screen.dart';
import 'package:relayops/widgets/due_label.dart';
import 'package:relayops_client/relayops_client.dart';

Incident incident({
  Duration left = const Duration(hours: 1, minutes: 5, seconds: 30),
  IncidentStatus status = IncidentStatus.accepted,
  int? duplicateOf,
  Duration? resolvedBeforeDue,
}) {
  final due = DateTime.now().add(left);
  return Incident(
    id: 1,
    workspaceId: 1,
    reporterMemberId: 1,
    title: 'Water leaking',
    description: 'Water leaking',
    rawText: 'Water leaking',
    requiredSkills: [],
    photoUrls: [],
    status: status,
    duplicateOfId: duplicateOf,
    dueAt: due,
    resolvedAt: resolvedBeforeDue == null
        ? null
        : due.subtract(resolvedBeforeDue),
  );
}

void main() {
  Future<void> show(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

  testWidgets('counts down, then says how late it is', (tester) async {
    await show(tester, DueLabel(incident()));
    expect(find.text('1h 5m left'), findsOneWidget);
    await show(
      tester,
      DueLabel(incident(left: const Duration(minutes: -12, seconds: -5))),
    );
    expect(find.text('12m late'), findsOneWidget);
  });

  testWidgets('a merged or finished report has no time running', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          DueLabel(incident(duplicateOf: 9)),
          DueLabel(
            incident(
              status: IncidentStatus.resolved,
              resolvedBeforeDue: Duration.zero,
            ),
          ),
        ],
      ),
    );
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('a finished report says whether it was in time', (tester) async {
    Incident done(int minutes) => incident(
      status: IncidentStatus.verified,
      resolvedBeforeDue: Duration(minutes: minutes),
    );
    await show(tester, DueLabel(done(5), withResult: true));
    expect(find.text(Strings.fixedInTime), findsOneWidget);
    await show(tester, DueLabel(done(-5), withResult: true));
    expect(find.text(Strings.fixedLate), findsOneWidget);
  });

  test('the overdue filter follows the server rule', () {
    final all = allIncidents(1);
    final query = (
      workspaceId: all.workspaceId,
      status: all.status,
      priority: all.priority,
      zone: all.zone,
      category: all.category,
      attention: all.attention,
      overdue: true,
      search: all.search,
      oldest: all.oldest,
    );
    const late = Duration(minutes: -1);
    expect(matchesQuery(query, incident()), isFalse);
    expect(matchesQuery(query, incident(left: late)), isTrue);
    expect(
      matchesQuery(query, incident(left: late, duplicateOf: 9)),
      isFalse,
    );
    expect(
      matchesQuery(
        query,
        incident(left: late, status: IncidentStatus.resolved),
      ),
      isFalse,
    );
  });

  testWidgets('every kind of notice has its own sentence', (tester) async {
    for (final type in NoticeType.values) {
      expect(Strings.noticeText(type.name, 'Ravi'), isNot('Something changed'));
    }
    var opened = false;
    await show(
      tester,
      NoticeCard(
        Notice(
          id: 1,
          workspaceId: 1,
          memberId: 1,
          incidentId: 1,
          type: NoticeType.comment,
          title: 'Water leaking',
          actorName: 'Ravi Kumar',
          detail: 'On my way',
        ),
        onTap: () => opened = true,
      ),
    );
    expect(find.text('Ravi Kumar commented'), findsOneWidget);
    expect(find.text('“On my way”'), findsOneWidget);
    expect(find.text('Just now'), findsOneWidget);
    await tester.tap(find.byType(NoticeCard));
    expect(opened, isTrue);
  });
}
