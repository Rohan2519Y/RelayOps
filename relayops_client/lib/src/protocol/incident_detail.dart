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
import 'incident.dart' as _iy4wsyyx;
import 'incident_status.dart' as _ikduxsi0;
import 'task.dart' as _iwn6t6fs;
import 'timeline_entry.dart' as _ix34kgp9;

/// One incident with its history, and what the caller may do with it.
abstract class IncidentDetail
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  IncidentDetail._({
    required this.incident,
    required this.reporterName,
    this.assigneeName,
    required this.timeline,
    this.task,
    required this.isAssignee,
    this.originalStatus,
    required this.proofCount,
    this.resolutionNote,
    required this.canCancel,
    required this.canAddPhoto,
    required this.canAssign,
    required this.canReview,
    required this.canEditTriage,
    required this.canUnmerge,
    required this.canReopen,
    required this.canRate,
    required this.canComment,
  });

  factory IncidentDetail({
    required _iy4wsyyx.Incident incident,
    required String reporterName,
    String? assigneeName,
    required List<_ix34kgp9.TimelineEntry> timeline,
    _iwn6t6fs.Task? task,
    required bool isAssignee,
    _ikduxsi0.IncidentStatus? originalStatus,
    required int proofCount,
    String? resolutionNote,
    required bool canCancel,
    required bool canAddPhoto,
    required bool canAssign,
    required bool canReview,
    required bool canEditTriage,
    required bool canUnmerge,
    required bool canReopen,
    required bool canRate,
    required bool canComment,
  }) = _IncidentDetailImpl;

  factory IncidentDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return IncidentDetail(
      incident: _ihnpynzg.Protocol().deserialize<_iy4wsyyx.Incident>(
        jsonSerialization['incident'],
      ),
      reporterName: jsonSerialization['reporterName'] as String,
      assigneeName: jsonSerialization['assigneeName'] as String?,
      timeline: _ihnpynzg.Protocol().deserialize<List<_ix34kgp9.TimelineEntry>>(
        jsonSerialization['timeline'],
      ),
      task: jsonSerialization['task'] == null
          ? null
          : _ihnpynzg.Protocol().deserialize<_iwn6t6fs.Task>(
              jsonSerialization['task'],
            ),
      isAssignee: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isAssignee'],
      ),
      originalStatus: jsonSerialization['originalStatus'] == null
          ? null
          : _ikduxsi0.IncidentStatus.fromJson(
              (jsonSerialization['originalStatus'] as String),
            ),
      proofCount: jsonSerialization['proofCount'] as int,
      resolutionNote: jsonSerialization['resolutionNote'] as String?,
      canCancel: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canCancel'],
      ),
      canAddPhoto: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canAddPhoto'],
      ),
      canAssign: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canAssign'],
      ),
      canReview: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canReview'],
      ),
      canEditTriage: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canEditTriage'],
      ),
      canUnmerge: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canUnmerge'],
      ),
      canReopen: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canReopen'],
      ),
      canRate: _isc.BoolJsonExtension.fromJson(jsonSerialization['canRate']),
      canComment: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['canComment'],
      ),
    );
  }

  _iy4wsyyx.Incident incident;

  String reporterName;

  String? assigneeName;

  List<_ix34kgp9.TimelineEntry> timeline;

  /// The current or latest task. Set only for admins and its assignee.
  _iwn6t6fs.Task? task;

  /// The caller is the assignee of [task].
  bool isAssignee;

  /// Status of the report this one was merged into.
  _ikduxsi0.IncidentStatus? originalStatus;

  /// Proof photos attached to the latest task that has any.
  int proofCount;

  String? resolutionNote;

  bool canCancel;

  bool canAddPhoto;

  /// Admin actions.
  bool canAssign;

  bool canReview;

  bool canEditTriage;

  bool canUnmerge;

  bool canReopen;

  /// The reporter may say how well it was fixed, once it is verified.
  bool canRate;

  /// Anyone who can see the incident may comment.
  bool canComment;

  /// Returns a shallow copy of this [IncidentDetail]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  IncidentDetail copyWith({
    _iy4wsyyx.Incident? incident,
    String? reporterName,
    String? assigneeName,
    List<_ix34kgp9.TimelineEntry>? timeline,
    _iwn6t6fs.Task? task = const _UndefinedIncidentDetail$task(),
    bool? isAssignee,
    _ikduxsi0.IncidentStatus? originalStatus,
    int? proofCount,
    String? resolutionNote,
    bool? canCancel,
    bool? canAddPhoto,
    bool? canAssign,
    bool? canReview,
    bool? canEditTriage,
    bool? canUnmerge,
    bool? canReopen,
    bool? canRate,
    bool? canComment,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IncidentDetail',
      'incident': incident.toJson(),
      'reporterName': reporterName,
      if (assigneeName != null) 'assigneeName': assigneeName,
      'timeline': timeline.toJson(valueToJson: (v) => v.toJson()),
      if (task != null) 'task': task?.toJson(),
      'isAssignee': isAssignee,
      if (originalStatus != null) 'originalStatus': originalStatus?.toJson(),
      'proofCount': proofCount,
      if (resolutionNote != null) 'resolutionNote': resolutionNote,
      'canCancel': canCancel,
      'canAddPhoto': canAddPhoto,
      'canAssign': canAssign,
      'canReview': canReview,
      'canEditTriage': canEditTriage,
      'canUnmerge': canUnmerge,
      'canReopen': canReopen,
      'canRate': canRate,
      'canComment': canComment,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IncidentDetail',
      'incident': incident.toJsonForProtocol(),
      'reporterName': reporterName,
      if (assigneeName != null) 'assigneeName': assigneeName,
      'timeline': timeline.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (task != null) 'task': task?.toJsonForProtocol(),
      'isAssignee': isAssignee,
      if (originalStatus != null) 'originalStatus': originalStatus?.toJson(),
      'proofCount': proofCount,
      if (resolutionNote != null) 'resolutionNote': resolutionNote,
      'canCancel': canCancel,
      'canAddPhoto': canAddPhoto,
      'canAssign': canAssign,
      'canReview': canReview,
      'canEditTriage': canEditTriage,
      'canUnmerge': canUnmerge,
      'canReopen': canReopen,
      'canRate': canRate,
      'canComment': canComment,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedIncidentDetail$task extends _isc.UndefinedSentinel
    implements _iwn6t6fs.Task {
  const _UndefinedIncidentDetail$task();
}

