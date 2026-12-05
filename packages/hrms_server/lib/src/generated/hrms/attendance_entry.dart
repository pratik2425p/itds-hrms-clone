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

abstract class AttendanceEntry
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  AttendanceEntry._({
    this.id,
    required this.employeeCode,
    required this.date,
    this.inTime,
    this.outTime,
    this.workingHours,
    this.deviationHours,
    required this.status,
    this.shiftTime,
    this.lateMark,
    required this.timestamp,
  });

  factory AttendanceEntry({
    int? id,
    required String employeeCode,
    required String date,
    String? inTime,
    String? outTime,
    String? workingHours,
    String? deviationHours,
    required String status,
    String? shiftTime,
    String? lateMark,
    required DateTime timestamp,
  }) = _AttendanceEntryImpl;

  factory AttendanceEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return AttendanceEntry(
      id: jsonSerialization['id'] as int?,
      employeeCode: jsonSerialization['employeeCode'] as String,
      date: jsonSerialization['date'] as String,
      inTime: jsonSerialization['inTime'] as String?,
      outTime: jsonSerialization['outTime'] as String?,
      workingHours: jsonSerialization['workingHours'] as String?,
      deviationHours: jsonSerialization['deviationHours'] as String?,
      status: jsonSerialization['status'] as String,
      shiftTime: jsonSerialization['shiftTime'] as String?,
      lateMark: jsonSerialization['lateMark'] as String?,
      timestamp: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  static final t = AttendanceEntryTable();

  static const db = AttendanceEntryRepository._();

  @override
  int? id;

  String employeeCode;

  String date;

  String? inTime;

  String? outTime;

  String? workingHours;

  String? deviationHours;

  String status;

  String? shiftTime;

  String? lateMark;

  DateTime timestamp;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [AttendanceEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AttendanceEntry copyWith({
    int? id,
    String? employeeCode,
    String? date,
    String? inTime,
    String? outTime,
    String? workingHours,
    String? deviationHours,
    String? status,
    String? shiftTime,
    String? lateMark,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AttendanceEntry',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'date': date,
      if (inTime != null) 'inTime': inTime,
      if (outTime != null) 'outTime': outTime,
      if (workingHours != null) 'workingHours': workingHours,
      if (deviationHours != null) 'deviationHours': deviationHours,
      'status': status,
      if (shiftTime != null) 'shiftTime': shiftTime,
      if (lateMark != null) 'lateMark': lateMark,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AttendanceEntry',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'date': date,
      if (inTime != null) 'inTime': inTime,
      if (outTime != null) 'outTime': outTime,
      if (workingHours != null) 'workingHours': workingHours,
      if (deviationHours != null) 'deviationHours': deviationHours,
      'status': status,
      if (shiftTime != null) 'shiftTime': shiftTime,
      if (lateMark != null) 'lateMark': lateMark,
      'timestamp': timestamp.toJson(),
    };
  }

  static AttendanceEntryInclude include() {
    return AttendanceEntryInclude._();
  }

  static AttendanceEntryIncludeList includeList({
    _i1.WhereExpressionBuilder<AttendanceEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AttendanceEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AttendanceEntryTable>? orderByList,
    AttendanceEntryInclude? include,
  }) {
    return AttendanceEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AttendanceEntry.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(AttendanceEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AttendanceEntryImpl extends AttendanceEntry {
  _AttendanceEntryImpl({
    int? id,
    required String employeeCode,
    required String date,
    String? inTime,
    String? outTime,
    String? workingHours,
    String? deviationHours,
    required String status,
    String? shiftTime,
    String? lateMark,
    required DateTime timestamp,
  }) : super._(
         id: id,
         employeeCode: employeeCode,
         date: date,
         inTime: inTime,
         outTime: outTime,
         workingHours: workingHours,
         deviationHours: deviationHours,
         status: status,
         shiftTime: shiftTime,
         lateMark: lateMark,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [AttendanceEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AttendanceEntry copyWith({
    Object? id = _Undefined,
    String? employeeCode,
    String? date,
    Object? inTime = _Undefined,
    Object? outTime = _Undefined,
    Object? workingHours = _Undefined,
    Object? deviationHours = _Undefined,
    String? status,
    Object? shiftTime = _Undefined,
    Object? lateMark = _Undefined,
    DateTime? timestamp,
  }) {
    return AttendanceEntry(
      id: id is int? ? id : this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      date: date ?? this.date,
      inTime: inTime is String? ? inTime : this.inTime,
      outTime: outTime is String? ? outTime : this.outTime,
      workingHours: workingHours is String? ? workingHours : this.workingHours,
      deviationHours: deviationHours is String?
          ? deviationHours
          : this.deviationHours,
      status: status ?? this.status,
      shiftTime: shiftTime is String? ? shiftTime : this.shiftTime,
      lateMark: lateMark is String? ? lateMark : this.lateMark,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

class AttendanceEntryUpdateTable extends _i1.UpdateTable<AttendanceEntryTable> {
  AttendanceEntryUpdateTable(super.table);

  _i1.ColumnValue<String, String> employeeCode(String value) => _i1.ColumnValue(
    table.employeeCode,
    value,
  );

  _i1.ColumnValue<String, String> date(String value) => _i1.ColumnValue(
    table.date,
    value,
  );

  _i1.ColumnValue<String, String> inTime(String? value) => _i1.ColumnValue(
    table.inTime,
    value,
  );

  _i1.ColumnValue<String, String> outTime(String? value) => _i1.ColumnValue(
    table.outTime,
    value,
  );

  _i1.ColumnValue<String, String> workingHours(String? value) =>
      _i1.ColumnValue(
        table.workingHours,
        value,
      );

  _i1.ColumnValue<String, String> deviationHours(String? value) =>
      _i1.ColumnValue(
        table.deviationHours,
        value,
      );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<String, String> shiftTime(String? value) => _i1.ColumnValue(
    table.shiftTime,
    value,
  );

  _i1.ColumnValue<String, String> lateMark(String? value) => _i1.ColumnValue(
    table.lateMark,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> timestamp(DateTime value) =>
      _i1.ColumnValue(
        table.timestamp,
        value,
      );
}

class AttendanceEntryTable extends _i1.Table<int?> {
  AttendanceEntryTable({super.tableRelation})
    : super(tableName: 'attendance_entry') {
    updateTable = AttendanceEntryUpdateTable(this);
    employeeCode = _i1.ColumnString(
      'employeeCode',
      this,
    );
    date = _i1.ColumnString(
      'date',
      this,
    );
    inTime = _i1.ColumnString(
      'inTime',
      this,
    );
    outTime = _i1.ColumnString(
      'outTime',
      this,
    );
    workingHours = _i1.ColumnString(
      'workingHours',
      this,
    );
    deviationHours = _i1.ColumnString(
      'deviationHours',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    shiftTime = _i1.ColumnString(
      'shiftTime',
      this,
    );
    lateMark = _i1.ColumnString(
      'lateMark',
      this,
    );
    timestamp = _i1.ColumnDateTime(
      'timestamp',
      this,
    );
  }

  late final AttendanceEntryUpdateTable updateTable;

  late final _i1.ColumnString employeeCode;

  late final _i1.ColumnString date;

  late final _i1.ColumnString inTime;

  late final _i1.ColumnString outTime;

  late final _i1.ColumnString workingHours;

  late final _i1.ColumnString deviationHours;

  late final _i1.ColumnString status;

  late final _i1.ColumnString shiftTime;

  late final _i1.ColumnString lateMark;

  late final _i1.ColumnDateTime timestamp;

  @override
  List<_i1.Column> get columns => [
    id,
    employeeCode,
    date,
    inTime,
    outTime,
    workingHours,
    deviationHours,
    status,
    shiftTime,
    lateMark,
    timestamp,
  ];
}

class AttendanceEntryInclude extends _i1.IncludeObject {
  AttendanceEntryInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => AttendanceEntry.t;
}

class AttendanceEntryIncludeList extends _i1.IncludeList {
  AttendanceEntryIncludeList._({
    _i1.WhereExpressionBuilder<AttendanceEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AttendanceEntry.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => AttendanceEntry.t;
}

class AttendanceEntryRepository {
  const AttendanceEntryRepository._();

  /// Returns a list of [AttendanceEntry]s matching the given query parameters.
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
  Future<List<AttendanceEntry>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AttendanceEntryTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AttendanceEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AttendanceEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AttendanceEntry>(
      where: where?.call(AttendanceEntry.t),
      orderBy: orderBy?.call(AttendanceEntry.t),
      orderByList: orderByList?.call(AttendanceEntry.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AttendanceEntry] matching the given query parameters.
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
  Future<AttendanceEntry?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AttendanceEntryTable>? where,
    int? offset,
    _i1.OrderByBuilder<AttendanceEntryTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AttendanceEntryTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AttendanceEntry>(
      where: where?.call(AttendanceEntry.t),
      orderBy: orderBy?.call(AttendanceEntry.t),
      orderByList: orderByList?.call(AttendanceEntry.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AttendanceEntry] by its [id] or null if no such row exists.
  Future<AttendanceEntry?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AttendanceEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AttendanceEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [AttendanceEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<AttendanceEntry>> insert(
    _i1.DatabaseSession session,
    List<AttendanceEntry> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<AttendanceEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [AttendanceEntry] and returns the inserted row.
  ///
  /// The returned [AttendanceEntry] will have its `id` field set.
  Future<AttendanceEntry> insertRow(
    _i1.DatabaseSession session,
    AttendanceEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<AttendanceEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [AttendanceEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<AttendanceEntry>> update(
    _i1.DatabaseSession session,
    List<AttendanceEntry> rows, {
    _i1.ColumnSelections<AttendanceEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<AttendanceEntry>(
      rows,
      columns: columns?.call(AttendanceEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AttendanceEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AttendanceEntry> updateRow(
    _i1.DatabaseSession session,
    AttendanceEntry row, {
    _i1.ColumnSelections<AttendanceEntryTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<AttendanceEntry>(
      row,
      columns: columns?.call(AttendanceEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AttendanceEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AttendanceEntry?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<AttendanceEntryUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<AttendanceEntry>(
      id,
      columnValues: columnValues(AttendanceEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AttendanceEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<AttendanceEntry>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<AttendanceEntryUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<AttendanceEntryTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AttendanceEntryTable>? orderBy,
    _i1.OrderByListBuilder<AttendanceEntryTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<AttendanceEntry>(
      columnValues: columnValues(AttendanceEntry.t.updateTable),
      where: where(AttendanceEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AttendanceEntry.t),
      orderByList: orderByList?.call(AttendanceEntry.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [AttendanceEntry]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<AttendanceEntry>> delete(
    _i1.DatabaseSession session,
    List<AttendanceEntry> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<AttendanceEntry>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [AttendanceEntry].
  Future<AttendanceEntry> deleteRow(
    _i1.DatabaseSession session,
    AttendanceEntry row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AttendanceEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<AttendanceEntry>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AttendanceEntryTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<AttendanceEntry>(
      where: where(AttendanceEntry.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AttendanceEntryTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<AttendanceEntry>(
      where: where?.call(AttendanceEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AttendanceEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AttendanceEntryTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AttendanceEntry>(
      where: where(AttendanceEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
