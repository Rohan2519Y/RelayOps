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
import 'availability.dart' as _iuvxt8cg;
import 'member_role.dart' as _insyygng;

/// A member as other people may see them.
abstract class MemberInfo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MemberInfo._({
    required this.memberId,
    required this.displayName,
    required this.role,
    required this.availability,
    required this.skills,
    this.zone,
    required this.activeTaskCount,
  });

  factory MemberInfo({
    required int memberId,
    required String displayName,
    required _insyygng.MemberRole role,
    required _iuvxt8cg.Availability availability,
    required List<String> skills,
    String? zone,
    required int activeTaskCount,
  }) = _MemberInfoImpl;

  factory MemberInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return MemberInfo(
      memberId: jsonSerialization['memberId'] as int,
      displayName: jsonSerialization['displayName'] as String,
      role: _insyygng.MemberRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
      availability: _iuvxt8cg.Availability.fromJson(
        (jsonSerialization['availability'] as String),
      ),
      skills: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['skills'],
      ),
      zone: jsonSerialization['zone'] as String?,
      activeTaskCount: jsonSerialization['activeTaskCount'] as int,
    );
  }

  int memberId;

  String displayName;

  _insyygng.MemberRole role;

  _iuvxt8cg.Availability availability;

  List<String> skills;

  String? zone;

  int activeTaskCount;

  /// Returns a shallow copy of this [MemberInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MemberInfo copyWith({
    int? memberId,
    String? displayName,
    _insyygng.MemberRole? role,
    _iuvxt8cg.Availability? availability,
    List<String>? skills,
    String? zone,
    int? activeTaskCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MemberInfo',
      'memberId': memberId,
      'displayName': displayName,
      'role': role.toJson(),
      'availability': availability.toJson(),
      'skills': skills.toJson(),
      if (zone != null) 'zone': zone,
      'activeTaskCount': activeTaskCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MemberInfo',
      'memberId': memberId,
      'displayName': displayName,
      'role': role.toJson(),
      'availability': availability.toJson(),
      'skills': skills.toJson(),
      if (zone != null) 'zone': zone,
      'activeTaskCount': activeTaskCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MemberInfoImpl extends MemberInfo {
  _MemberInfoImpl({
    required int memberId,
    required String displayName,
    required _insyygng.MemberRole role,
    required _iuvxt8cg.Availability availability,
    required List<String> skills,
    String? zone,
    required int activeTaskCount,
  }) : super._(
         memberId: memberId,
         displayName: displayName,
         role: role,
         availability: availability,
         skills: skills,
         zone: zone,
         activeTaskCount: activeTaskCount,
       );

  /// Returns a shallow copy of this [MemberInfo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MemberInfo copyWith({
    int? memberId,
    String? displayName,
    _insyygng.MemberRole? role,
    _iuvxt8cg.Availability? availability,
    List<String>? skills,
    Object? zone = _Undefined,
    int? activeTaskCount,
  }) {
    return MemberInfo(
      memberId: memberId ?? this.memberId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      availability: availability ?? this.availability,
      skills: skills ?? this.skills.map((e0) => e0).toList(),
      zone: zone is String? ? zone : this.zone,
      activeTaskCount: activeTaskCount ?? this.activeTaskCount,
    );
  }
}
