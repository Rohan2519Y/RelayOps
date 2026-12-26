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
import 'notice_type.dart' as _inxiikba;

/// One line in a member's notification list.
abstract class Notice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Notice._({
    this.id,
    required this.workspaceId,
    required this.memberId,
    required this.incidentId,
    required this.type,
    required this.title,
    this.actorName,
    this.detail,
    bool? isRead,
    bool? canOpen,
    DateTime? createdAt,
  }) : isRead = isRead ?? false,
       canOpen = canOpen ?? true,
       createdAt = createdAt ?? DateTime.now();

  factory Notice({
    int? id,
    required int workspaceId,
    required int memberId,
    required int incidentId,
    required _inxiikba.NoticeType type,
    required String title,
    String? actorName,
    String? detail,
    bool? isRead,
    bool? canOpen,
    DateTime? createdAt,
  }) = _NoticeImpl;

  factory Notice.fromJson(Map<String, dynamic> jsonSerialization) {
    return Notice(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      memberId: jsonSerialization['memberId'] as int,
      incidentId: jsonSerialization['incidentId'] as int,
      type: _inxiikba.NoticeType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      title: jsonSerialization['title'] as String,
      actorName: jsonSerialization['actorName'] as String?,
      detail: jsonSerialization['detail'] as String?,
      isRead: jsonSerialization['isRead'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isRead']),
      canOpen: jsonSerialization['canOpen'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['canOpen']),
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

  /// The reader. Not a foreign key: checking one locks the member's row, which
  /// assignment needs free. Rows are only written from a query over members.
  int memberId;

  int incidentId;

  _inxiikba.NoticeType type;

  /// The report's title, copied so that the list reads one table.
  String title;

  /// Who did it. Null means the system.
  String? actorName;

  /// The comment or the reason.
  String? detail;

  bool isRead;

  /// False for people who joined someone else's report: they hear about it but
  /// may not open it.
  bool canOpen;

  DateTime createdAt;

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Notice copyWith({
    int? id,
    int? workspaceId,
    int? memberId,
    int? incidentId,
    _inxiikba.NoticeType? type,
    String? title,
    String? actorName,
    String? detail,
    bool? isRead,
    bool? canOpen,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'memberId': memberId,
      'incidentId': incidentId,
      'type': type.toJson(),
      'title': title,
      if (actorName != null) 'actorName': actorName,
      if (detail != null) 'detail': detail,
      'isRead': isRead,
      'canOpen': canOpen,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'memberId': memberId,
      'incidentId': incidentId,
      'type': type.toJson(),
      'title': title,
      if (actorName != null) 'actorName': actorName,
      if (detail != null) 'detail': detail,
      'isRead': isRead,
      'canOpen': canOpen,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NoticeImpl extends Notice {
  _NoticeImpl({
    int? id,
    required int workspaceId,
    required int memberId,
    required int incidentId,
    required _inxiikba.NoticeType type,
    required String title,
    String? actorName,
    String? detail,
    bool? isRead,
    bool? canOpen,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         memberId: memberId,
         incidentId: incidentId,
         type: type,
         title: title,
         actorName: actorName,
         detail: detail,
         isRead: isRead,
         canOpen: canOpen,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Notice copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? memberId,
    int? incidentId,
    _inxiikba.NoticeType? type,
    String? title,
    Object? actorName = _Undefined,
    Object? detail = _Undefined,
    bool? isRead,
    bool? canOpen,
    DateTime? createdAt,
  }) {
    return Notice(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      memberId: memberId ?? this.memberId,
      incidentId: incidentId ?? this.incidentId,
      type: type ?? this.type,
      title: title ?? this.title,
      actorName: actorName is String? ? actorName : this.actorName,
      detail: detail is String? ? detail : this.detail,
      isRead: isRead ?? this.isRead,
      canOpen: canOpen ?? this.canOpen,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
