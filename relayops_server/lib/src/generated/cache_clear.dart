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
import 'package:serverpod/serverpod.dart' as _is;

/// Tells the other server instances to drop a cached entry.
abstract class CacheClear
    implements _is.SerializableModel, _is.ProtocolSerialization {
  CacheClear._({this.key});

  factory CacheClear({String? key}) = _CacheClearImpl;

  factory CacheClear.fromJson(Map<String, dynamic> jsonSerialization) {
    return CacheClear(key: jsonSerialization['key'] as String?);
  }

  /// Null clears everything.
  String? key;

  /// Returns a shallow copy of this [CacheClear]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CacheClear copyWith({String? key});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CacheClear',
      if (key != null) 'key': key,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CacheClearImpl extends CacheClear {
  _CacheClearImpl({String? key}) : super._(key: key);

  /// Returns a shallow copy of this [CacheClear]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CacheClear copyWith({Object? key = _Undefined}) {
    return CacheClear(key: key is String? ? key : this.key);
  }
}