class _IncidentDetailImpl extends IncidentDetail {
  _IncidentDetailImpl({
    required _iy4wsyyx.Incident incident,
    required String reporterName,
    String? assigneeName,
    required List<_ix34kgp9.TimelineEntry> timeline,
    _iwn6t6fs.Task? task,
    required bool isAssignee,
    _ikduxsi0.IncidentStatus? originalStatus,
    required int proofCount,
    String? resolutionNote,
    required bool canCancel,
    required bool canAddPhoto,
    required bool canAssign,
    required bool canReview,
    required bool canEditTriage,
    required bool canUnmerge,
    required bool canReopen,
    required bool canRate,
    required bool canComment,
  }) : super._(
         incident: incident,
         reporterName: reporterName,
         assigneeName: assigneeName,
         timeline: timeline,
         task: task,
         isAssignee: isAssignee,
         originalStatus: originalStatus,
         proofCount: proofCount,
         resolutionNote: resolutionNote,
         canCancel: canCancel,
         canAddPhoto: canAddPhoto,
         canAssign: canAssign,
         canReview: canReview,
         canEditTriage: canEditTriage,
         canUnmerge: canUnmerge,
         canReopen: canReopen,
         canRate: canRate,
         canComment: canComment,
       );

  /// Returns a shallow copy of this [IncidentDetail]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  IncidentDetail copyWith({
    _iy4wsyyx.Incident? incident,
    String? reporterName,
    Object? assigneeName = _Undefined,
    List<_ix34kgp9.TimelineEntry>? timeline,
    _iwn6t6fs.Task? task = const _UndefinedIncidentDetail$task(),
    bool? isAssignee,
    Object? originalStatus = _Undefined,
    int? proofCount,
    Object? resolutionNote = _Undefined,
    bool? canCancel,
    bool? canAddPhoto,
    bool? canAssign,
    bool? canReview,
    bool? canEditTriage,
    bool? canUnmerge,
    bool? canReopen,
    bool? canRate,
    bool? canComment,
  }) {
    return IncidentDetail(
      incident: incident ?? this.incident.copyWith(),
      reporterName: reporterName ?? this.reporterName,
      assigneeName: assigneeName is String? ? assigneeName : this.assigneeName,
      timeline: timeline ?? this.timeline.map((e0) => e0.copyWith()).toList(),
      task: task is _isc.UndefinedSentinel ? this.task?.copyWith() : task,
      isAssignee: isAssignee ?? this.isAssignee,
      originalStatus: originalStatus is _ikduxsi0.IncidentStatus?
          ? originalStatus
          : this.originalStatus,
      proofCount: proofCount ?? this.proofCount,
      resolutionNote: resolutionNote is String?
          ? resolutionNote
          : this.resolutionNote,
      canCancel: canCancel ?? this.canCancel,
      canAddPhoto: canAddPhoto ?? this.canAddPhoto,
      canAssign: canAssign ?? this.canAssign,
      canReview: canReview ?? this.canReview,
      canEditTriage: canEditTriage ?? this.canEditTriage,
      canUnmerge: canUnmerge ?? this.canUnmerge,
      canReopen: canReopen ?? this.canReopen,
      canRate: canRate ?? this.canRate,
      canComment: canComment ?? this.canComment,
    );
  }
}
