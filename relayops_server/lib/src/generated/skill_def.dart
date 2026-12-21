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

abstract class SkillDef
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SkillDef._({
    this.id,
    required this.workspaceId,
    required this.key,
    required this.label,
  });

  factory SkillDef({
    int? id,
    required int workspaceId,
    required String key,
    required String label,
  }) = _SkillDefImpl;

  factory SkillDef.fromJson(Map<String, dynamic> jsonSerialization) {
    return SkillDef(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      key: jsonSerialization['key'] as String,
      label: jsonSerialization['label'] as String,
    );
  }

  static final t = SkillDefTable();

  static const db = SkillDefRepository._();

  @override
  int? id;

  int workspaceId;

  String key;

  String label;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SkillDef]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SkillDef copyWith({
    int? id,
    int? workspaceId,
    String? key,
    String? label,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SkillDef',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'key': key,
      'label': label,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SkillDef',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'key': key,
      'label': label,
    };
  }

  static SkillDefInclude include() {
    return SkillDefInclude._();
  }

  static SkillDefIncludeList includeList({
    _is.WhereExpressionBuilder<SkillDefTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    SkillDefInclude? include,
  }) {
    return SkillDefIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SkillDefImpl extends SkillDef {
  _SkillDefImpl({
    int? id,
    required int workspaceId,
    required String key,
    required String label,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         key: key,
         label: label,
       );

  /// Returns a shallow copy of this [SkillDef]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SkillDef copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? key,
    String? label,
  }) {
    return SkillDef(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      key: key ?? this.key,
      label: label ?? this.label,
    );
  }
}

class SkillDefUpdateTable extends _is.UpdateTable<SkillDefTable> {
  SkillDefUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> key(String value) => _is.ColumnValue(
    table.key,
    value,
  );

  _is.ColumnValue<String, String> label(String value) => _is.ColumnValue(
    table.label,
    value,
  );
}

class SkillDefTable extends _is.Table<int?> {
  SkillDefTable({super.tableRelation}) : super(tableName: 'skill_def') {
    updateTable = SkillDefUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
    );
    key = _is.ColumnString(
      'key',
      this,
    );
    label = _is.ColumnString(
      'label',
      this,
    );
  }

  late final SkillDefUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnString key;

  late final _is.ColumnString label;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    key,
    label,
  ];
}

class SkillDefInclude extends _is.IncludeObject {
  SkillDefInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SkillDef.t;
}

class SkillDefIncludeList extends _is.IncludeList {
  SkillDefIncludeList._({
    _is.WhereExpressionBuilder<SkillDefTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SkillDef.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SkillDef.t;
}

class SkillDefRepository {
  const SkillDefRepository._();

  /// Returns a list of [SkillDef]s matching the given query parameters.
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
  Future<List<SkillDef>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SkillDefTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SkillDef>(
      where: where?.call(SkillDef.t),
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SkillDef]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SkillDef.t`.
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
  _ida.Stream<List<SkillDef>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SkillDefTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SkillDef>(
      where: where?.call(SkillDef.t),
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SkillDef] matching the given query parameters.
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
  Future<SkillDef?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SkillDefTable>? where,
    int? offset,
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SkillDef>(
      where: where?.call(SkillDef.t),
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SkillDef] by its [id] or null if no such row exists.
  Future<SkillDef?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SkillDef>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SkillDef]s in the list and returns the inserted rows.
  ///
  /// The returned [SkillDef]s will have their `id` fields set.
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
  Future<List<SkillDef>> insert(
    _is.DatabaseSession session,
    List<SkillDef> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SkillDef>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SkillDef] and returns the inserted row.
  ///
  /// The returned [SkillDef] will have its `id` field set.
  Future<SkillDef> insertRow(
    _is.DatabaseSession session,
    SkillDef row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SkillDef>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SkillDef]s in the list and returns the resulting rows.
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
  /// The returned [SkillDef]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SkillDef>> upsert(
    _is.DatabaseSession session,
    List<SkillDef> rows, {
    required _is.ColumnSelections<SkillDefTable> conflictColumns,
    _is.ColumnSelections<SkillDefTable>? updateColumns,
    _is.WhereExpressionBuilder<SkillDefTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SkillDef>(
      rows,
      conflictColumns: conflictColumns(SkillDef.t),
      updateColumns: updateColumns?.call(SkillDef.t),
      updateWhere: updateWhere?.call(SkillDef.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SkillDef] and returns the resulting row.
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
  /// The returned [SkillDef] will have its `id` field set.
  Future<SkillDef?> upsertRow(
    _is.DatabaseSession session,
    SkillDef row, {
    required _is.ColumnSelections<SkillDefTable> conflictColumns,
    _is.ColumnSelections<SkillDefTable>? updateColumns,
    _is.WhereExpressionBuilder<SkillDefTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SkillDef>(
      row,
      conflictColumns: conflictColumns(SkillDef.t),
      updateColumns: updateColumns?.call(SkillDef.t),
      updateWhere: updateWhere?.call(SkillDef.t),
      transaction: transaction,
    );
  }

  /// Updates all [SkillDef]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SkillDef>> update(
    _is.DatabaseSession session,
    List<SkillDef> rows, {
    _is.ColumnSelections<SkillDefTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SkillDef>(
      rows,
      columns: columns?.call(SkillDef.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SkillDef]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SkillDef> updateRow(
    _is.DatabaseSession session,
    SkillDef row, {
    _is.ColumnSelections<SkillDefTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SkillDef>(
      row,
      columns: columns?.call(SkillDef.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SkillDef] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SkillDef?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SkillDefUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SkillDef>(
      id,
      columnValues: columnValues(SkillDef.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SkillDef]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SkillDef>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SkillDefUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SkillDefTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SkillDef>(
      columnValues: columnValues(SkillDef.t.updateTable),
      where: where(SkillDef.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SkillDef]s in the list and returns the deleted rows.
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
  Future<List<SkillDef>> delete(
    _is.DatabaseSession session,
    List<SkillDef> rows, {
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SkillDef>(
      rows,
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SkillDef].
  Future<SkillDef> deleteRow(
    _is.DatabaseSession session,
    SkillDef row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SkillDef>(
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
  Future<List<SkillDef>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SkillDefTable> where,
    _is.OrderByBuilder<SkillDefTable>? orderBy,
    _is.OrderByListBuilder<SkillDefTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SkillDef>(
      where: where(SkillDef.t),
      orderBy: orderBy?.call(SkillDef.t),
      orderByList: orderByList?.call(SkillDef.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SkillDefTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SkillDef>(
      where: where?.call(SkillDef.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SkillDef] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SkillDefTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SkillDef>(
      where: where(SkillDef.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
