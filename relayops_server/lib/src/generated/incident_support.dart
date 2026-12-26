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
import 'package:serverpod/serverpod.dart' as _is;

/// Someone who has the same problem as a report and tapped "Me too".
abstract class IncidentSupport
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  IncidentSupport._({
    this.id,
    required this.workspaceId,
    required this.incidentId,
    required this.memberId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory IncidentSupport({
    int? id,
    required int workspaceId,
    required int incidentId,
    required int memberId,
    DateTime? createdAt,
  }) = _IncidentSupportImpl;

  factory IncidentSupport.fromJson(Map<String, dynamic> jsonSerialization) {
    return IncidentSupport(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      incidentId: jsonSerialization['incidentId'] as int,
      memberId: jsonSerialization['memberId'] as int,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = IncidentSupportTable();

  static const db = IncidentSupportRepository._();

  @override
  int? id;

  int workspaceId;

  int incidentId;

  /// Not a foreign key, for the same reason as in Notice.
  int memberId;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [IncidentSupport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  IncidentSupport copyWith({
    int? id,
    int? workspaceId,
    int? incidentId,
    int? memberId,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IncidentSupport',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'incidentId': incidentId,
      'memberId': memberId,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static IncidentSupportInclude include() {
    return IncidentSupportInclude._();
  }

  static IncidentSupportIncludeList includeList({
    _is.WhereExpressionBuilder<IncidentSupportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    IncidentSupportInclude? include,
  }) {
    return IncidentSupportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IncidentSupportImpl extends IncidentSupport {
  _IncidentSupportImpl({
    int? id,
    required int workspaceId,
    required int incidentId,
    required int memberId,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         incidentId: incidentId,
         memberId: memberId,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [IncidentSupport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  IncidentSupport copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? incidentId,
    int? memberId,
    DateTime? createdAt,
  }) {
    return IncidentSupport(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      incidentId: incidentId ?? this.incidentId,
      memberId: memberId ?? this.memberId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class IncidentSupportUpdateTable extends _is.UpdateTable<IncidentSupportTable> {
  IncidentSupportUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> incidentId(int value) => _is.ColumnValue(
    table.incidentId,
    value,
  );

  _is.ColumnValue<int, int> memberId(int value) => _is.ColumnValue(
    table.memberId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class IncidentSupportTable extends _is.Table<int?> {
  IncidentSupportTable({super.tableRelation})
    : super(tableName: 'incident_support') {
    updateTable = IncidentSupportUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    incidentId = _is.ColumnInt(
      'incidentId',
      this,
    );
    memberId = _is.ColumnInt(
      'memberId',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final IncidentSupportUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt incidentId;

  /// Not a foreign key, for the same reason as in Notice.
  late final _is.ColumnInt memberId;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    incidentId,
    memberId,
    createdAt,
  ];
}

class IncidentSupportInclude extends _is.IncludeObject {
  IncidentSupportInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => IncidentSupport.t;
}

class IncidentSupportIncludeList extends _is.IncludeList {
  IncidentSupportIncludeList._({
    _is.WhereExpressionBuilder<IncidentSupportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(IncidentSupport.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => IncidentSupport.t;
}

class IncidentSupportRepository {
  const IncidentSupportRepository._();

  /// Returns a list of [IncidentSupport]s matching the given query parameters.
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
  Future<List<IncidentSupport>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentSupportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<IncidentSupport>(
      where: where?.call(IncidentSupport.t),
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [IncidentSupport]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `IncidentSupport.t`.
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
  _ida.Stream<List<IncidentSupport>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentSupportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<IncidentSupport>(
      where: where?.call(IncidentSupport.t),
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [IncidentSupport] matching the given query parameters.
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
  Future<IncidentSupport?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentSupportTable>? where,
    int? offset,
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<IncidentSupport>(
      where: where?.call(IncidentSupport.t),
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [IncidentSupport] by its [id] or null if no such row exists.
  Future<IncidentSupport?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<IncidentSupport>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [IncidentSupport]s in the list and returns the inserted rows.
  ///
  /// The returned [IncidentSupport]s will have their `id` fields set.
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
  Future<List<IncidentSupport>> insert(
    _is.DatabaseSession session,
    List<IncidentSupport> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<IncidentSupport>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [IncidentSupport] and returns the inserted row.
  ///
  /// The returned [IncidentSupport] will have its `id` field set.
  Future<IncidentSupport> insertRow(
    _is.DatabaseSession session,
    IncidentSupport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<IncidentSupport>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [IncidentSupport]s in the list and returns the resulting rows.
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
  /// The returned [IncidentSupport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IncidentSupport>> upsert(
    _is.DatabaseSession session,
    List<IncidentSupport> rows, {
    required _is.ColumnSelections<IncidentSupportTable> conflictColumns,
    _is.ColumnSelections<IncidentSupportTable>? updateColumns,
    _is.WhereExpressionBuilder<IncidentSupportTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<IncidentSupport>(
      rows,
      conflictColumns: conflictColumns(IncidentSupport.t),
      updateColumns: updateColumns?.call(IncidentSupport.t),
      updateWhere: updateWhere?.call(IncidentSupport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [IncidentSupport] and returns the resulting row.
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
  /// The returned [IncidentSupport] will have its `id` field set.
  Future<IncidentSupport?> upsertRow(
    _is.DatabaseSession session,
    IncidentSupport row, {
    required _is.ColumnSelections<IncidentSupportTable> conflictColumns,
    _is.ColumnSelections<IncidentSupportTable>? updateColumns,
    _is.WhereExpressionBuilder<IncidentSupportTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<IncidentSupport>(
      row,
      conflictColumns: conflictColumns(IncidentSupport.t),
      updateColumns: updateColumns?.call(IncidentSupport.t),
      updateWhere: updateWhere?.call(IncidentSupport.t),
      transaction: transaction,
    );
  }

  /// Updates all [IncidentSupport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IncidentSupport>> update(
    _is.DatabaseSession session,
    List<IncidentSupport> rows, {
    _is.ColumnSelections<IncidentSupportTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<IncidentSupport>(
      rows,
      columns: columns?.call(IncidentSupport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [IncidentSupport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<IncidentSupport> updateRow(
    _is.DatabaseSession session,
    IncidentSupport row, {
    _is.ColumnSelections<IncidentSupportTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<IncidentSupport>(
      row,
      columns: columns?.call(IncidentSupport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [IncidentSupport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<IncidentSupport?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<IncidentSupportUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<IncidentSupport>(
      id,
      columnValues: columnValues(IncidentSupport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [IncidentSupport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<IncidentSupport>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<IncidentSupportUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<IncidentSupportTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<IncidentSupport>(
      columnValues: columnValues(IncidentSupport.t.updateTable),
      where: where(IncidentSupport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [IncidentSupport]s in the list and returns the deleted rows.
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
  Future<List<IncidentSupport>> delete(
    _is.DatabaseSession session,
    List<IncidentSupport> rows, {
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<IncidentSupport>(
      rows,
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [IncidentSupport].
  Future<IncidentSupport> deleteRow(
    _is.DatabaseSession session,
    IncidentSupport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<IncidentSupport>(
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
  Future<List<IncidentSupport>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IncidentSupportTable> where,
    _is.OrderByBuilder<IncidentSupportTable>? orderBy,
    _is.OrderByListBuilder<IncidentSupportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<IncidentSupport>(
      where: where(IncidentSupport.t),
      orderBy: orderBy?.call(IncidentSupport.t),
      orderByList: orderByList?.call(IncidentSupport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentSupportTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<IncidentSupport>(
      where: where?.call(IncidentSupport.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [IncidentSupport] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IncidentSupportTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<IncidentSupport>(
      where: where(IncidentSupport.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
