import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Keeps what was loaded for a while after its screen is gone, so going back
/// shows it at once. Live events and pull to refresh still replace it.
const _keepFor = Duration(minutes: 5);

final _kept = <KeepAliveLink>{};

/// Call when the account changes: nothing of one user may be shown to another.
void forgetCached() {
  for (final link in _kept.toList()) {
    link.close();
  }
  _kept.clear();
}

extension CacheRef on Ref {
  /// Only successful loads are kept, so an error is tried again next time.
  Future<T> cached<T>(Future<T> load) async {
    final value = await load;
    if (!mounted) return value;
    final link = keepAlive();
    _kept.add(link);
    Timer? expiry;
    onCancel(() => expiry = Timer(_keepFor, link.close));
    onResume(() => expiry?.cancel());
    onDispose(() {
      expiry?.cancel();
      _kept.remove(link);
    });
    return value;
  }
}
