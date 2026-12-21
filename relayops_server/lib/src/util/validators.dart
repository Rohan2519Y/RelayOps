import '../generated/protocol.dart';

/// Returns [value] trimmed, or throws if its length is out of range.
String requireText(
  String value, {
  required String field,
  required int maxLength,
  int minLength = 1,
}) {
  final text = value.trim();
  if (text.length < minLength || text.length > maxLength) {
    throw RelayException(
      code: RelayErrorCode.invalidInput,
      message: '$field must be $minLength to $maxLength characters.',
    );
  }
  return text;
}
