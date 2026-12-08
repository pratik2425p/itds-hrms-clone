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

abstract class OnboardingTask
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  OnboardingTask._({
    this.id,
    required this.employeeCode,
    required this.employeeName,
    required this.flowType,
    required this.taskTitle,
    this.assignedTo,
    required this.isCompleted,
    this.completedAt,
    required this.createdAt,
  });

  factory OnboardingTask({
    int? id,
    required String employeeCode,
    required String employeeName,
    required String flowType,
    required String taskTitle,
    String? assignedTo,
    required bool isCompleted,
    DateTime? completedAt,
    required DateTime createdAt,
  }) = _OnboardingTaskImpl;

  factory OnboardingTask.fromJson(Map<String, dynamic> jsonSerialization) {
    return OnboardingTask(
      id: jsonSerialization['id'] as int?,
      employeeCode: jsonSerialization['employeeCode'] as String,
      employeeName: jsonSerialization['employeeName'] as String,
      flowType: jsonSerialization['flowType'] as String,
      taskTitle: jsonSerialization['taskTitle'] as String,
      assignedTo: jsonSerialization['assignedTo'] as String?,
      isCompleted: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isCompleted'],
      ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = OnboardingTaskTable();

  static const db = OnboardingTaskRepository._();

  @override
  int? id;

  String employeeCode;

  String employeeName;

  String flowType;

  String taskTitle;

  String? assignedTo;

  bool isCompleted;

  DateTime? completedAt;

  DateTime createdAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [OnboardingTask]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  OnboardingTask copyWith({
    int? id,
    String? employeeCode,
    String? employeeName,
    String? flowType,
    String? taskTitle,
    String? assignedTo,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OnboardingTask',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'flowType': flowType,
      'taskTitle': taskTitle,
      if (assignedTo != null) 'assignedTo': assignedTo,
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OnboardingTask',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'flowType': flowType,
      'taskTitle': taskTitle,
      if (assignedTo != null) 'assignedTo': assignedTo,
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  static OnboardingTaskInclude include() {
    return OnboardingTaskInclude._();
  }

  static OnboardingTaskIncludeList includeList({
    _i1.WhereExpressionBuilder<OnboardingTaskTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<OnboardingTaskTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<OnboardingTaskTable>? orderByList,
    OnboardingTaskInclude? include,
  }) {
    return OnboardingTaskIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OnboardingTask.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(OnboardingTask.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OnboardingTaskImpl extends OnboardingTask {
  _OnboardingTaskImpl({
    int? id,
    required String employeeCode,
    required String employeeName,
    required String flowType,
    required String taskTitle,
    String? assignedTo,
    required bool isCompleted,
    DateTime? completedAt,
    required DateTime createdAt,
  }) : super._(
         id: id,
         employeeCode: employeeCode,
         employeeName: employeeName,
         flowType: flowType,
         taskTitle: taskTitle,
         assignedTo: assignedTo,
         isCompleted: isCompleted,
         completedAt: completedAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [OnboardingTask]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  OnboardingTask copyWith({
    Object? id = _Undefined,
    String? employeeCode,
    String? employeeName,
    String? flowType,
    String? taskTitle,
    Object? assignedTo = _Undefined,
    bool? isCompleted,
    Object? completedAt = _Undefined,
    DateTime? createdAt,
  }) {
    return OnboardingTask(
      id: id is int? ? id : this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      employeeName: employeeName ?? this.employeeName,
      flowType: flowType ?? this.flowType,
      taskTitle: taskTitle ?? this.taskTitle,
      assignedTo: assignedTo is String? ? assignedTo : this.assignedTo,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt is DateTime? ? completedAt : this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class OnboardingTaskUpdateTable extends _i1.UpdateTable<OnboardingTaskTable> {
  OnboardingTaskUpdateTable(super.table);

  _i1.ColumnValue<String, String> employeeCode(String value) => _i1.ColumnValue(
    table.employeeCode,
    value,
  );

  _i1.ColumnValue<String, String> employeeName(String value) => _i1.ColumnValue(
    table.employeeName,
    value,
  );

  _i1.ColumnValue<String, String> flowType(String value) => _i1.ColumnValue(
    table.flowType,
    value,
  );

  _i1.ColumnValue<String, String> taskTitle(String value) => _i1.ColumnValue(
    table.taskTitle,
    value,
  );

  _i1.ColumnValue<String, String> assignedTo(String? value) => _i1.ColumnValue(
    table.assignedTo,
    value,
  );

  _i1.ColumnValue<bool, bool> isCompleted(bool value) => _i1.ColumnValue(
    table.isCompleted,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> completedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.completedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );
}

class OnboardingTaskTable extends _i1.Table<int?> {
  OnboardingTaskTable({super.tableRelation})
    : super(tableName: 'onboarding_task') {
    updateTable = OnboardingTaskUpdateTable(this);
    employeeCode = _i1.ColumnString(
      'employeeCode',
      this,
    );
    employeeName = _i1.ColumnString(
      'employeeName',
      this,
    );
    flowType = _i1.ColumnString(
      'flowType',
      this,
    );
    taskTitle = _i1.ColumnString(
      'taskTitle',
      this,
    );
    assignedTo = _i1.ColumnString(
      'assignedTo',
      this,
    );
    isCompleted = _i1.ColumnBool(
      'isCompleted',
      this,
    );
    completedAt = _i1.ColumnDateTime(
      'completedAt',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final OnboardingTaskUpdateTable updateTable;

  late final _i1.ColumnString employeeCode;

  late final _i1.ColumnString employeeName;

  late final _i1.ColumnString flowType;

  late final _i1.ColumnString taskTitle;

  late final _i1.ColumnString assignedTo;

  late final _i1.ColumnBool isCompleted;

  late final _i1.ColumnDateTime completedAt;

  late final _i1.ColumnDateTime createdAt;

  @override
  List<_i1.Column> get columns => [
    id,
    employeeCode,
    employeeName,
    flowType,
    taskTitle,
    assignedTo,
    isCompleted,
    completedAt,
    createdAt,
  ];
}

class OnboardingTaskInclude extends _i1.IncludeObject {
  OnboardingTaskInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => OnboardingTask.t;
}

class OnboardingTaskIncludeList extends _i1.IncludeList {
  OnboardingTaskIncludeList._({
    _i1.WhereExpressionBuilder<OnboardingTaskTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OnboardingTask.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => OnboardingTask.t;
}

class OnboardingTaskRepository {
  const OnboardingTaskRepository._();

  /// Returns a list of [OnboardingTask]s matching the given query parameters.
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
  Future<List<OnboardingTask>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<OnboardingTaskTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<OnboardingTaskTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<OnboardingTaskTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OnboardingTask>(
      where: where?.call(OnboardingTask.t),
      orderBy: orderBy?.call(OnboardingTask.t),
      orderByList: orderByList?.call(OnboardingTask.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [OnboardingTask] matching the given query parameters.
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
  Future<OnboardingTask?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<OnboardingTaskTable>? where,
    int? offset,
    _i1.OrderByBuilder<OnboardingTaskTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<OnboardingTaskTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OnboardingTask>(
      where: where?.call(OnboardingTask.t),
      orderBy: orderBy?.call(OnboardingTask.t),
      orderByList: orderByList?.call(OnboardingTask.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OnboardingTask] by its [id] or null if no such row exists.
  Future<OnboardingTask?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OnboardingTask>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OnboardingTask]s in the list and returns the inserted rows.
  ///
  /// The returned [OnboardingTask]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<OnboardingTask>> insert(
    _i1.DatabaseSession session,
    List<OnboardingTask> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<OnboardingTask>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [OnboardingTask] and returns the inserted row.
  ///
  /// The returned [OnboardingTask] will have its `id` field set.
  Future<OnboardingTask> insertRow(
    _i1.DatabaseSession session,
    OnboardingTask row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<OnboardingTask>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [OnboardingTask]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<OnboardingTask>> update(
    _i1.DatabaseSession session,
    List<OnboardingTask> rows, {
    _i1.ColumnSelections<OnboardingTaskTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<OnboardingTask>(
      rows,
      columns: columns?.call(OnboardingTask.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OnboardingTask]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OnboardingTask> updateRow(
    _i1.DatabaseSession session,
    OnboardingTask row, {
    _i1.ColumnSelections<OnboardingTaskTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<OnboardingTask>(
      row,
      columns: columns?.call(OnboardingTask.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OnboardingTask] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OnboardingTask?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<OnboardingTaskUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<OnboardingTask>(
      id,
      columnValues: columnValues(OnboardingTask.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OnboardingTask]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<OnboardingTask>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<OnboardingTaskUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<OnboardingTaskTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<OnboardingTaskTable>? orderBy,
    _i1.OrderByListBuilder<OnboardingTaskTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<OnboardingTask>(
      columnValues: columnValues(OnboardingTask.t.updateTable),
      where: where(OnboardingTask.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OnboardingTask.t),
      orderByList: orderByList?.call(OnboardingTask.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [OnboardingTask]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<OnboardingTask>> delete(
    _i1.DatabaseSession session,
    List<OnboardingTask> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<OnboardingTask>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [OnboardingTask].
  Future<OnboardingTask> deleteRow(
    _i1.DatabaseSession session,
    OnboardingTask row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OnboardingTask>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<OnboardingTask>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<OnboardingTaskTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<OnboardingTask>(
      where: where(OnboardingTask.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<OnboardingTaskTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<OnboardingTask>(
      where: where?.call(OnboardingTask.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OnboardingTask] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<OnboardingTaskTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OnboardingTask>(
      where: where(OnboardingTask.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
