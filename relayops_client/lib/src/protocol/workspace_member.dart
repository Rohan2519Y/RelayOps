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

abstract class WorkspaceMember
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WorkspaceMember._({
    this.id,
    required this.workspaceId,
    required this.authUserId,
    required this.displayName,
    required this.role,
    _iuvxt8cg.Availability? availability,
    required this.skills,
    this.zone,
    int? activeTaskCount,
    DateTime? joinedAt,
  }) : availability = availability ?? _iuvxt8cg.Availability.offline,
       activeTaskCount = activeTaskCount ?? 0,
       joinedAt = joinedAt ?? DateTime.now();

  factory WorkspaceMember({
    int? id,
    required int workspaceId,
    required _isc.UuidValue authUserId,
    required String displayName,
    required _insyygng.MemberRole role,
    _iuvxt8cg.Availability? availability,
    required List<String> skills,
    String? zone,
    int? activeTaskCount,
    DateTime? joinedAt,
  }) = _WorkspaceMemberImpl;

  factory WorkspaceMember.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceMember(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      displayName: jsonSerialization['displayName'] as String,
      role: _insyygng.MemberRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
      availability: jsonSerialization['availability'] == null
          ? null
          : _iuvxt8cg.Availability.fromJson(
              (jsonSerialization['availability'] as String),
            ),
      skills: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['skills'],
      ),
      zone: jsonSerialization['zone'] as String?,
      activeTaskCount: jsonSerialization['activeTaskCount'] as int?,
      joinedAt: jsonSerialization['joinedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['joinedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  _isc.UuidValue authUserId;

  String displayName;

  _insyygng.MemberRole role;

  _iuvxt8cg.Availability availability;

  List<String> skills;

  String? zone;

  int activeTaskCount;

  DateTime joinedAt;

  /// Returns a shallow copy of this [WorkspaceMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceMember copyWith({
    int? id,
    int? workspaceId,
    _isc.UuidValue? authUserId,
    String? displayName,
    _insyygng.MemberRole? role,
    _iuvxt8cg.Availability? availability,
    List<String>? skills,
    String? zone,
    int? activeTaskCount,
    DateTime? joinedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceMember',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'authUserId': authUserId.toJson(),
      'displayName': displayName,
      'role': role.toJson(),
      'availability': availability.toJson(),
      'skills': skills.toJson(),
      if (zone != null) 'zone': zone,
      'activeTaskCount': activeTaskCount,
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceMember',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'authUserId': authUserId.toJson(),
      'displayName': displayName,
      'role': role.toJson(),
      'availability': availability.toJson(),
      'skills': skills.toJson(),
      if (zone != null) 'zone': zone,
      'activeTaskCount': activeTaskCount,
      'joinedAt': joinedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WorkspaceMemberImpl extends WorkspaceMember {
  _WorkspaceMemberImpl({
    int? id,
    required int workspaceId,
    required _isc.UuidValue authUserId,
    required String displayName,
    required _insyygng.MemberRole role,
    _iuvxt8cg.Availability? availability,
    required List<String> skills,
    String? zone,
    int? activeTaskCount,
    DateTime? joinedAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         authUserId: authUserId,
         displayName: displayName,
         role: role,
         availability: availability,
         skills: skills,
         zone: zone,
         activeTaskCount: activeTaskCount,
         joinedAt: joinedAt,
       );

  /// Returns a shallow copy of this [WorkspaceMember]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceMember copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    _isc.UuidValue? authUserId,
    String? displayName,
    _insyygng.MemberRole? role,
    _iuvxt8cg.Availability? availability,
    List<String>? skills,
    Object? zone = _Undefined,
    int? activeTaskCount,
    DateTime? joinedAt,
  }) {
    return WorkspaceMember(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      authUserId: authUserId ?? this.authUserId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      availability: availability ?? this.availability,
      skills: skills ?? this.skills.map((e0) => e0).toList(),
      zone: zone is String? ? zone : this.zone,
      activeTaskCount: activeTaskCount ?? this.activeTaskCount,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}
