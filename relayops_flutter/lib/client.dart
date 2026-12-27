import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

import 'core/hedged_client.dart';

// When you are running the app on a physical device, you need to set the
// server URL to the IP address of your computer. You can find the IP
// address by running `ipconfig` on Windows or `ifconfig` on Mac/Linux.
//
// You can set the variable when running or building your app like this:
// E.g. `flutter run --dart-define=SERVER_URL=https://api.example.com/`.
//
// Otherwise, the server URL is fetched from the assets/config.json file or
// defaults to http://$localhost:8080/ if not found.
// Release builds use the deployed server unless SERVER_URL says otherwise.
const _productionUrl = 'https://relayops.api.serverpod.space/';

Future<String> get serverUrl async => kReleaseMode
    ? const String.fromEnvironment('SERVER_URL', defaultValue: _productionUrl)
    : await getServerUrl();

/// Sets up a global client object that can be used to talk to the server from
/// anywhere in our app. The client is generated from your server code
/// and is set up to connect to a Serverpod running on a local server on
/// the default port. You will need to modify this to connect to staging or
/// production servers.
/// In a larger app, you may want to use the dependency injection of your choice
/// instead of using a global client object. This is just a simple example.
late final Client client;

Future<void> initializeClient() async {
  client =
      Client(
          await serverUrl,
          // A sleeping cloud server can take longer than the default to wake.
          connectionTimeout: const Duration(seconds: 40),
          // The live connection normally opens within two seconds. Give up on
          // one that hangs soon, as LiveNotifier then tries again: the default
          // of 20 seconds would show "offline" all that time. In a browser
          // web/index.html closes it a little earlier.
          streamingConnectionTimeout: const Duration(seconds: 8),
          // Reads that are slow get a second try (see HedgedClient). Not in a
          // browser: there a first call also waits for a permission check, so
          // nearly every one would look slow and be sent twice.
          httpClientOverride: kIsWeb ? null : HedgedClient(http.Client()),
        )
        ..connectivityMonitor = FlutterConnectivityMonitor()
        ..authSessionManager = FlutterAuthSessionManager();
  // Read the stored session first, so a signed-in user is not shown the
  // sign-in screen. Checking it with the server must not delay start-up.
  await client.auth.restore();
  // Offline is fine here: the screens show their own connection errors.
  client.auth.validateAuthentication().ignore();
}
