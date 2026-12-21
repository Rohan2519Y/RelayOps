import 'package:flutter/foundation.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client.dart';
import 'core/first_run.dart';
import 'core/router.dart';
import 'core/strings.dart';
import 'core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Inter',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  await Future.wait([initializeClient(), loadFirstRun()]);
  // Failed requests show a "Try again" button instead of retrying silently.
  runApp(ProviderScope(retry: (_, _) => null, child: const RelayOpsApp()));
}

class RelayOpsApp extends StatefulWidget {
  const RelayOpsApp({super.key});

  @override
  State<RelayOpsApp> createState() => _RelayOpsAppState();
}

class _RelayOpsAppState extends State<RelayOpsApp> {
  final _router = buildRouter();
  final _theme = buildTheme();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: Strings.appName,
    theme: _theme,
    routerConfig: _router,
  );
}
