import 'dart:io';

import 'package:serverpod/serverpod.dart';

/// Serves the API documentation at `/docs`, and the OpenAPI description it is
/// made from at `/docs/openapi.json`. Both are plain files without data or
/// secrets: a call from the page has the rights of whoever signs in there.
void serveApiDocs(WebServer server) {
  final page = File('web/docs/index.html');
  final description = File('web/docs/openapi.json');
  if (!page.existsSync() || !description.existsSync()) return;
  server.addRoute(StaticRoute.file(page), '/docs');
  server.addRoute(StaticRoute.file(description), '/docs/openapi.json');
}
