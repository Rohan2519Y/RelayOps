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
import 'package:relayops_server/src/generated/protocol.dart' as _iw1xzc72;
import 'package:serverpod/serverpod.dart' as _is;
import 'category.dart' as _issw2w8j;
import 'skill_def.dart' as _ikqjz5j5;
import 'zone.dart' as _ixcxr4o1;

/// A workspace's active categories, zones and skills, as one object so the
/// server can cache it (they are only written when a workspace is created).
/// Server only: never sent to the app.
abstract class WorkspaceRules
    implements _is.SerializableModel, _is.ProtocolSerialization {
  WorkspaceRules._({
    required this.categories,
    required this.zones,
    required this.skills,
  });

  factory WorkspaceRules({
    required List<_issw2w8j.Category> categories,
    required List<_ixcxr4o1.Zone> zones,
    required List<_ikqjz5j5.SkillDef> skills,
  }) = _WorkspaceRulesImpl;

  factory WorkspaceRules.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceRules(
      categories: _iw1xzc72.Protocol().deserialize<List<_issw2w8j.Category>>(
        jsonSerialization['categories'],
      ),
      zones: _iw1xzc72.Protocol().deserialize<List<_ixcxr4o1.Zone>>(
        jsonSerialization['zones'],
      ),
      skills: _iw1xzc72.Protocol().deserialize<List<_ikqjz5j5.SkillDef>>(
        jsonSerialization['skills'],
      ),
    );
  }

  List<_issw2w8j.Category> categories;

  List<_ixcxr4o1.Zone> zones;

  List<_ikqjz5j5.SkillDef> skills;

  /// Returns a shallow copy of this [WorkspaceRules]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  WorkspaceRules copyWith({
    List<_issw2w8j.Category>? categories,
    List<_ixcxr4o1.Zone>? zones,
    List<_ikqjz5j5.SkillDef>? skills,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceRules',
      'categories': categories.toJson(valueToJson: (v) => v.toJson()),
      'zones': zones.toJson(valueToJson: (v) => v.toJson()),
      'skills': skills.toJson(valueToJson: (v) => v.toJson()),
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

class _WorkspaceRulesImpl extends WorkspaceRules {
  _WorkspaceRulesImpl({
    required List<_issw2w8j.Category> categories,
    required List<_ixcxr4o1.Zone> zones,
    required List<_ikqjz5j5.SkillDef> skills,
  }) : super._(
         categories: categories,
         zones: zones,
         skills: skills,
       );

  /// Returns a shallow copy of this [WorkspaceRules]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  WorkspaceRules copyWith({
    List<_issw2w8j.Category>? categories,
    List<_ixcxr4o1.Zone>? zones,
    List<_ikqjz5j5.SkillDef>? skills,
  }) {
    return WorkspaceRules(
      categories:
          categories ?? this.categories.map((e0) => e0.copyWith()).toList(),
      zones: zones ?? this.zones.map((e0) => e0.copyWith()).toList(),
      skills: skills ?? this.skills.map((e0) => e0.copyWith()).toList(),
    );
  }
}
