import 'package:serverpod/serverpod.dart';

/// The answer to a browser asking whether the web app may call the API, which
/// has another address. Browsers ask before the first call to each method, a
/// full round trip. Serverpod's default answer is forgotten after seconds;
/// this one is remembered for two hours, the longest Chrome allows.
final browserPermission = Headers.build((headers) {
  headers.accessControlAllowHeaders = AccessControlAllowHeadersHeader.headers(
    // The same as Serverpod's default.
    [
      'Content-Type',
      'Authorization',
      'Accept',
      'User-Agent',
      'X-Requested-With',
      'X-Serverpod-Auth-Mode',
      'X-Serverpod-Base-Path',
    ],
  );
  headers.accessControlMaxAge = const Duration(hours: 2).inSeconds;
});
