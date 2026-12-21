import 'package:relayops_client/relayops_client.dart';

import 'strings.dart';

/// A message that is safe to show for [error].
String errorMessage(Object error) {
  if (error is RelayException) return error.message;
  if (error is ServerpodClientNetworkException) {
    return Strings.serverUnreachable;
  }
  return Strings.somethingWrong;
}
