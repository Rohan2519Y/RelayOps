import 'dart:io';

import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';

import 'src/generated/serverpod.dart';
import 'src/seed/demo_seed.dart';
import 'src/services/scheduler.dart';
import 'src/services/server_cache.dart';
import 'src/web/api_docs.dart';
import 'src/web/browser_permission.dart';
import 'src/web/compression.dart';
import 'src/web/shared_page.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod. The generated Serverpod class is already connected
  // with your project's generated code.
  final pod = Serverpod(args, httpOptionsResponseHeaders: browserPermission);

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      // The default setup works with Serverpod Cloud without configuration. In
      // development the verification codes are logged to the console, and in
      // staging and production they are sent through the Serverpod Cloud email
      // service. If you want to use a custom provider for sending emails, use
      // `EmailIdpConfigFromPasswords`.
      ServerpodCloudEmailIdpConfig(
        appDisplayName: 'RelayOps',
      ),
    ],
  );

  // Configure cloud storage.
  // This setup works with Serverpod Cloud without extra configuration.
  // If you want to use a custom provider for cloud storage, replace these
  // with your preferred provider.
  pod.addCloudStorage(
    await ServerpodCloudProvider.private(
      fallback: () => DatabaseCloudStorage('private'),
    ),
  );
  pod.addCloudStorage(
    await ServerpodCloudProvider.public(
      fallback: () => DatabaseCloudStorage('public'),
    ),
  );

  // The API documentation: a page to read and try it, and the same description
  // as a file for Swagger or Postman. See tool/openapi.dart.
  if (pod.config.webServer != null) serveApiDocs(pod.webServer);

  // Serves the Flutter web build (run `serverpod run flutter_build` first).
  // Skipped when the web server is not configured or the build is missing.
  final webDir = Directory('web/app');
  if (pod.config.webServer != null && webDir.existsSync()) {
    pod.webServer.addMiddleware(gzipMiddleware(), '/');
    pod.webServer.addMiddleware(sharedPageMiddleware(), '/');
    pod.webServer.addRoute(FlutterRoute(webDir));
  }

  // Start the server.
  await pod.start();

  // Hears from other instances when a cached entry is out of date.
  await ServerCache.listen(pod);

  // Retries reports whose triage did not finish and tasks left unaccepted.
  await Scheduler.start(pod);

  // A ready-made workspace and logins for showing the app.
  await DemoSeed.run(pod);
}
