import 'package:shared_preferences/shared_preferences.dart';

const _key = 'onboarded';

/// Whether the introduction still has to be shown.
var firstRun = false;

Future<void> loadFirstRun() async {
  firstRun = !(await SharedPreferencesAsync().getBool(_key) ?? false);
}

Future<void> finishFirstRun() async {
  firstRun = false;
  await SharedPreferencesAsync().setBool(_key, true);
}
