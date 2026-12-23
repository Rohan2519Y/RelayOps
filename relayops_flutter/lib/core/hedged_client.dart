import 'dart:async';

import 'package:http/http.dart' as http;

/// Sends a read again when its first try is slow, and uses whichever answer
/// arrives first.
///
/// From far away the platform answers most calls in about 0.4 s, but now and
/// then one takes 1.5 s. A second try started a little after the first usually
/// escapes the slow one. Only calls that change nothing are repeated, so a
/// repeat is always safe. A failed first try is repeated once at once.
class HedgedClient extends http.BaseClient {
  HedgedClient(this._inner, {this.after = const Duration(milliseconds: 550)});

  final http.Client _inner;

  /// How long the first try may take before a second one starts.
  final Duration after;

  /// Endpoint methods that only read. Photos are left out: they are large.
  static const reads = {
    'listMyWorkspaces',
    'getWorkspace',
    'openWorkspace',
    'myProfile',
    'myTasks',
    'dashboardSummary',
    'workspaceMetadata',
    'listMembers',
    'listCandidates',
    'isDemoWorkspace',
    'analytics',
    'listIncidents',
    'getIncident',
    'listZones',
  };

  /// Calls to this endpoint path, such as `/incident/getIncident`.
  static bool isRead(Uri url) =>
      url.pathSegments.length >= 2 && reads.contains(url.pathSegments.last);

  /// How many second tries were started (for checks and tests).
  int hedges = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (request is! http.Request || !isRead(request.url)) {
      return _inner.send(request);
    }
    final method = request.method;
    final url = request.url;
    final headers = Map<String, String>.of(request.headers);
    final body = request.bodyBytes;
    http.Request copy() => http.Request(method, url)
      ..headers.addAll(headers)
      ..bodyBytes = body;

    final done = Completer<http.StreamedResponse>();
    var started = 0;
    var running = 0;
    Timer? timer;

    void launch(http.Request next) {
      started++;
      running++;
      _inner
          .send(next)
          .then(
            (response) {
              running--;
              if (done.isCompleted) {
                // The other try won. Let this one go.
                response.stream.drain<void>().ignore();
                return;
              }
              timer?.cancel();
              done.complete(response);
            },
            onError: (Object error, StackTrace stack) {
              running--;
              if (done.isCompleted) return;
              if (started < 2) {
                // Failed early: try once more at once.
                timer?.cancel();
                hedges++;
                launch(copy());
              } else if (running == 0) {
                done.completeError(error, stack);
              }
            },
          );
    }

    launch(request);
    timer = Timer(after, () {
      if (done.isCompleted || started >= 2) return;
      hedges++;
      launch(copy());
    });
    return done.future;
  }

  @override
  void close() => _inner.close();
}
