// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/core/strings.dart';
import 'package:relayops/core/theme.dart';
import 'package:relayops/features/home/home_page.dart';

void main() {
  Future<void> open(WidgetTester tester, Size size, double text) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: const HomePage(),
      ),
    );
  }

  for (final (size, text) in [
    (const Size(320, 640), 1.0),
    (const Size(390, 844), 1.6),
    (const Size(768, 1024), 1.0),
    (const Size(1440, 900), 1.0),
  ]) {
    testWidgets('fits ${size.width} wide at text size $text', (tester) async {
      await open(tester, size, text);
      expect(find.text(Strings.homeTitle), findsOneWidget);
      expect(find.text(Strings.demoAdmin), findsOneWidget);
      // Scrolls through all of it; an overflow would fail the test.
      await tester.scrollUntilVisible(
        find.text(Strings.builtWith),
        400,
        scrollable: find.byType(Scrollable).first,
      );
    });
  }

  testWidgets('the example report goes through its steps', (tester) async {
    await open(tester, const Size(1440, 900), 1);
    expect(find.text(Strings.statuses['reported']!), findsWidgets);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text(Strings.statuses['verified']!), findsOneWidget);
  });
}
