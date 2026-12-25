import 'package:serverpod/serverpod.dart';

/// Lets the CDN keep the app's page (`index.html`), as it does the other files.
///
/// Without it every visit waits for this server, and for it to wake up if it
/// was idle. The page is the same for everyone and holds no data: it only shows
/// the splash and loads `flutter_bootstrap.js`, so an old copy does no harm.
/// Browsers still ask the CDN each time.
Middleware sharedPageMiddleware() => (Handler next) {
  return (Request req) async {
    final result = await next(req);
    if (result is! Response || result.statusCode != 200) return result;
    if (result.body.bodyType?.mimeType != MimeType.html) return result;
    return result.copyWith(
      headers: result.headers.transform((headers) {
        headers['cache-control'] = ['public, max-age=0, s-maxage=86400'];
      }),
    );
  };
};
