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

abstract class TrendingScam
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  TrendingScam._({
    this.id,
    required this.category,
    required this.sampleText,
    required this.reportCount,
    required this.lastSeen,
  });

  factory TrendingScam({
    int? id,
    required String category,
    required String sampleText,
    required int reportCount,
    required DateTime lastSeen,
  }) = _TrendingScamImpl;

  factory TrendingScam.fromJson(Map<String, dynamic> jsonSerialization) {
    return TrendingScam(
      id: jsonSerialization['id'] as int?,
      category: jsonSerialization['category'] as String,
      sampleText: jsonSerialization['sampleText'] as String,
      reportCount: jsonSerialization['reportCount'] as int,
      lastSeen: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastSeen'],
      ),
    );
  }

  static final t = TrendingScamTable();

  static const db = TrendingScamRepository._();

  @override
  int? id;

  String category;

  String sampleText;

  int reportCount;

  DateTime lastSeen;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [TrendingScam]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  TrendingScam copyWith({
    int? id,
    String? category,
    String? sampleText,
    int? reportCount,
    DateTime? lastSeen,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TrendingScam',
      if (id != null) 'id': id,
      'category': category,
      'sampleText': sampleText,
      'reportCount': reportCount,
      'lastSeen': lastSeen.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TrendingScam',
      if (id != null) 'id': id,
      'category': category,
      'sampleText': sampleText,
      'reportCount': reportCount,
      'lastSeen': lastSeen.toJson(),
    };
  }

  static TrendingScamInclude include() {
    return TrendingScamInclude._();
  }

  static TrendingScamIncludeList includeList({
    _is.WhereExpressionBuilder<TrendingScamTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    TrendingScamInclude? include,
  }) {
    return TrendingScamIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TrendingScamImpl extends TrendingScam {
  _TrendingScamImpl({
    int? id,
    required String category,
    required String sampleText,
    required int reportCount,
    required DateTime lastSeen,
  }) : super._(
         id: id,
         category: category,
         sampleText: sampleText,
         reportCount: reportCount,
         lastSeen: lastSeen,
       );

  /// Returns a shallow copy of this [TrendingScam]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  TrendingScam copyWith({
    Object? id = _Undefined,
    String? category,
    String? sampleText,
    int? reportCount,
    DateTime? lastSeen,
  }) {
    return TrendingScam(
      id: id is int? ? id : this.id,
      category: category ?? this.category,
      sampleText: sampleText ?? this.sampleText,
      reportCount: reportCount ?? this.reportCount,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}

class TrendingScamUpdateTable extends _is.UpdateTable<TrendingScamTable> {
  TrendingScamUpdateTable(super.table);

  _is.ColumnValue<String, String> category(String value) => _is.ColumnValue(
    table.category,
    value,
  );

  _is.ColumnValue<String, String> sampleText(String value) => _is.ColumnValue(
    table.sampleText,
    value,
  );

  _is.ColumnValue<int, int> reportCount(int value) => _is.ColumnValue(
    table.reportCount,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> lastSeen(DateTime value) =>
      _is.ColumnValue(
        table.lastSeen,
        value,
      );
}

class TrendingScamTable extends _is.Table<int?> {
  TrendingScamTable({super.tableRelation}) : super(tableName: 'trending_scam') {
    updateTable = TrendingScamUpdateTable(this);
    category = _is.ColumnString(
      'category',
      this,
    );
    sampleText = _is.ColumnString(
      'sampleText',
      this,
    );
    reportCount = _is.ColumnInt(
      'reportCount',
      this,
    );
    lastSeen = _is.ColumnDateTime(
      'lastSeen',
      this,
    );
  }

  late final TrendingScamUpdateTable updateTable;

  late final _is.ColumnString category;

  late final _is.ColumnString sampleText;

  late final _is.ColumnInt reportCount;

  late final _is.ColumnDateTime lastSeen;

  @override
  List<_is.Column> get columns => [
    id,
    category,
    sampleText,
    reportCount,
    lastSeen,
  ];
}

class TrendingScamInclude extends _is.IncludeObject {
  TrendingScamInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => TrendingScam.t;
}

class TrendingScamIncludeList extends _is.IncludeList {
  TrendingScamIncludeList._({
    _is.WhereExpressionBuilder<TrendingScamTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TrendingScam.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => TrendingScam.t;
}

class TrendingScamRepository {
  const TrendingScamRepository._();

  /// Returns a list of [TrendingScam]s matching the given query parameters.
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
  Future<List<TrendingScam>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TrendingScamTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TrendingScam>(
      where: where?.call(TrendingScam.t),
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [TrendingScam]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `TrendingScam.t`.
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
  _ida.Stream<List<TrendingScam>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TrendingScamTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<TrendingScam>(
      where: where?.call(TrendingScam.t),
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [TrendingScam] matching the given query parameters.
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
  Future<TrendingScam?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TrendingScamTable>? where,
    int? offset,
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TrendingScam>(
      where: where?.call(TrendingScam.t),
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TrendingScam] by its [id] or null if no such row exists.
  Future<TrendingScam?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TrendingScam>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TrendingScam]s in the list and returns the inserted rows.
  ///
  /// The returned [TrendingScam]s will have their `id` fields set.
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
  Future<List<TrendingScam>> insert(
    _is.DatabaseSession session,
    List<TrendingScam> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<TrendingScam>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [TrendingScam] and returns the inserted row.
  ///
  /// The returned [TrendingScam] will have its `id` field set.
  Future<TrendingScam> insertRow(
    _is.DatabaseSession session,
    TrendingScam row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<TrendingScam>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [TrendingScam]s in the list and returns the resulting rows.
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
  /// The returned [TrendingScam]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TrendingScam>> upsert(
    _is.DatabaseSession session,
    List<TrendingScam> rows, {
    required _is.ColumnSelections<TrendingScamTable> conflictColumns,
    _is.ColumnSelections<TrendingScamTable>? updateColumns,
    _is.WhereExpressionBuilder<TrendingScamTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<TrendingScam>(
      rows,
      conflictColumns: conflictColumns(TrendingScam.t),
      updateColumns: updateColumns?.call(TrendingScam.t),
      updateWhere: updateWhere?.call(TrendingScam.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [TrendingScam] and returns the resulting row.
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
  /// The returned [TrendingScam] will have its `id` field set.
  Future<TrendingScam?> upsertRow(
    _is.DatabaseSession session,
    TrendingScam row, {
    required _is.ColumnSelections<TrendingScamTable> conflictColumns,
    _is.ColumnSelections<TrendingScamTable>? updateColumns,
    _is.WhereExpressionBuilder<TrendingScamTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<TrendingScam>(
      row,
      conflictColumns: conflictColumns(TrendingScam.t),
      updateColumns: updateColumns?.call(TrendingScam.t),
      updateWhere: updateWhere?.call(TrendingScam.t),
      transaction: transaction,
    );
  }

  /// Updates all [TrendingScam]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TrendingScam>> update(
    _is.DatabaseSession session,
    List<TrendingScam> rows, {
    _is.ColumnSelections<TrendingScamTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<TrendingScam>(
      rows,
      columns: columns?.call(TrendingScam.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [TrendingScam]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TrendingScam> updateRow(
    _is.DatabaseSession session,
    TrendingScam row, {
    _is.ColumnSelections<TrendingScamTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<TrendingScam>(
      row,
      columns: columns?.call(TrendingScam.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TrendingScam] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TrendingScam?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<TrendingScamUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<TrendingScam>(
      id,
      columnValues: columnValues(TrendingScam.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TrendingScam]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<TrendingScam>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<TrendingScamUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<TrendingScamTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<TrendingScam>(
      columnValues: columnValues(TrendingScam.t.updateTable),
      where: where(TrendingScam.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [TrendingScam]s in the list and returns the deleted rows.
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
  Future<List<TrendingScam>> delete(
    _is.DatabaseSession session,
    List<TrendingScam> rows, {
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<TrendingScam>(
      rows,
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [TrendingScam].
  Future<TrendingScam> deleteRow(
    _is.DatabaseSession session,
    TrendingScam row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TrendingScam>(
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
  Future<List<TrendingScam>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TrendingScamTable> where,
    _is.OrderByBuilder<TrendingScamTable>? orderBy,
    _is.OrderByListBuilder<TrendingScamTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<TrendingScam>(
      where: where(TrendingScam.t),
      orderBy: orderBy?.call(TrendingScam.t),
      orderByList: orderByList?.call(TrendingScam.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<TrendingScamTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<TrendingScam>(
      where: where?.call(TrendingScam.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TrendingScam] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<TrendingScamTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TrendingScam>(
      where: where(TrendingScam.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
