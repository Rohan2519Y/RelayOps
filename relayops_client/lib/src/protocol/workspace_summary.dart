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
import 'member_role.dart' as _insyygng;

/// A workspace as seen by the signed-in member.
abstract class WorkspaceSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WorkspaceSummary._({
    required this.workspaceId,
    required this.name,
    required this.templateKey,
    required this.memberId,
    required this.role,
    this.inviteCode,
  });

  factory WorkspaceSummary({
    required int workspaceId,
    required String name,
    required String templateKey,
    required int memberId,
    required _insyygng.MemberRole role,
    String? inviteCode,
  }) = _WorkspaceSummaryImpl;

  factory WorkspaceSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceSummary(
      workspaceId: jsonSerialization['workspaceId'] as int,
      name: jsonSerialization['name'] as String,
      templateKey: jsonSerialization['templateKey'] as String,
      memberId: jsonSerialization['memberId'] as int,
      role: _insyygng.MemberRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
      inviteCode: jsonSerialization['inviteCode'] as String?,
    );
  }

  int workspaceId;

  String name;

  String templateKey;

  int memberId;

  _insyygng.MemberRole role;

  /// Set only when the member is an admin.
  String? inviteCode;

  /// Returns a shallow copy of this [WorkspaceSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceSummary copyWith({
    int? workspaceId,
    String? name,
    String? templateKey,
    int? memberId,
    _insyygng.MemberRole? role,
    String? inviteCode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceSummary',
      'workspaceId': workspaceId,
      'name': name,
      'templateKey': templateKey,
      'memberId': memberId,
      'role': role.toJson(),
      if (inviteCode != null) 'inviteCode': inviteCode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceSummary',
      'workspaceId': workspaceId,
      'name': name,
      'templateKey': templateKey,
      'memberId': memberId,
      'role': role.toJson(),
      if (inviteCode != null) 'inviteCode': inviteCode,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WorkspaceSummaryImpl extends WorkspaceSummary {
  _WorkspaceSummaryImpl({
    required int workspaceId,
    required String name,
    required String templateKey,
    required int memberId,
    required _insyygng.MemberRole role,
    String? inviteCode,
  }) : super._(
         workspaceId: workspaceId,
         name: name,
         templateKey: templateKey,
         memberId: memberId,
         role: role,
         inviteCode: inviteCode,
       );

  /// Returns a shallow copy of this [WorkspaceSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceSummary copyWith({
    int? workspaceId,
    String? name,
    String? templateKey,
    int? memberId,
    _insyygng.MemberRole? role,
    Object? inviteCode = _Undefined,
  }) {
    return WorkspaceSummary(
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      templateKey: templateKey ?? this.templateKey,
      memberId: memberId ?? this.memberId,
      role: role ?? this.role,
      inviteCode: inviteCode is String? ? inviteCode : this.inviteCode,
    );
  }
}
