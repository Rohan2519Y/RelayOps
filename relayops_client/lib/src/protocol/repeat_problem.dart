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

/// The same kind of problem, reported again and again in one zone.
abstract class RepeatProblem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RepeatProblem._({
    required this.zoneName,
    required this.categoryKey,
    required this.count,
  });

  factory RepeatProblem({
    required String zoneName,
    required String categoryKey,
    required int count,
  }) = _RepeatProblemImpl;

  factory RepeatProblem.fromJson(Map<String, dynamic> jsonSerialization) {
    return RepeatProblem(
      zoneName: jsonSerialization['zoneName'] as String,
      categoryKey: jsonSerialization['categoryKey'] as String,
      count: jsonSerialization['count'] as int,
    );
  }

  String zoneName;

  String categoryKey;

  int count;

  /// Returns a shallow copy of this [RepeatProblem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RepeatProblem copyWith({
    String? zoneName,
    String? categoryKey,
    int? count,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RepeatProblem',
      'zoneName': zoneName,
      'categoryKey': categoryKey,
      'count': count,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RepeatProblem',
      'zoneName': zoneName,
      'categoryKey': categoryKey,
      'count': count,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RepeatProblemImpl extends RepeatProblem {
  _RepeatProblemImpl({
    required String zoneName,
    required String categoryKey,
    required int count,
  }) : super._(
         zoneName: zoneName,
         categoryKey: categoryKey,
         count: count,
       );

  /// Returns a shallow copy of this [RepeatProblem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RepeatProblem copyWith({
    String? zoneName,
    String? categoryKey,
    int? count,
  }) {
    return RepeatProblem(
      zoneName: zoneName ?? this.zoneName,
      categoryKey: categoryKey ?? this.categoryKey,
      count: count ?? this.count,
    );
  }
}
