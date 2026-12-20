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

abstract class ExtractedEntity
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ExtractedEntity._({
    this.id,
    required this.reportId,
    required this.type,
    required this.value,
    this.intel,
  });

  factory ExtractedEntity({
    int? id,
    required int reportId,
    required String type,
    required String value,
    String? intel,
  }) = _ExtractedEntityImpl;

  factory ExtractedEntity.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExtractedEntity(
      id: jsonSerialization['id'] as int?,
      reportId: jsonSerialization['reportId'] as int,
      type: jsonSerialization['type'] as String,
      value: jsonSerialization['value'] as String,
      intel: jsonSerialization['intel'] as String?,
    );
  }

  static final t = ExtractedEntityTable();

  static const db = ExtractedEntityRepository._();

  @override
  int? id;

  int reportId;

  String type;

  String value;

  String? intel;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ExtractedEntity]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ExtractedEntity copyWith({
    int? id,
    int? reportId,
    String? type,
    String? value,
    String? intel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExtractedEntity',
      if (id != null) 'id': id,
      'reportId': reportId,
      'type': type,
      'value': value,
      if (intel != null) 'intel': intel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExtractedEntity',
      if (id != null) 'id': id,
      'reportId': reportId,
      'type': type,
      'value': value,
      if (intel != null) 'intel': intel,
    };
  }

  static ExtractedEntityInclude include() {
    return ExtractedEntityInclude._();
  }

  static ExtractedEntityIncludeList includeList({
    _is.WhereExpressionBuilder<ExtractedEntityTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    ExtractedEntityInclude? include,
  }) {
    return ExtractedEntityIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExtractedEntityImpl extends ExtractedEntity {
  _ExtractedEntityImpl({
    int? id,
    required int reportId,
    required String type,
    required String value,
    String? intel,
  }) : super._(
         id: id,
         reportId: reportId,
         type: type,
         value: value,
         intel: intel,
       );

  /// Returns a shallow copy of this [ExtractedEntity]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ExtractedEntity copyWith({
    Object? id = _Undefined,
    int? reportId,
    String? type,
    String? value,
    Object? intel = _Undefined,
  }) {
    return ExtractedEntity(
      id: id is int? ? id : this.id,
      reportId: reportId ?? this.reportId,
      type: type ?? this.type,
      value: value ?? this.value,
      intel: intel is String? ? intel : this.intel,
    );
  }
}

class ExtractedEntityUpdateTable extends _is.UpdateTable<ExtractedEntityTable> {
  ExtractedEntityUpdateTable(super.table);

  _is.ColumnValue<int, int> reportId(int value) => _is.ColumnValue(
    table.reportId,
    value,
  );

  _is.ColumnValue<String, String> type(String value) => _is.ColumnValue(
    table.type,
    value,
  );

  _is.ColumnValue<String, String> value(String value) => _is.ColumnValue(
    table.value,
    value,
  );

  _is.ColumnValue<String, String> intel(String? value) => _is.ColumnValue(
    table.intel,
    value,
  );
}

class ExtractedEntityTable extends _is.Table<int?> {
  ExtractedEntityTable({super.tableRelation})
    : super(tableName: 'extracted_entity') {
    updateTable = ExtractedEntityUpdateTable(this);
    reportId = _is.ColumnInt(
      'reportId',
      this,
    );
    type = _is.ColumnString(
      'type',
      this,
    );
    value = _is.ColumnString(
      'value',
      this,
    );
    intel = _is.ColumnString(
      'intel',
      this,
    );
  }

  late final ExtractedEntityUpdateTable updateTable;

  late final _is.ColumnInt reportId;

  late final _is.ColumnString type;

  late final _is.ColumnString value;

  late final _is.ColumnString intel;

  @override
  List<_is.Column> get columns => [
    id,
    reportId,
    type,
    value,
    intel,
  ];
}

class ExtractedEntityInclude extends _is.IncludeObject {
  ExtractedEntityInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ExtractedEntity.t;
}

