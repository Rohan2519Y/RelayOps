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
import 'package:relayops_client/src/protocol/protocol.dart' as _ihnpynzg;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'priority.dart' as _isecxwh3;

abstract class Category
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Category._({
    this.id,
    required this.workspaceId,
    required this.key,
    required this.label,
    required this.defaultPriority,
    required this.defaultSkills,
    bool? isActive,
  }) : isActive = isActive ?? true;

  factory Category({
    int? id,
    required int workspaceId,
    required String key,
    required String label,
    required _isecxwh3.Priority defaultPriority,
    required List<String> defaultSkills,
    bool? isActive,
  }) = _CategoryImpl;

  factory Category.fromJson(Map<String, dynamic> jsonSerialization) {
    return Category(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      key: jsonSerialization['key'] as String,
      label: jsonSerialization['label'] as String,
      defaultPriority: _isecxwh3.Priority.fromJson(
        (jsonSerialization['defaultPriority'] as String),
      ),
      defaultSkills: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['defaultSkills'],
      ),
      isActive: jsonSerialization['isActive'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  String key;

  String label;

  _isecxwh3.Priority defaultPriority;

  List<String> defaultSkills;

  bool isActive;

  /// Returns a shallow copy of this [Category]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Category copyWith({
    int? id,
    int? workspaceId,
    String? key,
    String? label,
    _isecxwh3.Priority? defaultPriority,
    List<String>? defaultSkills,
    bool? isActive,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Category',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'key': key,
      'label': label,
      'defaultPriority': defaultPriority.toJson(),
      'defaultSkills': defaultSkills.toJson(),
      'isActive': isActive,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Category',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'key': key,
      'label': label,
      'defaultPriority': defaultPriority.toJson(),
      'defaultSkills': defaultSkills.toJson(),
      'isActive': isActive,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CategoryImpl extends Category {
  _CategoryImpl({
    int? id,
    required int workspaceId,
    required String key,
    required String label,
    required _isecxwh3.Priority defaultPriority,
    required List<String> defaultSkills,
    bool? isActive,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         key: key,
         label: label,
         defaultPriority: defaultPriority,
         defaultSkills: defaultSkills,
         isActive: isActive,
       );

  /// Returns a shallow copy of this [Category]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Category copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? key,
    String? label,
    _isecxwh3.Priority? defaultPriority,
    List<String>? defaultSkills,
    bool? isActive,
  }) {
    return Category(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      key: key ?? this.key,
      label: label ?? this.label,
      defaultPriority: defaultPriority ?? this.defaultPriority,
      defaultSkills:
          defaultSkills ?? this.defaultSkills.map((e0) => e0).toList(),
      isActive: isActive ?? this.isActive,
    );
  }
}
