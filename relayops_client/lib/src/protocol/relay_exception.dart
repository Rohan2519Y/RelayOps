/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'relay_error_code.dart' as _irtukar9;

/// A user-facing error. The message is safe to show in the app.
abstract class RelayException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  RelayException._({
    required this.code,
    required this.message,
  });

  factory RelayException({
    required _irtukar9.RelayErrorCode code,
    required String message,
  }) = _RelayExceptionImpl;

  factory RelayException.fromJson(Map<String, dynamic> jsonSerialization) {
    return RelayException(
      code: _irtukar9.RelayErrorCode.fromJson(
        (jsonSerialization['code'] as String),
      ),
      message: jsonSerialization['message'] as String,
    );
  }

  _irtukar9.RelayErrorCode code;

  String message;

  /// Returns a shallow copy of this [RelayException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RelayException copyWith({
    _irtukar9.RelayErrorCode? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RelayException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RelayException',
      'code': code.toJson(),
      'message': message,
    };
  }

  @override
  String toString() {
    return 'RelayException(code: $code, message: $message)';
  }
}

class _RelayExceptionImpl extends RelayException {
  _RelayExceptionImpl({
    required _irtukar9.RelayErrorCode code,
    required String message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [RelayException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RelayException copyWith({
    _irtukar9.RelayErrorCode? code,
    String? message,
  }) {
    return RelayException(
      code: code ?? this.code,
      message: message ?? this.message,
    );
  }
}