class ExtractedEntityIncludeList extends _is.IncludeList {
  ExtractedEntityIncludeList._({
    _is.WhereExpressionBuilder<ExtractedEntityTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExtractedEntity.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ExtractedEntity.t;
}

class ExtractedEntityRepository {
  const ExtractedEntityRepository._();

  /// Returns a list of [ExtractedEntity]s matching the given query parameters.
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
  Future<List<ExtractedEntity>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExtractedEntityTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExtractedEntity>(
      where: where?.call(ExtractedEntity.t),
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExtractedEntity]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExtractedEntity.t`.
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
  _ida.Stream<List<ExtractedEntity>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExtractedEntityTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExtractedEntity>(
      where: where?.call(ExtractedEntity.t),
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExtractedEntity] matching the given query parameters.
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
  Future<ExtractedEntity?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExtractedEntityTable>? where,
    int? offset,
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExtractedEntity>(
      where: where?.call(ExtractedEntity.t),
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExtractedEntity] by its [id] or null if no such row exists.
  Future<ExtractedEntity?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExtractedEntity>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExtractedEntity]s in the list and returns the inserted rows.
  ///
  /// The returned [ExtractedEntity]s will have their `id` fields set.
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
  Future<List<ExtractedEntity>> insert(
    _is.DatabaseSession session,
    List<ExtractedEntity> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExtractedEntity>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExtractedEntity] and returns the inserted row.
  ///
  /// The returned [ExtractedEntity] will have its `id` field set.
  Future<ExtractedEntity> insertRow(
    _is.DatabaseSession session,
    ExtractedEntity row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExtractedEntity>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ExtractedEntity]s in the list and returns the resulting rows.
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
  /// The returned [ExtractedEntity]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExtractedEntity>> upsert(
    _is.DatabaseSession session,
    List<ExtractedEntity> rows, {
    required _is.ColumnSelections<ExtractedEntityTable> conflictColumns,
    _is.ColumnSelections<ExtractedEntityTable>? updateColumns,
    _is.WhereExpressionBuilder<ExtractedEntityTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExtractedEntity>(
      rows,
      conflictColumns: conflictColumns(ExtractedEntity.t),
      updateColumns: updateColumns?.call(ExtractedEntity.t),
      updateWhere: updateWhere?.call(ExtractedEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExtractedEntity] and returns the resulting row.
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
  /// The returned [ExtractedEntity] will have its `id` field set.
  Future<ExtractedEntity?> upsertRow(
    _is.DatabaseSession session,
    ExtractedEntity row, {
    required _is.ColumnSelections<ExtractedEntityTable> conflictColumns,
    _is.ColumnSelections<ExtractedEntityTable>? updateColumns,
    _is.WhereExpressionBuilder<ExtractedEntityTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExtractedEntity>(
      row,
      conflictColumns: conflictColumns(ExtractedEntity.t),
      updateColumns: updateColumns?.call(ExtractedEntity.t),
      updateWhere: updateWhere?.call(ExtractedEntity.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExtractedEntity]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExtractedEntity>> update(
    _is.DatabaseSession session,
    List<ExtractedEntity> rows, {
    _is.ColumnSelections<ExtractedEntityTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExtractedEntity>(
      rows,
      columns: columns?.call(ExtractedEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExtractedEntity]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExtractedEntity> updateRow(
    _is.DatabaseSession session,
    ExtractedEntity row, {
    _is.ColumnSelections<ExtractedEntityTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExtractedEntity>(
      row,
      columns: columns?.call(ExtractedEntity.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExtractedEntity] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExtractedEntity?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ExtractedEntityUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ExtractedEntity>(
      id,
      columnValues: columnValues(ExtractedEntity.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExtractedEntity]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExtractedEntity>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ExtractedEntityUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ExtractedEntityTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExtractedEntity>(
      columnValues: columnValues(ExtractedEntity.t.updateTable),
      where: where(ExtractedEntity.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExtractedEntity]s in the list and returns the deleted rows.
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
  Future<List<ExtractedEntity>> delete(
    _is.DatabaseSession session,
    List<ExtractedEntity> rows, {
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExtractedEntity>(
      rows,
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExtractedEntity].
  Future<ExtractedEntity> deleteRow(
    _is.DatabaseSession session,
    ExtractedEntity row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExtractedEntity>(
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
  Future<List<ExtractedEntity>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExtractedEntityTable> where,
    _is.OrderByBuilder<ExtractedEntityTable>? orderBy,
    _is.OrderByListBuilder<ExtractedEntityTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExtractedEntity>(
      where: where(ExtractedEntity.t),
      orderBy: orderBy?.call(ExtractedEntity.t),
      orderByList: orderByList?.call(ExtractedEntity.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExtractedEntityTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ExtractedEntity>(
      where: where?.call(ExtractedEntity.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExtractedEntity] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExtractedEntityTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExtractedEntity>(
      where: where(ExtractedEntity.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
