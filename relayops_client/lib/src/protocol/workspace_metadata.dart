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
import 'option.dart' as _i2sxqylm;

/// What the pickers offer.
abstract class WorkspaceMetadata
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WorkspaceMetadata._({
    required this.categories,
    required this.zones,
    required this.skills,
  });

  factory WorkspaceMetadata({
    required List<_i2sxqylm.Option> categories,
    required List<String> zones,
    required List<_i2sxqylm.Option> skills,
  }) = _WorkspaceMetadataImpl;

  factory WorkspaceMetadata.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceMetadata(
      categories: _ihnpynzg.Protocol().deserialize<List<_i2sxqylm.Option>>(
        jsonSerialization['categories'],
      ),
      zones: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['zones'],
      ),
      skills: _ihnpynzg.Protocol().deserialize<List<_i2sxqylm.Option>>(
        jsonSerialization['skills'],
      ),
    );
  }

  List<_i2sxqylm.Option> categories;

  List<String> zones;

  List<_i2sxqylm.Option> skills;

  /// Returns a shallow copy of this [WorkspaceMetadata]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceMetadata copyWith({
    List<_i2sxqylm.Option>? categories,
    List<String>? zones,
    List<_i2sxqylm.Option>? skills,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceMetadata',
      'categories': categories.toJson(valueToJson: (v) => v.toJson()),
      'zones': zones.toJson(),
      'skills': skills.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceMetadata',
      'categories': categories.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'zones': zones.toJson(),
      'skills': skills.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _WorkspaceMetadataImpl extends WorkspaceMetadata {
  _WorkspaceMetadataImpl({
    required List<_i2sxqylm.Option> categories,
    required List<String> zones,
    required List<_i2sxqylm.Option> skills,
  }) : super._(
         categories: categories,
         zones: zones,
         skills: skills,
       );

  /// Returns a shallow copy of this [WorkspaceMetadata]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceMetadata copyWith({
    List<_i2sxqylm.Option>? categories,
    List<String>? zones,
    List<_i2sxqylm.Option>? skills,
  }) {
    return WorkspaceMetadata(
      categories:
          categories ?? this.categories.map((e0) => e0.copyWith()).toList(),
      zones: zones ?? this.zones.map((e0) => e0).toList(),
      skills: skills ?? this.skills.map((e0) => e0.copyWith()).toList(),
    );
  }
}
