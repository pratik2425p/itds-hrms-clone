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

abstract class LeaveRecord
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  LeaveRecord._({
    this.id,
    required this.employeeCode,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    this.reason,
    required this.status,
    required this.appliedAt,
  });

  factory LeaveRecord({
    int? id,
    required String employeeCode,
    required String category,
    required String startDate,
    required String endDate,
    required double totalDays,
    String? reason,
    required String status,
    required DateTime appliedAt,
  }) = _LeaveRecordImpl;

  factory LeaveRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return LeaveRecord(
      id: jsonSerialization['id'] as int?,
      employeeCode: jsonSerialization['employeeCode'] as String,
      category: jsonSerialization['category'] as String,
      startDate: jsonSerialization['startDate'] as String,
      endDate: jsonSerialization['endDate'] as String,
      totalDays: (jsonSerialization['totalDays'] as num).toDouble(),
      reason: jsonSerialization['reason'] as String?,
      status: jsonSerialization['status'] as String,
      appliedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['appliedAt'],
      ),
    );
  }

  static final t = LeaveRecordTable();

  static const db = LeaveRecordRepository._();

  @override
  int? id;

  String employeeCode;

  String category;

  String startDate;

  String endDate;

  double totalDays;

  String? reason;

  String status;

  DateTime appliedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [LeaveRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LeaveRecord copyWith({
    int? id,
    String? employeeCode,
    String? category,
    String? startDate,
    String? endDate,
    double? totalDays,
    String? reason,
    String? status,
    DateTime? appliedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LeaveRecord',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'category': category,
      'startDate': startDate,
      'endDate': endDate,
      'totalDays': totalDays,
      if (reason != null) 'reason': reason,
      'status': status,
      'appliedAt': appliedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LeaveRecord',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'category': category,
      'startDate': startDate,
      'endDate': endDate,
      'totalDays': totalDays,
      if (reason != null) 'reason': reason,
      'status': status,
      'appliedAt': appliedAt.toJson(),
    };
  }

  static LeaveRecordInclude include() {
    return LeaveRecordInclude._();
  }

  static LeaveRecordIncludeList includeList({
    _i1.WhereExpressionBuilder<LeaveRecordTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LeaveRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LeaveRecordTable>? orderByList,
    LeaveRecordInclude? include,
  }) {
    return LeaveRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LeaveRecord.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(LeaveRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LeaveRecordImpl extends LeaveRecord {
  _LeaveRecordImpl({
    int? id,
    required String employeeCode,
    required String category,
    required String startDate,
    required String endDate,
    required double totalDays,
    String? reason,
    required String status,
    required DateTime appliedAt,
  }) : super._(
         id: id,
         employeeCode: employeeCode,
         category: category,
         startDate: startDate,
         endDate: endDate,
         totalDays: totalDays,
         reason: reason,
         status: status,
         appliedAt: appliedAt,
       );

  /// Returns a shallow copy of this [LeaveRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LeaveRecord copyWith({
    Object? id = _Undefined,
    String? employeeCode,
    String? category,
    String? startDate,
    String? endDate,
    double? totalDays,
    Object? reason = _Undefined,
    String? status,
    DateTime? appliedAt,
  }) {
    return LeaveRecord(
      id: id is int? ? id : this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalDays: totalDays ?? this.totalDays,
      reason: reason is String? ? reason : this.reason,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
    );
  }
}

class LeaveRecordUpdateTable extends _i1.UpdateTable<LeaveRecordTable> {
  LeaveRecordUpdateTable(super.table);

  _i1.ColumnValue<String, String> employeeCode(String value) => _i1.ColumnValue(
    table.employeeCode,
    value,
  );

  _i1.ColumnValue<String, String> category(String value) => _i1.ColumnValue(
    table.category,
    value,
  );

  _i1.ColumnValue<String, String> startDate(String value) => _i1.ColumnValue(
    table.startDate,
    value,
  );

  _i1.ColumnValue<String, String> endDate(String value) => _i1.ColumnValue(
    table.endDate,
    value,
  );

  _i1.ColumnValue<double, double> totalDays(double value) => _i1.ColumnValue(
    table.totalDays,
    value,
  );

  _i1.ColumnValue<String, String> reason(String? value) => _i1.ColumnValue(
    table.reason,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> appliedAt(DateTime value) =>
      _i1.ColumnValue(
        table.appliedAt,
        value,
      );
}

class LeaveRecordTable extends _i1.Table<int?> {
  LeaveRecordTable({super.tableRelation}) : super(tableName: 'leave_record') {
    updateTable = LeaveRecordUpdateTable(this);
    employeeCode = _i1.ColumnString(
      'employeeCode',
      this,
    );
    category = _i1.ColumnString(
      'category',
      this,
    );
    startDate = _i1.ColumnString(
      'startDate',
      this,
    );
    endDate = _i1.ColumnString(
      'endDate',
      this,
    );
    totalDays = _i1.ColumnDouble(
      'totalDays',
      this,
    );
    reason = _i1.ColumnString(
      'reason',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    appliedAt = _i1.ColumnDateTime(
      'appliedAt',
      this,
    );
  }

  late final LeaveRecordUpdateTable updateTable;

  late final _i1.ColumnString employeeCode;

  late final _i1.ColumnString category;

  late final _i1.ColumnString startDate;

  late final _i1.ColumnString endDate;

  late final _i1.ColumnDouble totalDays;

  late final _i1.ColumnString reason;

  late final _i1.ColumnString status;

  late final _i1.ColumnDateTime appliedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    employeeCode,
    category,
    startDate,
    endDate,
    totalDays,
    reason,
    status,
    appliedAt,
  ];
}

class LeaveRecordInclude extends _i1.IncludeObject {
  LeaveRecordInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => LeaveRecord.t;
}

class LeaveRecordIncludeList extends _i1.IncludeList {
  LeaveRecordIncludeList._({
    _i1.WhereExpressionBuilder<LeaveRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LeaveRecord.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => LeaveRecord.t;
}

class LeaveRecordRepository {
  const LeaveRecordRepository._();

  /// Returns a list of [LeaveRecord]s matching the given query parameters.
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
  Future<List<LeaveRecord>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LeaveRecordTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LeaveRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LeaveRecordTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LeaveRecord>(
      where: where?.call(LeaveRecord.t),
      orderBy: orderBy?.call(LeaveRecord.t),
      orderByList: orderByList?.call(LeaveRecord.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [LeaveRecord] matching the given query parameters.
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
  Future<LeaveRecord?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LeaveRecordTable>? where,
    int? offset,
    _i1.OrderByBuilder<LeaveRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LeaveRecordTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LeaveRecord>(
      where: where?.call(LeaveRecord.t),
      orderBy: orderBy?.call(LeaveRecord.t),
      orderByList: orderByList?.call(LeaveRecord.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LeaveRecord] by its [id] or null if no such row exists.
  Future<LeaveRecord?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LeaveRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LeaveRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [LeaveRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<LeaveRecord>> insert(
    _i1.DatabaseSession session,
    List<LeaveRecord> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<LeaveRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [LeaveRecord] and returns the inserted row.
  ///
  /// The returned [LeaveRecord] will have its `id` field set.
  Future<LeaveRecord> insertRow(
    _i1.DatabaseSession session,
    LeaveRecord row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<LeaveRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [LeaveRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<LeaveRecord>> update(
    _i1.DatabaseSession session,
    List<LeaveRecord> rows, {
    _i1.ColumnSelections<LeaveRecordTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<LeaveRecord>(
      rows,
      columns: columns?.call(LeaveRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LeaveRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LeaveRecord> updateRow(
    _i1.DatabaseSession session,
    LeaveRecord row, {
    _i1.ColumnSelections<LeaveRecordTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<LeaveRecord>(
      row,
      columns: columns?.call(LeaveRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LeaveRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LeaveRecord?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<LeaveRecordUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<LeaveRecord>(
      id,
      columnValues: columnValues(LeaveRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LeaveRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<LeaveRecord>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<LeaveRecordUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<LeaveRecordTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LeaveRecordTable>? orderBy,
    _i1.OrderByListBuilder<LeaveRecordTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<LeaveRecord>(
      columnValues: columnValues(LeaveRecord.t.updateTable),
      where: where(LeaveRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LeaveRecord.t),
      orderByList: orderByList?.call(LeaveRecord.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [LeaveRecord]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<LeaveRecord>> delete(
    _i1.DatabaseSession session,
    List<LeaveRecord> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<LeaveRecord>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [LeaveRecord].
  Future<LeaveRecord> deleteRow(
    _i1.DatabaseSession session,
    LeaveRecord row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LeaveRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<LeaveRecord>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LeaveRecordTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<LeaveRecord>(
      where: where(LeaveRecord.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<LeaveRecordTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<LeaveRecord>(
      where: where?.call(LeaveRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LeaveRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<LeaveRecordTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LeaveRecord>(
      where: where(LeaveRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
