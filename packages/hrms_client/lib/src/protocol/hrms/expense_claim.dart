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
import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class ExpenseClaim implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
