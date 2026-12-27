import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'strings.dart';

/// A message that is safe to show for [error].
String errorMessage(Object error) {
  if (error is RelayException) return error.message;
  if (error is ServerpodClientNetworkException) {
    return Strings.serverUnreachable;
  }
  return Strings.somethingWrong;
}

/// What went wrong while signing in or creating an account. Serverpod explains
/// what the person can put right, such as a wrong password or an expired code.
String signInErrorMessage(Object error) => switch (error) {
  InvalidEmailException(:final reason) => '$reason.',
  UserFacingException(
    originalException: ServerpodClientNetworkException(),
  ) =>
    Strings.serverUnreachable,
  UserFacingException(originalException: ServerpodClientException()) =>
    Strings.signInFailed,
  UserFacingException(:final message) => message,
  _ => Strings.signInFailed,
};

/// Whether what was asked for is gone, or no longer for this member to see.
bool isGone(Object? error) =>
    error is RelayException && error.code == RelayErrorCode.notFound;
