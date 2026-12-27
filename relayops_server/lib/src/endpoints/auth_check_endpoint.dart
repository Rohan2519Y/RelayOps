import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../util/rate_limiter.dart';

/// Lets the sign-up form say "already registered" instead of waiting for a
/// code that is never sent.
///
/// Trade-off: this tells anyone which emails have an account. Accepted for
/// the friendlier flow; the call is rate limited to slow down bulk probing.
class AuthCheckEndpoint extends Endpoint {
  /// Generous, because a whole campus can share one address.
  static const _perVisitor = AttemptLimiter(
    'email-check',
    limit: 60,
    window: Duration(minutes: 1),
  );

  /// The address comes from a header that a caller can fake, so the total is
  /// limited too.
  static const _total = AttemptLimiter(
    'email-check-total',
    limit: 600,
    window: Duration(minutes: 1),
  );

  @override
  bool get requireLogin => false;

  /// Whether an account with this email exists.
  Future<bool> isEmailRegistered(Session session, String email) async {
    final visitor = session.request?.remoteInfo ?? 'unknown';
    await _perVisitor.acquire(
      session,
      visitor.length > 64 ? visitor.substring(0, 64) : visitor,
    );
    await _total.acquire(session, 'all');
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || normalized.length > 320) return false;
    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(normalized),
    );
    return account != null;
  }
}
