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

/// Attempts counted for one limiter and caller. In the database, so every
/// server instance counts together.
abstract class RateLimit
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RateLimit._({
    this.id,
    required this.key,
    required this.hits,
    required this.resetsAt,
  });

  factory RateLimit({
    int? id,
    required String key,
    required int hits,
    required DateTime resetsAt,
  }) = _RateLimitImpl;

  factory RateLimit.fromJson(Map<String, dynamic> jsonSerialization) {
    return RateLimit(
      id: jsonSerialization['id'] as int?,
      key: jsonSerialization['key'] as String,
      hits: jsonSerialization['hits'] as int,
      resetsAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['resetsAt'],
      ),
    );
  }

  static final t = RateLimitTable();

  static const db = RateLimitRepository._();

  @override
  int? id;

  String key;

  int hits;

  DateTime resetsAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RateLimit]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RateLimit copyWith({
    int? id,
    String? key,
    int? hits,
    DateTime? resetsAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RateLimit',
      if (id != null) 'id': id,
      'key': key,
      'hits': hits,
      'resetsAt': resetsAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static RateLimitInclude include() {
    return RateLimitInclude._();
  }

  static RateLimitIncludeList includeList({
    _is.WhereExpressionBuilder<RateLimitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    RateLimitInclude? include,
  }) {
    return RateLimitIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RateLimitImpl extends RateLimit {
  _RateLimitImpl({
    int? id,
    required String key,
    required int hits,
    required DateTime resetsAt,
  }) : super._(
         id: id,
         key: key,
         hits: hits,
         resetsAt: resetsAt,
       );

  /// Returns a shallow copy of this [RateLimit]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RateLimit copyWith({
    Object? id = _Undefined,
    String? key,
    int? hits,
    DateTime? resetsAt,
  }) {
    return RateLimit(
      id: id is int? ? id : this.id,
      key: key ?? this.key,
      hits: hits ?? this.hits,
      resetsAt: resetsAt ?? this.resetsAt,
    );
  }
}

class RateLimitUpdateTable extends _is.UpdateTable<RateLimitTable> {
  RateLimitUpdateTable(super.table);

  _is.ColumnValue<String, String> key(String value) => _is.ColumnValue(
    table.key,
    value,
  );

  _is.ColumnValue<int, int> hits(int value) => _is.ColumnValue(
    table.hits,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> resetsAt(DateTime value) =>
      _is.ColumnValue(
        table.resetsAt,
        value,
      );
}

class RateLimitTable extends _is.Table<int?> {
  RateLimitTable({super.tableRelation}) : super(tableName: 'rate_limit') {
    updateTable = RateLimitUpdateTable(this);
    key = _is.ColumnString(
      'key',
      this,
    );
    hits = _is.ColumnInt(
      'hits',
      this,
    );
    resetsAt = _is.ColumnDateTime(
      'resetsAt',
      this,
    );
  }

  late final RateLimitUpdateTable updateTable;

  late final _is.ColumnString key;

  late final _is.ColumnInt hits;

  late final _is.ColumnDateTime resetsAt;

  @override
  List<_is.Column> get columns => [
    id,
    key,
    hits,
    resetsAt,
  ];
}

class RateLimitInclude extends _is.IncludeObject {
  RateLimitInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RateLimit.t;
}

class RateLimitIncludeList extends _is.IncludeList {
  RateLimitIncludeList._({
    _is.WhereExpressionBuilder<RateLimitTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RateLimit.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RateLimit.t;
}

class RateLimitRepository {
  const RateLimitRepository._();

  /// Returns a list of [RateLimit]s matching the given query parameters.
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
  Future<List<RateLimit>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RateLimitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RateLimit>(
      where: where?.call(RateLimit.t),
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RateLimit]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RateLimit.t`.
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
  _ida.Stream<List<RateLimit>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RateLimitTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RateLimit>(
      where: where?.call(RateLimit.t),
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RateLimit] matching the given query parameters.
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
  Future<RateLimit?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RateLimitTable>? where,
    int? offset,
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RateLimit>(
      where: where?.call(RateLimit.t),
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RateLimit] by its [id] or null if no such row exists.
  Future<RateLimit?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RateLimit>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RateLimit]s in the list and returns the inserted rows.
  ///
  /// The returned [RateLimit]s will have their `id` fields set.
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
  Future<List<RateLimit>> insert(
    _is.DatabaseSession session,
    List<RateLimit> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RateLimit>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RateLimit] and returns the inserted row.
  ///
  /// The returned [RateLimit] will have its `id` field set.
  Future<RateLimit> insertRow(
    _is.DatabaseSession session,
    RateLimit row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RateLimit>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RateLimit]s in the list and returns the resulting rows.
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
  /// The returned [RateLimit]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RateLimit>> upsert(
    _is.DatabaseSession session,
    List<RateLimit> rows, {
    required _is.ColumnSelections<RateLimitTable> conflictColumns,
    _is.ColumnSelections<RateLimitTable>? updateColumns,
    _is.WhereExpressionBuilder<RateLimitTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RateLimit>(
      rows,
      conflictColumns: conflictColumns(RateLimit.t),
      updateColumns: updateColumns?.call(RateLimit.t),
      updateWhere: updateWhere?.call(RateLimit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RateLimit] and returns the resulting row.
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
  /// The returned [RateLimit] will have its `id` field set.
  Future<RateLimit?> upsertRow(
    _is.DatabaseSession session,
    RateLimit row, {
    required _is.ColumnSelections<RateLimitTable> conflictColumns,
    _is.ColumnSelections<RateLimitTable>? updateColumns,
    _is.WhereExpressionBuilder<RateLimitTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RateLimit>(
      row,
      conflictColumns: conflictColumns(RateLimit.t),
      updateColumns: updateColumns?.call(RateLimit.t),
      updateWhere: updateWhere?.call(RateLimit.t),
      transaction: transaction,
    );
  }

  /// Updates all [RateLimit]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RateLimit>> update(
    _is.DatabaseSession session,
    List<RateLimit> rows, {
    _is.ColumnSelections<RateLimitTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RateLimit>(
      rows,
      columns: columns?.call(RateLimit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RateLimit]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RateLimit> updateRow(
    _is.DatabaseSession session,
    RateLimit row, {
    _is.ColumnSelections<RateLimitTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RateLimit>(
      row,
      columns: columns?.call(RateLimit.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RateLimit] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RateLimit?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RateLimitUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RateLimit>(
      id,
      columnValues: columnValues(RateLimit.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RateLimit]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RateLimit>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RateLimitUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RateLimitTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RateLimit>(
      columnValues: columnValues(RateLimit.t.updateTable),
      where: where(RateLimit.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RateLimit]s in the list and returns the deleted rows.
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
  Future<List<RateLimit>> delete(
    _is.DatabaseSession session,
    List<RateLimit> rows, {
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RateLimit>(
      rows,
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RateLimit].
  Future<RateLimit> deleteRow(
    _is.DatabaseSession session,
    RateLimit row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RateLimit>(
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
  Future<List<RateLimit>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RateLimitTable> where,
    _is.OrderByBuilder<RateLimitTable>? orderBy,
    _is.OrderByListBuilder<RateLimitTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RateLimit>(
      where: where(RateLimit.t),
      orderBy: orderBy?.call(RateLimit.t),
      orderByList: orderByList?.call(RateLimit.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RateLimitTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RateLimit>(
      where: where?.call(RateLimit.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RateLimit] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RateLimitTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RateLimit>(
      where: where(RateLimit.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
