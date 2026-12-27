// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/core/errors.dart';
import 'package:relayops/core/strings.dart';
import 'package:relayops/features/incidents/incident_providers.dart';
import 'package:relayops/features/incidents/nearby_problems.dart';
import 'package:relayops/features/incidents/report_screen.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

void main() {
  testWidgets('a report error goes away once it is put right', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          zonesProvider.overrideWith((ref, id) async => ['Lobby', 'Roof']),
          nearbyProvider.overrideWithBuild((ref, notifier) async => []),
        ],
        child: const MaterialApp(home: ReportScreen(workspaceId: 7)),
      ),
    );
    await tester.pumpAndSettle();

    // Nothing is complained about before the first try.
    await tester.enterText(find.byType(TextFormField), 'a');
    await tester.pumpAndSettle();
    expect(find.text(Strings.reportError), findsNothing);

    await tester.tap(find.text(Strings.send));
    await tester.pumpAndSettle();
    expect(find.text(Strings.reportError), findsOneWidget);
    expect(find.text(Strings.zoneError), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Water leak');
    await tester.pumpAndSettle();
    expect(find.text(Strings.reportError), findsNothing);
    expect(find.text(Strings.zoneError), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Roof').last);
    await tester.pumpAndSettle();
    expect(find.text(Strings.zoneError), findsNothing);
  });

  test('sign-in says what the person can put right', () {
    expect(
      signInErrorMessage(
        UserFacingException(
          'Invalid email or password.',
          originalException: StateError('refused by the server'),
        ),
      ),
      'Invalid email or password.',
    );
    expect(
      signInErrorMessage(const InvalidEmailException('Invalid email address')),
      'Invalid email address.',
    );
    expect(signInErrorMessage(StateError('inside')), Strings.signInFailed);
  });
}
