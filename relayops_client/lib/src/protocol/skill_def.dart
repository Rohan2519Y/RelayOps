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

abstract class SkillDef
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SkillDef._({
    this.id,
    required this.workspaceId,
    required this.key,
    required this.label,
  });

  factory SkillDef({
    int? id,
    required int workspaceId,
    required String key,
    required String label,
  }) = _SkillDefImpl;

  factory SkillDef.fromJson(Map<String, dynamic> jsonSerialization) {
    return SkillDef(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      key: jsonSerialization['key'] as String,
      label: jsonSerialization['label'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  String key;

  String label;

  /// Returns a shallow copy of this [SkillDef]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SkillDef copyWith({
    int? id,
    int? workspaceId,
    String? key,
    String? label,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SkillDef',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'key': key,
      'label': label,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SkillDef',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'key': key,
      'label': label,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SkillDefImpl extends SkillDef {
  _SkillDefImpl({
    int? id,
    required int workspaceId,
    required String key,
    required String label,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         key: key,
         label: label,
       );

  /// Returns a shallow copy of this [SkillDef]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SkillDef copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? key,
    String? label,
  }) {
    return SkillDef(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      key: key ?? this.key,
      label: label ?? this.label,
    );
  }
}
