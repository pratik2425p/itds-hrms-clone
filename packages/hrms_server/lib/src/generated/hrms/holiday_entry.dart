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
import 'package:serverpod/serverpod.dart' as _i1;

abstract class HolidayEntry
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  HolidayEntry._({
    this.id,
    required this.name,
    required this.date,
    required this.day,
    required this.type,
  });

  factory HolidayEntry({
    int? id,
    required String name,
    required String date,
    required String day,
    required String type,
  }) = _HolidayEntryImpl;

  factory HolidayEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return HolidayEntry(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      date: jsonSerialization['date'] as String,
      day: jsonSerialization['day'] as String,
      type: jsonSerialization['type'] as String,
    );
  }

  static final t = HolidayEntryTable();

  static const db = HolidayEntryRepository._();

  @override
  int? id;

  String name;

  String date;

  String day;

  String type;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [HolidayEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  HolidayEntry copyWith({
    int? id,
    String? name,
    String? date,
    String? day,
    String? type,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HolidayEntry',
      if (id != null) 'id': id,
      'name': name,
      'date': date,
      'day': day,
      'type': type,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HolidayEntry',
      if (id != null) 'id': id,
      'name': name,
      'date': date,
      'day': day,
      'type': type,
    };
  }

  static HolidayEntryInclude include() {
    return HolidayEntryInclude._();
  }

  static HolidayEntryIncludeList includeList({
    _i1.WhereExpressionBuilder<HolidayEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<HolidayEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<HolidayEntryTable>? orderByList,
    HolidayEntryInclude? include,
  }) {
    return HolidayEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HolidayEntry.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(HolidayEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HolidayEntryImpl extends HolidayEntry {
  _HolidayEntryImpl({
    int? id,
    required String name,
    required String date,
    required String day,
    required String type,
  }) : super._(
         id: id,
         name: name,
         date: date,
         day: day,
         type: type,
       );

  /// Returns a shallow copy of this [HolidayEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  HolidayEntry copyWith({
    Object? id = _Undefined,
    String? name,
    String? date,
    String? day,
    String? type,
  }) {
    return HolidayEntry(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      day: day ?? this.day,
      type: type ?? this.type,
    );
  }
}

class HolidayEntryUpdateTable extends _i1.UpdateTable<HolidayEntryTable> {
  HolidayEntryUpdateTable(super.table);

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> date(String value) => _i1.ColumnValue(
    table.date,
    value,
  );

  _i1.ColumnValue<String, String> day(String value) => _i1.ColumnValue(
    table.day,
    value,
  );

  _i1.ColumnValue<String, String> type(String value) => _i1.ColumnValue(
    table.type,
    value,
  );
}

class HolidayEntryTable extends _i1.Table<int?> {
  HolidayEntryTable({super.tableRelation}) : super(tableName: 'holiday_entry') {
    updateTable = HolidayEntryUpdateTable(this);
    name = _i1.ColumnString(
      'name',
      this,
    );
    date = _i1.ColumnString(
      'date',
      this,
    );
    day = _i1.ColumnString(
      'day',
      this,
    );
    type = _i1.ColumnString(
      'type',
      this,
    );
  }

  late final HolidayEntryUpdateTable updateTable;

  late final _i1.ColumnString name;

  late final _i1.ColumnString date;

  late final _i1.ColumnString day;

  late final _i1.ColumnString type;

  @override
  List<_i1.Column> get columns => [
    id,
    name,
    date,
    day,
    type,
  ];
}

class HolidayEntryInclude extends _i1.IncludeObject {
  HolidayEntryInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => HolidayEntry.t;
}

class HolidayEntryIncludeList extends _i1.IncludeList {
  HolidayEntryIncludeList._({
    _i1.WhereExpressionBuilder<HolidayEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(HolidayEntry.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => HolidayEntry.t;
}

class HolidayEntryRepository {
  const HolidayEntryRepository._();

  /// Returns a list of [HolidayEntry]s matching the given query parameters.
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
  Future<List<HolidayEntry>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<HolidayEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<HolidayEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<HolidayEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<HolidayEntry>(
      where: where?.call(HolidayEntry.t),
      orderBy: orderBy?.call(HolidayEntry.t),
      orderByList: orderByList?.call(HolidayEntry.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [HolidayEntry] matching the given query parameters.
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
  Future<HolidayEntry?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<HolidayEntryTable>? where,
    int? offset,
    _i1.OrderByBuilder<HolidayEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<HolidayEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<HolidayEntry>(
      where: where?.call(HolidayEntry.t),
      orderBy: orderBy?.call(HolidayEntry.t),
      orderByList: orderByList?.call(HolidayEntry.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [HolidayEntry] by its [id] or null if no such row exists.
  Future<HolidayEntry?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<HolidayEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [HolidayEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [HolidayEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<HolidayEntry>> insert(
    _i1.DatabaseSession session,
    List<HolidayEntry> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<HolidayEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [HolidayEntry] and returns the inserted row.
  ///
  /// The returned [HolidayEntry] will have its `id` field set.
  Future<HolidayEntry> insertRow(
    _i1.DatabaseSession session,
    HolidayEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<HolidayEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [HolidayEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<HolidayEntry>> update(
    _i1.DatabaseSession session,
    List<HolidayEntry> rows, {
    _i1.ColumnSelections<HolidayEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<HolidayEntry>(
      rows,
      columns: columns?.call(HolidayEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HolidayEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<HolidayEntry> updateRow(
    _i1.DatabaseSession session,
    HolidayEntry row, {
    _i1.ColumnSelections<HolidayEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<HolidayEntry>(
      row,
      columns: columns?.call(HolidayEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [HolidayEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<HolidayEntry?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<HolidayEntryUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<HolidayEntry>(
      id,
      columnValues: columnValues(HolidayEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [HolidayEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<HolidayEntry>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<HolidayEntryUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<HolidayEntryTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<HolidayEntryTable>? orderBy,
    _i1.OrderByListBuilder<HolidayEntryTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<HolidayEntry>(
      columnValues: columnValues(HolidayEntry.t.updateTable),
      where: where(HolidayEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(HolidayEntry.t),
      orderByList: orderByList?.call(HolidayEntry.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [HolidayEntry]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<HolidayEntry>> delete(
    _i1.DatabaseSession session,
    List<HolidayEntry> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<HolidayEntry>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [HolidayEntry].
  Future<HolidayEntry> deleteRow(
    _i1.DatabaseSession session,
    HolidayEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<HolidayEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<HolidayEntry>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<HolidayEntryTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<HolidayEntry>(
      where: where(HolidayEntry.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<HolidayEntryTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<HolidayEntry>(
      where: where?.call(HolidayEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [HolidayEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<HolidayEntryTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<HolidayEntry>(
      where: where(HolidayEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
