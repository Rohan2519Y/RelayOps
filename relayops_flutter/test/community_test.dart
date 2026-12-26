// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/core/strings.dart';
import 'package:relayops/core/theme.dart';
import 'package:relayops/features/analytics/analytics_tab.dart';
import 'package:relayops/features/incidents/incident_screen.dart';
import 'package:relayops/features/incidents/nearby_problems.dart';
import 'package:relayops/widgets/stars.dart';
import 'package:relayops_client/relayops_client.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child, {double scale = 1}) {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        // The real theme: it decides how wide a button is.
        theme: buildTheme(),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(320, 640),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  final problem = NearbyProblem(
    incidentId: 1,
    title: 'Mouse spotted in the cafeteria storage',
    status: IncidentStatus.triaged,
    people: 1,
    joined: false,
  );

  testWidgets('"Me too" can be tapped until you joined', (tester) async {
    var taps = 0;
    await show(tester, NearbyCard(problem, onJoin: () => taps++), scale: 1.5);
    expect(find.textContaining('1 person affected'), findsOneWidget);
    // The title keeps most of the width.
    expect(
      tester.getSize(find.byType(OutlinedButton)).width,
      lessThan(200),
    );
    await tester.tap(find.text(Strings.meToo));
    expect(taps, 1);

    await show(
      tester,
      NearbyCard(
        problem.copyWith(joined: true, people: 2),
        onJoin: () => taps++,
      ),
    );
    expect(find.text(Strings.meToo), findsNothing);
    expect(find.text(Strings.joinedHint), findsOneWidget);
    expect(find.textContaining('2 people affected'), findsOneWidget);
  });

  testWidgets('the reporter taps a star, others only see them', (tester) async {
    int? given;
    await show(tester, RatingCard(null, onRate: (stars) => given = stars));
    expect(find.text(Strings.rateTitle), findsOneWidget);
    await tester.tap(find.byTooltip('4 stars'));
    expect(given, 4);

    await show(tester, const RatingCard(4));
    expect(find.text(Strings.reporterRating), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    expect(find.bySemanticsLabel(RegExp('Rated 4 out of 5')), findsOneWidget);
    expect(tester.widget<Stars>(find.byType(Stars)).value, 4);
  });

  testWidgets('an average shows half a star', (tester) async {
    await show(tester, const Stars(4.5));
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    expect(find.byIcon(Icons.star_half_rounded), findsOneWidget);
  });

  testWidgets('repeat problems fit a small phone with large text', (
    tester,
  ) async {
    await show(
      tester,
      const RepeatsCard([(name: 'Plumbing in Block A', count: 3)]),
      scale: 2,
    );
    expect(find.text('Plumbing in Block A'), findsOneWidget);
    expect(find.text('3 times'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
