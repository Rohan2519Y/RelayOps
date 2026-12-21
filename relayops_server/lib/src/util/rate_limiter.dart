import '../generated/protocol.dart';

/// Sliding-window limit per key.
///
/// Assumption: the MVP runs a single server instance, so counts are kept in
/// memory and reset on restart.
class AttemptLimiter {
  AttemptLimiter({required this.limit, required this.window});

  final int limit;
  final Duration window;
  final _hits = <String, List<DateTime>>{};

  /// Records an attempt for [key], or throws when the limit is used up.
  void acquire(String key) {
    final cutoff = DateTime.now().subtract(window);
    final hits = _hits.putIfAbsent(key, () => [])
      ..removeWhere((time) => time.isBefore(cutoff));
    if (hits.length >= limit) {
      throw RelayException(
        code: RelayErrorCode.rateLimited,
        message: 'Too many attempts. Please wait a few minutes and try again.',
      );
    }
    hits.add(DateTime.now());
  }

  /// Gives back the latest attempt, so that successful calls do not count.
  void release(String key) {
    final hits = _hits[key];
    if (hits != null && hits.isNotEmpty) hits.removeLast();
  }
}
