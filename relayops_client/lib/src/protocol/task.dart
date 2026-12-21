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
import 'task_status.dart' as _ic097rko;

abstract class Task
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Task._({
    this.id,
    required this.workspaceId,
    required this.incidentId,
    required this.assigneeMemberId,
    this.assignedByMemberId,
    required this.assignmentScore,
    _ic097rko.TaskStatus? status,
    DateTime? assignedAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    required this.acceptDeadline,
    required this.proofPhotoUrls,
    this.resolutionNote,
    int? attempt,
  }) : status = status ?? _ic097rko.TaskStatus.pending,
       assignedAt = assignedAt ?? DateTime.now(),
       attempt = attempt ?? 1;

  factory Task({
    int? id,
    required int workspaceId,
    required int incidentId,
    required int assigneeMemberId,
    int? assignedByMemberId,
    required double assignmentScore,
    _ic097rko.TaskStatus? status,
    DateTime? assignedAt,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    required DateTime acceptDeadline,
    required List<String> proofPhotoUrls,
    String? resolutionNote,
    int? attempt,
  }) = _TaskImpl;

  factory Task.fromJson(Map<String, dynamic> jsonSerialization) {
    return Task(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      incidentId: jsonSerialization['incidentId'] as int,
      assigneeMemberId: jsonSerialization['assigneeMemberId'] as int,
      assignedByMemberId: jsonSerialization['assignedByMemberId'] as int?,
      assignmentScore: (jsonSerialization['assignmentScore'] as num).toDouble(),
      status: jsonSerialization['status'] == null
          ? null
          : _ic097rko.TaskStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      assignedAt: jsonSerialization['assignedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['assignedAt'],
            ),
      acceptedAt: jsonSerialization['acceptedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['acceptedAt'],
            ),
      startedAt: jsonSerialization['startedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['startedAt']),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
      acceptDeadline: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['acceptDeadline'],
      ),
      proofPhotoUrls: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['proofPhotoUrls'],
      ),
      resolutionNote: jsonSerialization['resolutionNote'] as String?,
      attempt: jsonSerialization['attempt'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  int incidentId;

  int assigneeMemberId;

  /// Null means the task was assigned automatically.
  int? assignedByMemberId;

  double assignmentScore;

  _ic097rko.TaskStatus status;

  DateTime assignedAt;

  DateTime? acceptedAt;

  DateTime? startedAt;

  DateTime? completedAt;

  DateTime acceptDeadline;

  List<String> proofPhotoUrls;

  String? resolutionNote;

  int attempt;

  /// Returns a shallow copy of this [Task]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Task copyWith({
    int? id,
    int? workspaceId,
    int? incidentId,
    int? assigneeMemberId,
    int? assignedByMemberId,
    double? assignmentScore,
    _ic097rko.TaskStatus? status,
    DateTime? assignedAt,
    DateTime? acceptedAt = const _isc.$UndefinedDateTime(),
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
    DateTime? acceptDeadline,
    List<String>? proofPhotoUrls,
    String? resolutionNote,
    int? attempt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Task',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'assigneeMemberId': assigneeMemberId,
      if (assignedByMemberId != null) 'assignedByMemberId': assignedByMemberId,
      'assignmentScore': assignmentScore,
      'status': status.toJson(),
      'assignedAt': assignedAt.toJson(),
      if (acceptedAt != null) 'acceptedAt': acceptedAt?.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      'acceptDeadline': acceptDeadline.toJson(),
      'proofPhotoUrls': proofPhotoUrls.toJson(),
      if (resolutionNote != null) 'resolutionNote': resolutionNote,
      'attempt': attempt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Task',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'assigneeMemberId': assigneeMemberId,
      if (assignedByMemberId != null) 'assignedByMemberId': assignedByMemberId,
      'assignmentScore': assignmentScore,
      'status': status.toJson(),
      'assignedAt': assignedAt.toJson(),
      if (acceptedAt != null) 'acceptedAt': acceptedAt?.toJson(),
      if (startedAt != null) 'startedAt': startedAt?.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      'acceptDeadline': acceptDeadline.toJson(),
      'proofPhotoUrls': proofPhotoUrls.toJson(),
      if (resolutionNote != null) 'resolutionNote': resolutionNote,
      'attempt': attempt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TaskImpl extends Task {
  _TaskImpl({
    int? id,
    required int workspaceId,
    required int incidentId,
    required int assigneeMemberId,
    int? assignedByMemberId,
    required double assignmentScore,
    _ic097rko.TaskStatus? status,
    DateTime? assignedAt,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    required DateTime acceptDeadline,
    required List<String> proofPhotoUrls,
    String? resolutionNote,
    int? attempt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         incidentId: incidentId,
         assigneeMemberId: assigneeMemberId,
         assignedByMemberId: assignedByMemberId,
         assignmentScore: assignmentScore,
         status: status,
         assignedAt: assignedAt,
         acceptedAt: acceptedAt,
         startedAt: startedAt,
         completedAt: completedAt,
         acceptDeadline: acceptDeadline,
         proofPhotoUrls: proofPhotoUrls,
         resolutionNote: resolutionNote,
         attempt: attempt,
       );

  /// Returns a shallow copy of this [Task]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Task copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? incidentId,
    int? assigneeMemberId,
    Object? assignedByMemberId = _Undefined,
    double? assignmentScore,
    _ic097rko.TaskStatus? status,
    DateTime? assignedAt,
    DateTime? acceptedAt = const _isc.$UndefinedDateTime(),
    DateTime? startedAt = const _isc.$UndefinedDateTime(),
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
    DateTime? acceptDeadline,
    List<String>? proofPhotoUrls,
    Object? resolutionNote = _Undefined,
    int? attempt,
  }) {
    return Task(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      incidentId: incidentId ?? this.incidentId,
      assigneeMemberId: assigneeMemberId ?? this.assigneeMemberId,
      assignedByMemberId: assignedByMemberId is int?
          ? assignedByMemberId
          : this.assignedByMemberId,
      assignmentScore: assignmentScore ?? this.assignmentScore,
      status: status ?? this.status,
      assignedAt: assignedAt ?? this.assignedAt,
      acceptedAt: acceptedAt is _isc.UndefinedSentinel
          ? this.acceptedAt
          : acceptedAt,
      startedAt: startedAt is _isc.UndefinedSentinel
          ? this.startedAt
          : startedAt,
      completedAt: completedAt is _isc.UndefinedSentinel
          ? this.completedAt
          : completedAt,
      acceptDeadline: acceptDeadline ?? this.acceptDeadline,
      proofPhotoUrls:
          proofPhotoUrls ?? this.proofPhotoUrls.map((e0) => e0).toList(),
      resolutionNote: resolutionNote is String?
          ? resolutionNote
          : this.resolutionNote,
      attempt: attempt ?? this.attempt,
    );
  }
}
