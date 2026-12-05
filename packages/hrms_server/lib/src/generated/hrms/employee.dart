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

abstract class EmployeeRecord
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  EmployeeRecord._({
    this.id,
    required this.code,
    required this.name,
    required this.initials,
    required this.role,
    required this.department,
    required this.email,
    required this.position,
    this.mobile,
    this.joinedOn,
    this.branchLocation,
    this.gender,
    this.maritalStatus,
    this.bloodGroup,
  });

  factory EmployeeRecord({
    int? id,
    required String code,
    required String name,
    required String initials,
    required String role,
    required String department,
    required String email,
    required String position,
    String? mobile,
    String? joinedOn,
    String? branchLocation,
    String? gender,
    String? maritalStatus,
    String? bloodGroup,
  }) = _EmployeeRecordImpl;

  factory EmployeeRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return EmployeeRecord(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      initials: jsonSerialization['initials'] as String,
      role: jsonSerialization['role'] as String,
      department: jsonSerialization['department'] as String,
      email: jsonSerialization['email'] as String,
      position: jsonSerialization['position'] as String,
      mobile: jsonSerialization['mobile'] as String?,
      joinedOn: jsonSerialization['joinedOn'] as String?,
      branchLocation: jsonSerialization['branchLocation'] as String?,
      gender: jsonSerialization['gender'] as String?,
      maritalStatus: jsonSerialization['maritalStatus'] as String?,
      bloodGroup: jsonSerialization['bloodGroup'] as String?,
    );
  }

  static final t = EmployeeRecordTable();

  static const db = EmployeeRecordRepository._();

  @override
  int? id;

  String code;

  String name;

  String initials;

  String role;

  String department;

  String email;

  String position;

  String? mobile;

  String? joinedOn;

  String? branchLocation;

  String? gender;

  String? maritalStatus;

  String? bloodGroup;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [EmployeeRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  EmployeeRecord copyWith({
    int? id,
    String? code,
    String? name,
    String? initials,
    String? role,
    String? department,
    String? email,
    String? position,
    String? mobile,
    String? joinedOn,
    String? branchLocation,
    String? gender,
    String? maritalStatus,
    String? bloodGroup,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EmployeeRecord',
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'initials': initials,
      'role': role,
      'department': department,
      'email': email,
      'position': position,
      if (mobile != null) 'mobile': mobile,
      if (joinedOn != null) 'joinedOn': joinedOn,
      if (branchLocation != null) 'branchLocation': branchLocation,
      if (gender != null) 'gender': gender,
      if (maritalStatus != null) 'maritalStatus': maritalStatus,
      if (bloodGroup != null) 'bloodGroup': bloodGroup,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EmployeeRecord',
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'initials': initials,
      'role': role,
      'department': department,
      'email': email,
      'position': position,
      if (mobile != null) 'mobile': mobile,
      if (joinedOn != null) 'joinedOn': joinedOn,
      if (branchLocation != null) 'branchLocation': branchLocation,
      if (gender != null) 'gender': gender,
      if (maritalStatus != null) 'maritalStatus': maritalStatus,
      if (bloodGroup != null) 'bloodGroup': bloodGroup,
    };
  }

  static EmployeeRecordInclude include() {
    return EmployeeRecordInclude._();
  }

  static EmployeeRecordIncludeList includeList({
    _i1.WhereExpressionBuilder<EmployeeRecordTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<EmployeeRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<EmployeeRecordTable>? orderByList,
    EmployeeRecordInclude? include,
  }) {
    return EmployeeRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EmployeeRecord.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(EmployeeRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EmployeeRecordImpl extends EmployeeRecord {
  _EmployeeRecordImpl({
    int? id,
    required String code,
    required String name,
    required String initials,
    required String role,
    required String department,
    required String email,
    required String position,
    String? mobile,
    String? joinedOn,
    String? branchLocation,
    String? gender,
    String? maritalStatus,
    String? bloodGroup,
  }) : super._(
         id: id,
         code: code,
         name: name,
         initials: initials,
         role: role,
         department: department,
         email: email,
         position: position,
         mobile: mobile,
         joinedOn: joinedOn,
         branchLocation: branchLocation,
         gender: gender,
         maritalStatus: maritalStatus,
         bloodGroup: bloodGroup,
       );

  /// Returns a shallow copy of this [EmployeeRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  EmployeeRecord copyWith({
    Object? id = _Undefined,
    String? code,
    String? name,
    String? initials,
    String? role,
    String? department,
    String? email,
    String? position,
    Object? mobile = _Undefined,
    Object? joinedOn = _Undefined,
    Object? branchLocation = _Undefined,
    Object? gender = _Undefined,
    Object? maritalStatus = _Undefined,
    Object? bloodGroup = _Undefined,
  }) {
    return EmployeeRecord(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      role: role ?? this.role,
      department: department ?? this.department,
      email: email ?? this.email,
      position: position ?? this.position,
      mobile: mobile is String? ? mobile : this.mobile,
      joinedOn: joinedOn is String? ? joinedOn : this.joinedOn,
      branchLocation: branchLocation is String?
          ? branchLocation
          : this.branchLocation,
      gender: gender is String? ? gender : this.gender,
      maritalStatus: maritalStatus is String?
          ? maritalStatus
          : this.maritalStatus,
      bloodGroup: bloodGroup is String? ? bloodGroup : this.bloodGroup,
    );
  }
}

class EmployeeRecordUpdateTable extends _i1.UpdateTable<EmployeeRecordTable> {
  EmployeeRecordUpdateTable(super.table);

  _i1.ColumnValue<String, String> code(String value) => _i1.ColumnValue(
    table.code,
    value,
  );

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> initials(String value) => _i1.ColumnValue(
    table.initials,
    value,
  );

  _i1.ColumnValue<String, String> role(String value) => _i1.ColumnValue(
    table.role,
    value,
  );

  _i1.ColumnValue<String, String> department(String value) => _i1.ColumnValue(
    table.department,
    value,
  );

  _i1.ColumnValue<String, String> email(String value) => _i1.ColumnValue(
    table.email,
    value,
  );

  _i1.ColumnValue<String, String> position(String value) => _i1.ColumnValue(
    table.position,
    value,
  );

  _i1.ColumnValue<String, String> mobile(String? value) => _i1.ColumnValue(
    table.mobile,
    value,
  );

  _i1.ColumnValue<String, String> joinedOn(String? value) => _i1.ColumnValue(
    table.joinedOn,
    value,
  );

  _i1.ColumnValue<String, String> branchLocation(String? value) =>
      _i1.ColumnValue(
        table.branchLocation,
        value,
      );

  _i1.ColumnValue<String, String> gender(String? value) => _i1.ColumnValue(
    table.gender,
    value,
  );

  _i1.ColumnValue<String, String> maritalStatus(String? value) =>
      _i1.ColumnValue(
        table.maritalStatus,
        value,
      );

  _i1.ColumnValue<String, String> bloodGroup(String? value) => _i1.ColumnValue(
    table.bloodGroup,
    value,
  );
}

class EmployeeRecordTable extends _i1.Table<int?> {
  EmployeeRecordTable({super.tableRelation})
    : super(tableName: 'employee_record') {
    updateTable = EmployeeRecordUpdateTable(this);
    code = _i1.ColumnString(
      'code',
      this,
    );
    name = _i1.ColumnString(
      'name',
      this,
    );
    initials = _i1.ColumnString(
      'initials',
      this,
    );
    role = _i1.ColumnString(
      'role',
      this,
    );
    department = _i1.ColumnString(
      'department',
      this,
    );
    email = _i1.ColumnString(
      'email',
      this,
    );
    position = _i1.ColumnString(
      'position',
      this,
    );
    mobile = _i1.ColumnString(
      'mobile',
      this,
    );
    joinedOn = _i1.ColumnString(
      'joinedOn',
      this,
    );
    branchLocation = _i1.ColumnString(
      'branchLocation',
      this,
    );
    gender = _i1.ColumnString(
      'gender',
      this,
    );
    maritalStatus = _i1.ColumnString(
      'maritalStatus',
      this,
    );
    bloodGroup = _i1.ColumnString(
      'bloodGroup',
      this,
    );
  }

  late final EmployeeRecordUpdateTable updateTable;

  late final _i1.ColumnString code;

  late final _i1.ColumnString name;

  late final _i1.ColumnString initials;

  late final _i1.ColumnString role;

  late final _i1.ColumnString department;

  late final _i1.ColumnString email;

  late final _i1.ColumnString position;

  late final _i1.ColumnString mobile;

  late final _i1.ColumnString joinedOn;

  late final _i1.ColumnString branchLocation;

  late final _i1.ColumnString gender;

  late final _i1.ColumnString maritalStatus;

  late final _i1.ColumnString bloodGroup;

  @override
  List<_i1.Column> get columns => [
    id,
    code,
    name,
    initials,
    role,
    department,
    email,
    position,
    mobile,
    joinedOn,
    branchLocation,
    gender,
    maritalStatus,
    bloodGroup,
  ];
}

class EmployeeRecordInclude extends _i1.IncludeObject {
  EmployeeRecordInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => EmployeeRecord.t;
}

class EmployeeRecordIncludeList extends _i1.IncludeList {
  EmployeeRecordIncludeList._({
    _i1.WhereExpressionBuilder<EmployeeRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(EmployeeRecord.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => EmployeeRecord.t;
}

class EmployeeRecordRepository {
  const EmployeeRecordRepository._();

  /// Returns a list of [EmployeeRecord]s matching the given query parameters.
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
  Future<List<EmployeeRecord>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<EmployeeRecordTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<EmployeeRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<EmployeeRecordTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<EmployeeRecord>(
      where: where?.call(EmployeeRecord.t),
      orderBy: orderBy?.call(EmployeeRecord.t),
      orderByList: orderByList?.call(EmployeeRecord.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [EmployeeRecord] matching the given query parameters.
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
  Future<EmployeeRecord?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<EmployeeRecordTable>? where,
    int? offset,
    _i1.OrderByBuilder<EmployeeRecordTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<EmployeeRecordTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<EmployeeRecord>(
      where: where?.call(EmployeeRecord.t),
      orderBy: orderBy?.call(EmployeeRecord.t),
      orderByList: orderByList?.call(EmployeeRecord.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [EmployeeRecord] by its [id] or null if no such row exists.
  Future<EmployeeRecord?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<EmployeeRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [EmployeeRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [EmployeeRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<EmployeeRecord>> insert(
    _i1.DatabaseSession session,
    List<EmployeeRecord> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<EmployeeRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [EmployeeRecord] and returns the inserted row.
  ///
  /// The returned [EmployeeRecord] will have its `id` field set.
  Future<EmployeeRecord> insertRow(
    _i1.DatabaseSession session,
    EmployeeRecord row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<EmployeeRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [EmployeeRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<EmployeeRecord>> update(
    _i1.DatabaseSession session,
    List<EmployeeRecord> rows, {
    _i1.ColumnSelections<EmployeeRecordTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<EmployeeRecord>(
      rows,
      columns: columns?.call(EmployeeRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EmployeeRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<EmployeeRecord> updateRow(
    _i1.DatabaseSession session,
    EmployeeRecord row, {
    _i1.ColumnSelections<EmployeeRecordTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<EmployeeRecord>(
      row,
      columns: columns?.call(EmployeeRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EmployeeRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<EmployeeRecord?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<EmployeeRecordUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<EmployeeRecord>(
      id,
      columnValues: columnValues(EmployeeRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [EmployeeRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<EmployeeRecord>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<EmployeeRecordUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<EmployeeRecordTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<EmployeeRecordTable>? orderBy,
    _i1.OrderByListBuilder<EmployeeRecordTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<EmployeeRecord>(
      columnValues: columnValues(EmployeeRecord.t.updateTable),
      where: where(EmployeeRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EmployeeRecord.t),
      orderByList: orderByList?.call(EmployeeRecord.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [EmployeeRecord]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<EmployeeRecord>> delete(
    _i1.DatabaseSession session,
    List<EmployeeRecord> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<EmployeeRecord>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [EmployeeRecord].
  Future<EmployeeRecord> deleteRow(
    _i1.DatabaseSession session,
    EmployeeRecord row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<EmployeeRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<EmployeeRecord>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<EmployeeRecordTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<EmployeeRecord>(
      where: where(EmployeeRecord.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<EmployeeRecordTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<EmployeeRecord>(
      where: where?.call(EmployeeRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [EmployeeRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<EmployeeRecordTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<EmployeeRecord>(
      where: where(EmployeeRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
