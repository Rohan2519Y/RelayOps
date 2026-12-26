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
import 'incident_status.dart' as _ikduxsi0;
import 'priority.dart' as _isecxwh3;
import 'triage_source.dart' as _i68t2ij0;

abstract class Incident
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Incident._({
    this.id,
    required this.workspaceId,
    required this.reporterMemberId,
    required this.title,
    required this.description,
    required this.rawText,
    this.categoryKey,
    _isecxwh3.Priority? priority,
    this.summary,
    required this.requiredSkills,
    this.zoneName,
    _ikduxsi0.IncidentStatus? status,
    this.duplicateOfId,
    int? duplicateCount,
    int? supportCount,
    this.rating,
    this.triageSource,
    required this.photoUrls,
    this.assignedMemberId,
    bool? needsManualAssignment,
    int? sweeperRetryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.resolvedAt,
    this.verifiedAt,
    this.dueAt,
    this.overdueAt,
  }) : priority = priority ?? _isecxwh3.Priority.medium,
       status = status ?? _ikduxsi0.IncidentStatus.reported,
       duplicateCount = duplicateCount ?? 0,
       supportCount = supportCount ?? 0,
       needsManualAssignment = needsManualAssignment ?? false,
       sweeperRetryCount = sweeperRetryCount ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Incident({
    int? id,
    required int workspaceId,
    required int reporterMemberId,
    required String title,
    required String description,
    required String rawText,
    String? categoryKey,
    _isecxwh3.Priority? priority,
    String? summary,
    required List<String> requiredSkills,
    String? zoneName,
    _ikduxsi0.IncidentStatus? status,
    int? duplicateOfId,
    int? duplicateCount,
    int? supportCount,
    int? rating,
    _i68t2ij0.TriageSource? triageSource,
    required List<String> photoUrls,
    int? assignedMemberId,
    bool? needsManualAssignment,
    int? sweeperRetryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? verifiedAt,
    DateTime? dueAt,
    DateTime? overdueAt,
  }) = _IncidentImpl;

  factory Incident.fromJson(Map<String, dynamic> jsonSerialization) {
    return Incident(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      reporterMemberId: jsonSerialization['reporterMemberId'] as int,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      rawText: jsonSerialization['rawText'] as String,
      categoryKey: jsonSerialization['categoryKey'] as String?,
      priority: jsonSerialization['priority'] == null
          ? null
          : _isecxwh3.Priority.fromJson(
              (jsonSerialization['priority'] as String),
            ),
      summary: jsonSerialization['summary'] as String?,
      requiredSkills: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['requiredSkills'],
      ),
      zoneName: jsonSerialization['zoneName'] as String?,
      status: jsonSerialization['status'] == null
          ? null
          : _ikduxsi0.IncidentStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      duplicateOfId: jsonSerialization['duplicateOfId'] as int?,
      duplicateCount: jsonSerialization['duplicateCount'] as int?,
      supportCount: jsonSerialization['supportCount'] as int?,
      rating: jsonSerialization['rating'] as int?,
      triageSource: jsonSerialization['triageSource'] == null
          ? null
          : _i68t2ij0.TriageSource.fromJson(
              (jsonSerialization['triageSource'] as String),
            ),
      photoUrls: _ihnpynzg.Protocol().deserialize<List<String>>(
        jsonSerialization['photoUrls'],
      ),
      assignedMemberId: jsonSerialization['assignedMemberId'] as int?,
      needsManualAssignment: jsonSerialization['needsManualAssignment'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['needsManualAssignment'],
            ),
      sweeperRetryCount: jsonSerialization['sweeperRetryCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['resolvedAt'],
            ),
      verifiedAt: jsonSerialization['verifiedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['verifiedAt'],
            ),
      dueAt: jsonSerialization['dueAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueAt']),
      overdueAt: jsonSerialization['overdueAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['overdueAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  int reporterMemberId;

  String title;

  String description;

  String rawText;

  String? categoryKey;

  _isecxwh3.Priority priority;

  String? summary;

  List<String> requiredSkills;

  String? zoneName;

  _ikduxsi0.IncidentStatus status;

  int? duplicateOfId;

  int duplicateCount;

  /// People who tapped "Me too" instead of reporting it again.
  int supportCount;

  /// Stars from 1 to 5, given by the reporter once the work is verified.
  int? rating;

  _i68t2ij0.TriageSource? triageSource;

  List<String> photoUrls;

  int? assignedMemberId;

  /// Set when no responder can be assigned automatically.
  bool needsManualAssignment;

  /// Times the sweeper has retried triage or assignment.
  int sweeperRetryCount;

  DateTime createdAt;

  DateTime updatedAt;

  DateTime? resolvedAt;

  DateTime? verifiedAt;

  /// When it should be resolved, from its priority. Null before triage.
  DateTime? dueAt;

  /// When the server noticed that [dueAt] had passed and told the admins.
  DateTime? overdueAt;

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Incident copyWith({
    int? id,
    int? workspaceId,
    int? reporterMemberId,
    String? title,
    String? description,
    String? rawText,
    String? categoryKey,
    _isecxwh3.Priority? priority,
    String? summary,
    List<String>? requiredSkills,
    String? zoneName,
    _ikduxsi0.IncidentStatus? status,
    int? duplicateOfId,
    int? duplicateCount,
    int? supportCount,
    int? rating,
    _i68t2ij0.TriageSource? triageSource,
    List<String>? photoUrls,
    int? assignedMemberId,
    bool? needsManualAssignment,
    int? sweeperRetryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
    DateTime? verifiedAt = const _isc.$UndefinedDateTime(),
    DateTime? dueAt = const _isc.$UndefinedDateTime(),
    DateTime? overdueAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Incident',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'reporterMemberId': reporterMemberId,
      'title': title,
      'description': description,
      'rawText': rawText,
      if (categoryKey != null) 'categoryKey': categoryKey,
      'priority': priority.toJson(),
      if (summary != null) 'summary': summary,
      'requiredSkills': requiredSkills.toJson(),
      if (zoneName != null) 'zoneName': zoneName,
      'status': status.toJson(),
      if (duplicateOfId != null) 'duplicateOfId': duplicateOfId,
      'duplicateCount': duplicateCount,
      'supportCount': supportCount,
      if (rating != null) 'rating': rating,
      if (triageSource != null) 'triageSource': triageSource?.toJson(),
      'photoUrls': photoUrls.toJson(),
      if (assignedMemberId != null) 'assignedMemberId': assignedMemberId,
      'needsManualAssignment': needsManualAssignment,
      'sweeperRetryCount': sweeperRetryCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      if (verifiedAt != null) 'verifiedAt': verifiedAt?.toJson(),
      if (dueAt != null) 'dueAt': dueAt?.toJson(),
      if (overdueAt != null) 'overdueAt': overdueAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Incident',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'reporterMemberId': reporterMemberId,
      'title': title,
      'description': description,
      'rawText': rawText,
      if (categoryKey != null) 'categoryKey': categoryKey,
      'priority': priority.toJson(),
      if (summary != null) 'summary': summary,
      'requiredSkills': requiredSkills.toJson(),
      if (zoneName != null) 'zoneName': zoneName,
      'status': status.toJson(),
      if (duplicateOfId != null) 'duplicateOfId': duplicateOfId,
      'duplicateCount': duplicateCount,
      'supportCount': supportCount,
      if (rating != null) 'rating': rating,
      if (triageSource != null) 'triageSource': triageSource?.toJson(),
      'photoUrls': photoUrls.toJson(),
      if (assignedMemberId != null) 'assignedMemberId': assignedMemberId,
      'needsManualAssignment': needsManualAssignment,
      'sweeperRetryCount': sweeperRetryCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (resolvedAt != null) 'resolvedAt': resolvedAt?.toJson(),
      if (verifiedAt != null) 'verifiedAt': verifiedAt?.toJson(),
      if (dueAt != null) 'dueAt': dueAt?.toJson(),
      if (overdueAt != null) 'overdueAt': overdueAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IncidentImpl extends Incident {
  _IncidentImpl({
    int? id,
    required int workspaceId,
    required int reporterMemberId,
    required String title,
    required String description,
    required String rawText,
    String? categoryKey,
    _isecxwh3.Priority? priority,
    String? summary,
    required List<String> requiredSkills,
    String? zoneName,
    _ikduxsi0.IncidentStatus? status,
    int? duplicateOfId,
    int? duplicateCount,
    int? supportCount,
    int? rating,
    _i68t2ij0.TriageSource? triageSource,
    required List<String> photoUrls,
    int? assignedMemberId,
    bool? needsManualAssignment,
    int? sweeperRetryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? verifiedAt,
    DateTime? dueAt,
    DateTime? overdueAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         reporterMemberId: reporterMemberId,
         title: title,
         description: description,
         rawText: rawText,
         categoryKey: categoryKey,
         priority: priority,
         summary: summary,
         requiredSkills: requiredSkills,
         zoneName: zoneName,
         status: status,
         duplicateOfId: duplicateOfId,
         duplicateCount: duplicateCount,
         supportCount: supportCount,
         rating: rating,
         triageSource: triageSource,
         photoUrls: photoUrls,
         assignedMemberId: assignedMemberId,
         needsManualAssignment: needsManualAssignment,
         sweeperRetryCount: sweeperRetryCount,
         createdAt: createdAt,
         updatedAt: updatedAt,
         resolvedAt: resolvedAt,
         verifiedAt: verifiedAt,
         dueAt: dueAt,
         overdueAt: overdueAt,
       );

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Incident copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? reporterMemberId,
    String? title,
    String? description,
    String? rawText,
    Object? categoryKey = _Undefined,
    _isecxwh3.Priority? priority,
    Object? summary = _Undefined,
    List<String>? requiredSkills,
    Object? zoneName = _Undefined,
    _ikduxsi0.IncidentStatus? status,
    Object? duplicateOfId = _Undefined,
    int? duplicateCount,
    int? supportCount,
    Object? rating = _Undefined,
    Object? triageSource = _Undefined,
    List<String>? photoUrls,
    Object? assignedMemberId = _Undefined,
    bool? needsManualAssignment,
    int? sweeperRetryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt = const _isc.$UndefinedDateTime(),
    DateTime? verifiedAt = const _isc.$UndefinedDateTime(),
    DateTime? dueAt = const _isc.$UndefinedDateTime(),
    DateTime? overdueAt = const _isc.$UndefinedDateTime(),
  }) {
    return Incident(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      reporterMemberId: reporterMemberId ?? this.reporterMemberId,
      title: title ?? this.title,
      description: description ?? this.description,
      rawText: rawText ?? this.rawText,
      categoryKey: categoryKey is String? ? categoryKey : this.categoryKey,
      priority: priority ?? this.priority,
      summary: summary is String? ? summary : this.summary,
      requiredSkills:
          requiredSkills ?? this.requiredSkills.map((e0) => e0).toList(),
      zoneName: zoneName is String? ? zoneName : this.zoneName,
      status: status ?? this.status,
      duplicateOfId: duplicateOfId is int? ? duplicateOfId : this.duplicateOfId,
      duplicateCount: duplicateCount ?? this.duplicateCount,
      supportCount: supportCount ?? this.supportCount,
      rating: rating is int? ? rating : this.rating,
      triageSource: triageSource is _i68t2ij0.TriageSource?
          ? triageSource
          : this.triageSource,
      photoUrls: photoUrls ?? this.photoUrls.map((e0) => e0).toList(),
      assignedMemberId: assignedMemberId is int?
          ? assignedMemberId
          : this.assignedMemberId,
      needsManualAssignment:
          needsManualAssignment ?? this.needsManualAssignment,
      sweeperRetryCount: sweeperRetryCount ?? this.sweeperRetryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt is _isc.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
      verifiedAt: verifiedAt is _isc.UndefinedSentinel
          ? this.verifiedAt
          : verifiedAt,
      dueAt: dueAt is _isc.UndefinedSentinel ? this.dueAt : dueAt,
      overdueAt: overdueAt is _isc.UndefinedSentinel
          ? this.overdueAt
          : overdueAt,
    );
  }
}
