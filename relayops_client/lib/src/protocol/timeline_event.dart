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
import 'actor_type.dart' as _i2i02hh5;
import 'incident_status.dart' as _ikduxsi0;

/// Append-only. Rows are never updated or deleted.
abstract class TimelineEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  TimelineEvent._({
    this.id,
    required this.workspaceId,
    required this.incidentId,
    this.actorMemberId,
    required this.actorType,
    this.fromStatus,
    this.toStatus,
    required this.eventType,
    required this.message,
    this.metadata,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory TimelineEvent({
    int? id,
    required int workspaceId,
    required int incidentId,
    int? actorMemberId,
    required _i2i02hh5.ActorType actorType,
    _ikduxsi0.IncidentStatus? fromStatus,
    _ikduxsi0.IncidentStatus? toStatus,
    required String eventType,
    required String message,
    String? metadata,
    DateTime? createdAt,
  }) = _TimelineEventImpl;

  factory TimelineEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimelineEvent(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      incidentId: jsonSerialization['incidentId'] as int,
      actorMemberId: jsonSerialization['actorMemberId'] as int?,
      actorType: _i2i02hh5.ActorType.fromJson(
        (jsonSerialization['actorType'] as String),
      ),
      fromStatus: jsonSerialization['fromStatus'] == null
          ? null
          : _ikduxsi0.IncidentStatus.fromJson(
              (jsonSerialization['fromStatus'] as String),
            ),
      toStatus: jsonSerialization['toStatus'] == null
          ? null
          : _ikduxsi0.IncidentStatus.fromJson(
              (jsonSerialization['toStatus'] as String),
            ),
      eventType: jsonSerialization['eventType'] as String,
      message: jsonSerialization['message'] as String,
      metadata: jsonSerialization['metadata'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  int incidentId;

  /// Null means the system.
  int? actorMemberId;

  _i2i02hh5.ActorType actorType;

  _ikduxsi0.IncidentStatus? fromStatus;

  _ikduxsi0.IncidentStatus? toStatus;

  String eventType;

  String message;

  String? metadata;

  DateTime createdAt;

  /// Returns a shallow copy of this [TimelineEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  TimelineEvent copyWith({
    int? id,
    int? workspaceId,
    int? incidentId,
    int? actorMemberId,
    _i2i02hh5.ActorType? actorType,
    _ikduxsi0.IncidentStatus? fromStatus,
    _ikduxsi0.IncidentStatus? toStatus,
    String? eventType,
    String? message,
    String? metadata,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimelineEvent',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      if (actorMemberId != null) 'actorMemberId': actorMemberId,
      'actorType': actorType.toJson(),
      if (fromStatus != null) 'fromStatus': fromStatus?.toJson(),
      if (toStatus != null) 'toStatus': toStatus?.toJson(),
      'eventType': eventType,
      'message': message,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimelineEvent',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      if (actorMemberId != null) 'actorMemberId': actorMemberId,
      'actorType': actorType.toJson(),
      if (fromStatus != null) 'fromStatus': fromStatus?.toJson(),
      if (toStatus != null) 'toStatus': toStatus?.toJson(),
      'eventType': eventType,
      'message': message,
      if (metadata != null) 'metadata': metadata,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TimelineEventImpl extends TimelineEvent {
  _TimelineEventImpl({
    int? id,
    required int workspaceId,
    required int incidentId,
    int? actorMemberId,
    required _i2i02hh5.ActorType actorType,
    _ikduxsi0.IncidentStatus? fromStatus,
    _ikduxsi0.IncidentStatus? toStatus,
    required String eventType,
    required String message,
    String? metadata,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         incidentId: incidentId,
         actorMemberId: actorMemberId,
         actorType: actorType,
         fromStatus: fromStatus,
         toStatus: toStatus,
         eventType: eventType,
         message: message,
         metadata: metadata,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [TimelineEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  TimelineEvent copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? incidentId,
    Object? actorMemberId = _Undefined,
    _i2i02hh5.ActorType? actorType,
    Object? fromStatus = _Undefined,
    Object? toStatus = _Undefined,
    String? eventType,
    String? message,
    Object? metadata = _Undefined,
    DateTime? createdAt,
  }) {
    return TimelineEvent(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      incidentId: incidentId ?? this.incidentId,
      actorMemberId: actorMemberId is int? ? actorMemberId : this.actorMemberId,
      actorType: actorType ?? this.actorType,
      fromStatus: fromStatus is _ikduxsi0.IncidentStatus?
          ? fromStatus
          : this.fromStatus,
      toStatus: toStatus is _ikduxsi0.IncidentStatus?
          ? toStatus
          : this.toStatus,
      eventType: eventType ?? this.eventType,
      message: message ?? this.message,
      metadata: metadata is String? ? metadata : this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
