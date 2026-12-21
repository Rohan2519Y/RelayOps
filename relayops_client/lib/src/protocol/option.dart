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

/// A stored key and the label shown for it.
abstract class Option
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Option._({
    required this.key,
    required this.label,
  });

  factory Option({
    required String key,
    required String label,
  }) = _OptionImpl;

  factory Option.fromJson(Map<String, dynamic> jsonSerialization) {
    return Option(
      key: jsonSerialization['key'] as String,
      label: jsonSerialization['label'] as String,
    );
  }

  String key;

  String label;

  /// Returns a shallow copy of this [Option]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Option copyWith({
    String? key,
    String? label,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Option',
      'key': key,
      'label': label,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Option',
      'key': key,
      'label': label,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _OptionImpl extends Option {
  _OptionImpl({
    required String key,
    required String label,
  }) : super._(
         key: key,
         label: label,
       );

  /// Returns a shallow copy of this [Option]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Option copyWith({
    String? key,
    String? label,
  }) {
    return Option(
      key: key ?? this.key,
      label: label ?? this.label,
    );
  }
}
