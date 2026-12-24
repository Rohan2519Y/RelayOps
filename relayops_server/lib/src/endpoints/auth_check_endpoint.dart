import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../util/rate_limiter.dart';

/// Lets the sign-up form say "already registered" instead of waiting for a
/// code that is never sent.
///
/// Trade-off: this tells anyone which emails have an account. Accepted for
/// the friendlier flow; the call is rate limited to slow down bulk probing.
class AuthCheckEndpoint extends Endpoint {
  static const _limiter = AttemptLimiter(
    'email-check',
    limit: 60,
    window: Duration(minutes: 1),
  );

  @override
  bool get requireLogin => false;

  Future<bool> isEmailRegistered(Session session, String email) async {
    await _limiter.acquire(session, 'global');
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || normalized.length > 320) return false;
    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(normalized),
    );
    return account != null;
  }
}
