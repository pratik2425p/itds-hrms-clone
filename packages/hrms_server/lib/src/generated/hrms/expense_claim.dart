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

abstract class ExpenseClaim
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ExpenseClaim._({
    this.id,
    required this.employeeCode,
    required this.employeeName,
    required this.title,
    required this.category,
    required this.amount,
    required this.expenseDate,
    this.notes,
    required this.status,
    this.reviewedBy,
    required this.createdAt,
  });

  factory ExpenseClaim({
    int? id,
    required String employeeCode,
    required String employeeName,
    required String title,
    required String category,
    required double amount,
    required DateTime expenseDate,
    String? notes,
    required String status,
    String? reviewedBy,
    required DateTime createdAt,
  }) = _ExpenseClaimImpl;

  factory ExpenseClaim.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExpenseClaim(
      id: jsonSerialization['id'] as int?,
      employeeCode: jsonSerialization['employeeCode'] as String,
      employeeName: jsonSerialization['employeeName'] as String,
      title: jsonSerialization['title'] as String,
      category: jsonSerialization['category'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      expenseDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['expenseDate'],
      ),
      notes: jsonSerialization['notes'] as String?,
      status: jsonSerialization['status'] as String,
      reviewedBy: jsonSerialization['reviewedBy'] as String?,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = ExpenseClaimTable();

  static const db = ExpenseClaimRepository._();

  @override
  int? id;

  String employeeCode;

  String employeeName;

  String title;

  String category;

  double amount;

  DateTime expenseDate;

  String? notes;

  String status;

  String? reviewedBy;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ExpenseClaim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ExpenseClaim copyWith({
    int? id,
    String? employeeCode,
    String? employeeName,
    String? title,
    String? category,
    double? amount,
    DateTime? expenseDate,
    String? notes,
    String? status,
    String? reviewedBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExpenseClaim',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'title': title,
      'category': category,
      'amount': amount,
      'expenseDate': expenseDate.toJson(),
      if (notes != null) 'notes': notes,
      'status': status,
      if (reviewedBy != null) 'reviewedBy': reviewedBy,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExpenseClaim',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'title': title,
      'category': category,
      'amount': amount,
      'expenseDate': expenseDate.toJson(),
      if (notes != null) 'notes': notes,
      'status': status,
      if (reviewedBy != null) 'reviewedBy': reviewedBy,
      'createdAt': createdAt.toJson(),
    };
  }

  static ExpenseClaimInclude include() {
    return ExpenseClaimInclude._();
  }

  static ExpenseClaimIncludeList includeList({
    _i1.WhereExpressionBuilder<ExpenseClaimTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ExpenseClaimTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ExpenseClaimTable>? orderByList,
    ExpenseClaimInclude? include,
  }) {
    return ExpenseClaimIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseClaim.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ExpenseClaim.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseClaimImpl extends ExpenseClaim {
  _ExpenseClaimImpl({
    int? id,
    required String employeeCode,
    required String employeeName,
    required String title,
    required String category,
    required double amount,
    required DateTime expenseDate,
    String? notes,
    required String status,
    String? reviewedBy,
    required DateTime createdAt,
  }) : super._(
         id: id,
         employeeCode: employeeCode,
         employeeName: employeeName,
         title: title,
         category: category,
         amount: amount,
         expenseDate: expenseDate,
         notes: notes,
         status: status,
         reviewedBy: reviewedBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ExpenseClaim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ExpenseClaim copyWith({
    Object? id = _Undefined,
    String? employeeCode,
    String? employeeName,
    String? title,
    String? category,
    double? amount,
    DateTime? expenseDate,
    Object? notes = _Undefined,
    String? status,
    Object? reviewedBy = _Undefined,
    DateTime? createdAt,
  }) {
    return ExpenseClaim(
      id: id is int? ? id : this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      employeeName: employeeName ?? this.employeeName,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes is String? ? notes : this.notes,
      status: status ?? this.status,
      reviewedBy: reviewedBy is String? ? reviewedBy : this.reviewedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ExpenseClaimUpdateTable extends _i1.UpdateTable<ExpenseClaimTable> {
  ExpenseClaimUpdateTable(super.table);

  _i1.ColumnValue<String, String> employeeCode(String value) => _i1.ColumnValue(
    table.employeeCode,
    value,
  );

  _i1.ColumnValue<String, String> employeeName(String value) => _i1.ColumnValue(
    table.employeeName,
    value,
  );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<String, String> category(String value) => _i1.ColumnValue(
    table.category,
    value,
  );

  _i1.ColumnValue<double, double> amount(double value) => _i1.ColumnValue(
    table.amount,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> expenseDate(DateTime value) =>
      _i1.ColumnValue(
        table.expenseDate,
        value,
      );

  _i1.ColumnValue<String, String> notes(String? value) => _i1.ColumnValue(
    table.notes,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<String, String> reviewedBy(String? value) => _i1.ColumnValue(
    table.reviewedBy,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class ExpenseClaimTable extends _i1.Table<int?> {
  ExpenseClaimTable({super.tableRelation}) : super(tableName: 'expense_claim') {
    updateTable = ExpenseClaimUpdateTable(this);
    employeeCode = _i1.ColumnString(
      'employeeCode',
      this,
    );
    employeeName = _i1.ColumnString(
      'employeeName',
      this,
    );
    title = _i1.ColumnString(
      'title',
      this,
    );
    category = _i1.ColumnString(
      'category',
      this,
    );
    amount = _i1.ColumnDouble(
      'amount',
      this,
    );
    expenseDate = _i1.ColumnDateTime(
      'expenseDate',
      this,
    );
    notes = _i1.ColumnString(
      'notes',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    reviewedBy = _i1.ColumnString(
      'reviewedBy',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final ExpenseClaimUpdateTable updateTable;

  late final _i1.ColumnString employeeCode;

  late final _i1.ColumnString employeeName;

  late final _i1.ColumnString title;

  late final _i1.ColumnString category;

  late final _i1.ColumnDouble amount;

  late final _i1.ColumnDateTime expenseDate;

  late final _i1.ColumnString notes;

  late final _i1.ColumnString status;

  late final _i1.ColumnString reviewedBy;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    employeeCode,
    employeeName,
    title,
    category,
    amount,
    expenseDate,
    notes,
    status,
    reviewedBy,
    createdAt,
  ];
}

class ExpenseClaimInclude extends _i1.IncludeObject {
  ExpenseClaimInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => ExpenseClaim.t;
}

class ExpenseClaimIncludeList extends _i1.IncludeList {
  ExpenseClaimIncludeList._({
    _i1.WhereExpressionBuilder<ExpenseClaimTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExpenseClaim.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ExpenseClaim.t;
}

class ExpenseClaimRepository {
  const ExpenseClaimRepository._();

  /// Returns a list of [ExpenseClaim]s matching the given query parameters.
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
  Future<List<ExpenseClaim>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ExpenseClaimTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ExpenseClaimTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ExpenseClaimTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExpenseClaim>(
      where: where?.call(ExpenseClaim.t),
      orderBy: orderBy?.call(ExpenseClaim.t),
      orderByList: orderByList?.call(ExpenseClaim.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [ExpenseClaim] matching the given query parameters.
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
  Future<ExpenseClaim?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ExpenseClaimTable>? where,
    int? offset,
    _i1.OrderByBuilder<ExpenseClaimTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ExpenseClaimTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExpenseClaim>(
      where: where?.call(ExpenseClaim.t),
      orderBy: orderBy?.call(ExpenseClaim.t),
      orderByList: orderByList?.call(ExpenseClaim.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExpenseClaim] by its [id] or null if no such row exists.
  Future<ExpenseClaim?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExpenseClaim>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExpenseClaim]s in the list and returns the inserted rows.
  ///
  /// The returned [ExpenseClaim]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<ExpenseClaim>> insert(
    _i1.DatabaseSession session,
    List<ExpenseClaim> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<ExpenseClaim>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [ExpenseClaim] and returns the inserted row.
  ///
  /// The returned [ExpenseClaim] will have its `id` field set.
  Future<ExpenseClaim> insertRow(
    _i1.DatabaseSession session,
    ExpenseClaim row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExpenseClaim>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseClaim]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ExpenseClaim>> update(
    _i1.DatabaseSession session,
    List<ExpenseClaim> rows, {
    _i1.ColumnSelections<ExpenseClaimTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ExpenseClaim>(
      rows,
      columns: columns?.call(ExpenseClaim.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExpenseClaim]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExpenseClaim> updateRow(
    _i1.DatabaseSession session,
    ExpenseClaim row, {
    _i1.ColumnSelections<ExpenseClaimTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExpenseClaim>(
      row,
      columns: columns?.call(ExpenseClaim.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExpenseClaim] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExpenseClaim?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<ExpenseClaimUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ExpenseClaim>(
      id,
      columnValues: columnValues(ExpenseClaim.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExpenseClaim]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ExpenseClaim>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<ExpenseClaimUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ExpenseClaimTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ExpenseClaimTable>? orderBy,
    _i1.OrderByListBuilder<ExpenseClaimTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ExpenseClaim>(
      columnValues: columnValues(ExpenseClaim.t.updateTable),
      where: where(ExpenseClaim.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExpenseClaim.t),
      orderByList: orderByList?.call(ExpenseClaim.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ExpenseClaim]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ExpenseClaim>> delete(
    _i1.DatabaseSession session,
    List<ExpenseClaim> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ExpenseClaim>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ExpenseClaim].
  Future<ExpenseClaim> deleteRow(
    _i1.DatabaseSession session,
    ExpenseClaim row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExpenseClaim>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ExpenseClaim>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<ExpenseClaimTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ExpenseClaim>(
      where: where(ExpenseClaim.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<ExpenseClaimTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ExpenseClaim>(
      where: where?.call(ExpenseClaim.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExpenseClaim] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<ExpenseClaimTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExpenseClaim>(
      where: where(ExpenseClaim.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
