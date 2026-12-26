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
import 'dart:async' as _ida;
import 'package:relayops_server/src/generated/protocol.dart' as _iw1xzc72;
import 'package:serverpod/serverpod.dart' as _is;
import 'incident_status.dart' as _ikduxsi0;
import 'priority.dart' as _isecxwh3;
import 'triage_source.dart' as _i68t2ij0;

abstract class Incident
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      requiredSkills: _iw1xzc72.Protocol().deserialize<List<String>>(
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
      photoUrls: _iw1xzc72.Protocol().deserialize<List<String>>(
        jsonSerialization['photoUrls'],
      ),
      assignedMemberId: jsonSerialization['assignedMemberId'] as int?,
      needsManualAssignment: jsonSerialization['needsManualAssignment'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(
              jsonSerialization['needsManualAssignment'],
            ),
      sweeperRetryCount: jsonSerialization['sweeperRetryCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      resolvedAt: jsonSerialization['resolvedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['resolvedAt']),
      verifiedAt: jsonSerialization['verifiedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['verifiedAt']),
      dueAt: jsonSerialization['dueAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['dueAt']),
      overdueAt: jsonSerialization['overdueAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['overdueAt']),
    );
  }

  static final t = IncidentTable();

  static const db = IncidentRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
    DateTime? verifiedAt = const _is.$UndefinedDateTime(),
    DateTime? dueAt = const _is.$UndefinedDateTime(),
    DateTime? overdueAt = const _is.$UndefinedDateTime(),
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

  static IncidentInclude include() {
    return IncidentInclude._();
  }

  static IncidentIncludeList includeList({
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    IncidentInclude? include,
  }) {
    return IncidentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
    DateTime? resolvedAt = const _is.$UndefinedDateTime(),
    DateTime? verifiedAt = const _is.$UndefinedDateTime(),
    DateTime? dueAt = const _is.$UndefinedDateTime(),
    DateTime? overdueAt = const _is.$UndefinedDateTime(),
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
      resolvedAt: resolvedAt is _is.UndefinedSentinel
          ? this.resolvedAt
          : resolvedAt,
      verifiedAt: verifiedAt is _is.UndefinedSentinel
          ? this.verifiedAt
          : verifiedAt,
      dueAt: dueAt is _is.UndefinedSentinel ? this.dueAt : dueAt,
      overdueAt: overdueAt is _is.UndefinedSentinel
          ? this.overdueAt
          : overdueAt,
    );
  }
}

class IncidentUpdateTable extends _is.UpdateTable<IncidentTable> {
  IncidentUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> reporterMemberId(int value) => _is.ColumnValue(
    table.reporterMemberId,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<String, String> description(String value) => _is.ColumnValue(
    table.description,
    value,
  );

  _is.ColumnValue<String, String> rawText(String value) => _is.ColumnValue(
    table.rawText,
    value,
  );

  _is.ColumnValue<String, String> categoryKey(String? value) => _is.ColumnValue(
    table.categoryKey,
    value,
  );

  _is.ColumnValue<_isecxwh3.Priority, _isecxwh3.Priority> priority(
    _isecxwh3.Priority value,
  ) => _is.ColumnValue(
    table.priority,
    value,
  );

  _is.ColumnValue<String, String> summary(String? value) => _is.ColumnValue(
    table.summary,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> requiredSkills(
    List<String> value,
  ) => _is.ColumnValue(
    table.requiredSkills,
    value,
  );

  _is.ColumnValue<String, String> zoneName(String? value) => _is.ColumnValue(
    table.zoneName,
    value,
  );

  _is.ColumnValue<_ikduxsi0.IncidentStatus, _ikduxsi0.IncidentStatus> status(
    _ikduxsi0.IncidentStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<int, int> duplicateOfId(int? value) => _is.ColumnValue(
    table.duplicateOfId,
    value,
  );

  _is.ColumnValue<int, int> duplicateCount(int value) => _is.ColumnValue(
    table.duplicateCount,
    value,
  );

  _is.ColumnValue<int, int> supportCount(int value) => _is.ColumnValue(
    table.supportCount,
    value,
  );

  _is.ColumnValue<int, int> rating(int? value) => _is.ColumnValue(
    table.rating,
    value,
  );

  _is.ColumnValue<_i68t2ij0.TriageSource, _i68t2ij0.TriageSource> triageSource(
    _i68t2ij0.TriageSource? value,
  ) => _is.ColumnValue(
    table.triageSource,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> photoUrls(List<String> value) =>
      _is.ColumnValue(
        table.photoUrls,
        value,
      );

  _is.ColumnValue<int, int> assignedMemberId(int? value) => _is.ColumnValue(
    table.assignedMemberId,
    value,
  );

  _is.ColumnValue<bool, bool> needsManualAssignment(bool value) =>
      _is.ColumnValue(
        table.needsManualAssignment,
        value,
      );

  _is.ColumnValue<int, int> sweeperRetryCount(int value) => _is.ColumnValue(
    table.sweeperRetryCount,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> resolvedAt(DateTime? value) =>
      _is.ColumnValue(
        table.resolvedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> verifiedAt(DateTime? value) =>
      _is.ColumnValue(
        table.verifiedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> dueAt(DateTime? value) => _is.ColumnValue(
    table.dueAt,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> overdueAt(DateTime? value) =>
      _is.ColumnValue(
        table.overdueAt,
        value,
      );
}

class IncidentTable extends _is.Table<int?> {
  IncidentTable({super.tableRelation}) : super(tableName: 'incident') {
    updateTable = IncidentUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    reporterMemberId = _is.ColumnInt(
      'reporterMemberId',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    description = _is.ColumnString(
      'description',
      this,
    );
    rawText = _is.ColumnString(
      'rawText',
      this,
    );
    categoryKey = _is.ColumnString(
      'categoryKey',
      this,
    );
    priority = _is.ColumnEnum(
      'priority',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    summary = _is.ColumnString(
      'summary',
      this,
    );
    requiredSkills = _is.ColumnSerializable<List<String>>(
      'requiredSkills',
      this,
    );
    zoneName = _is.ColumnString(
      'zoneName',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    duplicateOfId = _is.ColumnInt(
      'duplicateOfId',
      this,
    );
    duplicateCount = _is.ColumnInt(
      'duplicateCount',
      this,
      hasDefault: true,
    );
    supportCount = _is.ColumnInt(
      'supportCount',
      this,
      hasDefault: true,
    );
    rating = _is.ColumnInt(
      'rating',
      this,
    );
    triageSource = _is.ColumnEnum(
      'triageSource',
      this,
      _is.EnumSerialization.byName,
    );
    photoUrls = _is.ColumnSerializable<List<String>>(
      'photoUrls',
      this,
    );
    assignedMemberId = _is.ColumnInt(
      'assignedMemberId',
      this,
    );
    needsManualAssignment = _is.ColumnBool(
      'needsManualAssignment',
      this,
      hasDefault: true,
    );
    sweeperRetryCount = _is.ColumnInt(
      'sweeperRetryCount',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
    resolvedAt = _is.ColumnDateTime(
      'resolvedAt',
      this,
    );
    verifiedAt = _is.ColumnDateTime(
      'verifiedAt',
      this,
    );
    dueAt = _is.ColumnDateTime(
      'dueAt',
      this,
    );
    overdueAt = _is.ColumnDateTime(
      'overdueAt',
      this,
    );
  }

  late final IncidentUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt reporterMemberId;

  late final _is.ColumnString title;

  late final _is.ColumnString description;

  late final _is.ColumnString rawText;

  late final _is.ColumnString categoryKey;

  late final _is.ColumnEnum<_isecxwh3.Priority> priority;

  late final _is.ColumnString summary;

  late final _is.ColumnSerializable<List<String>> requiredSkills;

  late final _is.ColumnString zoneName;

  late final _is.ColumnEnum<_ikduxsi0.IncidentStatus> status;

  late final _is.ColumnInt duplicateOfId;

  late final _is.ColumnInt duplicateCount;

  /// People who tapped "Me too" instead of reporting it again.
  late final _is.ColumnInt supportCount;

  /// Stars from 1 to 5, given by the reporter once the work is verified.
  late final _is.ColumnInt rating;

  late final _is.ColumnEnum<_i68t2ij0.TriageSource> triageSource;

  late final _is.ColumnSerializable<List<String>> photoUrls;

  late final _is.ColumnInt assignedMemberId;

  /// Set when no responder can be assigned automatically.
  late final _is.ColumnBool needsManualAssignment;

  /// Times the sweeper has retried triage or assignment.
  late final _is.ColumnInt sweeperRetryCount;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnDateTime resolvedAt;

  late final _is.ColumnDateTime verifiedAt;

  /// When it should be resolved, from its priority. Null before triage.
  late final _is.ColumnDateTime dueAt;

  /// When the server noticed that [dueAt] had passed and told the admins.
  late final _is.ColumnDateTime overdueAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    reporterMemberId,
    title,
    description,
    rawText,
    categoryKey,
    priority,
    summary,
    requiredSkills,
    zoneName,
    status,
    duplicateOfId,
    duplicateCount,
    supportCount,
    rating,
    triageSource,
    photoUrls,
    assignedMemberId,
    needsManualAssignment,
    sweeperRetryCount,
    createdAt,
    updatedAt,
    resolvedAt,
    verifiedAt,
    dueAt,
    overdueAt,
  ];
}

class IncidentInclude extends _is.IncludeObject {
  IncidentInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Incident.t;
}

class IncidentIncludeList extends _is.IncludeList {
  IncidentIncludeList._({
    _is.WhereExpressionBuilder<IncidentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Incident.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Incident.t;
}

class IncidentRepository {
  const IncidentRepository._();

  /// Returns a list of [Incident]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Incident>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Incident>(
      where: where?.call(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Incident]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Incident.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Incident>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Incident>(
      where: where?.call(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Incident] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Incident?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Incident>(
      where: where?.call(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Incident] by its [id] or null if no such row exists.
  Future<Incident?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Incident>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Incident]s in the list and returns the inserted rows.
  ///
  /// The returned [Incident]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> insert(
    _is.DatabaseSession session,
    List<Incident> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Incident>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Incident] and returns the inserted row.
  ///
  /// The returned [Incident] will have its `id` field set.
  Future<Incident> insertRow(
    _is.DatabaseSession session,
    Incident row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Incident>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Incident]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Incident]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> upsert(
    _is.DatabaseSession session,
    List<Incident> rows, {
    required _is.ColumnSelections<IncidentTable> conflictColumns,
    _is.ColumnSelections<IncidentTable>? updateColumns,
    _is.WhereExpressionBuilder<IncidentTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Incident>(
      rows,
      conflictColumns: conflictColumns(Incident.t),
      updateColumns: updateColumns?.call(Incident.t),
      updateWhere: updateWhere?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Incident] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Incident] will have its `id` field set.
  Future<Incident?> upsertRow(
    _is.DatabaseSession session,
    Incident row, {
    required _is.ColumnSelections<IncidentTable> conflictColumns,
    _is.ColumnSelections<IncidentTable>? updateColumns,
    _is.WhereExpressionBuilder<IncidentTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Incident>(
      row,
      conflictColumns: conflictColumns(Incident.t),
      updateColumns: updateColumns?.call(Incident.t),
      updateWhere: updateWhere?.call(Incident.t),
      transaction: transaction,
    );
  }

  /// Updates all [Incident]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> update(
    _is.DatabaseSession session,
    List<Incident> rows, {
    _is.ColumnSelections<IncidentTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Incident>(
      rows,
      columns: columns?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Incident]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Incident> updateRow(
    _is.DatabaseSession session,
    Incident row, {
    _is.ColumnSelections<IncidentTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Incident>(
      row,
      columns: columns?.call(Incident.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Incident] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Incident?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<IncidentUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Incident>(
      id,
      columnValues: columnValues(Incident.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Incident]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<IncidentUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<IncidentTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Incident>(
      columnValues: columnValues(Incident.t.updateTable),
      where: where(Incident.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Incident]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> delete(
    _is.DatabaseSession session,
    List<Incident> rows, {
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Incident>(
      rows,
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Incident].
  Future<Incident> deleteRow(
    _is.DatabaseSession session,
    Incident row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Incident>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IncidentTable> where,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Incident>(
      where: where(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Incident>(
      where: where?.call(Incident.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Incident] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IncidentTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Incident>(
      where: where(Incident.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
