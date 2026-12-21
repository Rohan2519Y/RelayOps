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
import 'incident_status.dart' as _ikduxsi0;

/// A hint that something changed. The database stays the source of truth.
abstract class WorkspaceEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WorkspaceEvent._({
    required this.eventType,
    required this.workspaceId,
    this.incidentId,
    this.taskId,
    this.status,
    this.reporterMemberId,
    this.memberId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory WorkspaceEvent({
    required String eventType,
    required int workspaceId,
    int? incidentId,
    int? taskId,
    _ikduxsi0.IncidentStatus? status,
    int? reporterMemberId,
    int? memberId,
    DateTime? createdAt,
  }) = _WorkspaceEventImpl;

  factory WorkspaceEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceEvent(
      eventType: jsonSerialization['eventType'] as String,
      workspaceId: jsonSerialization['workspaceId'] as int,
      incidentId: jsonSerialization['incidentId'] as int?,
      taskId: jsonSerialization['taskId'] as int?,
      status: jsonSerialization['status'] == null
          ? null
          : _ikduxsi0.IncidentStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      reporterMemberId: jsonSerialization['reporterMemberId'] as int?,
      memberId: jsonSerialization['memberId'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  String eventType;

  int workspaceId;

  int? incidentId;

  int? taskId;

  _ikduxsi0.IncidentStatus? status;

  /// Who reported the incident, and who the event is about.
  int? reporterMemberId;

  int? memberId;

  DateTime createdAt;

  /// Returns a shallow copy of this [WorkspaceEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceEvent copyWith({
    String? eventType,
    int? workspaceId,
    int? incidentId,
    int? taskId,
    _ikduxsi0.IncidentStatus? status,
    int? reporterMemberId,
    int? memberId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceEvent',
      'eventType': eventType,
      'workspaceId': workspaceId,
      if (incidentId != null) 'incidentId': incidentId,
      if (taskId != null) 'taskId': taskId,
      if (status != null) 'status': status?.toJson(),
      if (reporterMemberId != null) 'reporterMemberId': reporterMemberId,
      if (memberId != null) 'memberId': memberId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceEvent',
      'eventType': eventType,
      'workspaceId': workspaceId,
      if (incidentId != null) 'incidentId': incidentId,
      if (taskId != null) 'taskId': taskId,
      if (status != null) 'status': status?.toJson(),
      if (reporterMemberId != null) 'reporterMemberId': reporterMemberId,
      if (memberId != null) 'memberId': memberId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WorkspaceEventImpl extends WorkspaceEvent {
  _WorkspaceEventImpl({
    required String eventType,
    required int workspaceId,
    int? incidentId,
    int? taskId,
    _ikduxsi0.IncidentStatus? status,
    int? reporterMemberId,
    int? memberId,
    DateTime? createdAt,
  }) : super._(
         eventType: eventType,
         workspaceId: workspaceId,
         incidentId: incidentId,
         taskId: taskId,
         status: status,
         reporterMemberId: reporterMemberId,
         memberId: memberId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [WorkspaceEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceEvent copyWith({
    String? eventType,
    int? workspaceId,
    Object? incidentId = _Undefined,
    Object? taskId = _Undefined,
    Object? status = _Undefined,
    Object? reporterMemberId = _Undefined,
    Object? memberId = _Undefined,
    DateTime? createdAt,
  }) {
    return WorkspaceEvent(
      eventType: eventType ?? this.eventType,
      workspaceId: workspaceId ?? this.workspaceId,
      incidentId: incidentId is int? ? incidentId : this.incidentId,
      taskId: taskId is int? ? taskId : this.taskId,
      status: status is _ikduxsi0.IncidentStatus? ? status : this.status,
      reporterMemberId: reporterMemberId is int?
          ? reporterMemberId
          : this.reporterMemberId,
      memberId: memberId is int? ? memberId : this.memberId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
