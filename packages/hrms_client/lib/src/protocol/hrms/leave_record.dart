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

abstract class LeaveRecord implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String employeeCode;

  String category;

  String startDate;

  String endDate;

  double totalDays;

  String? reason;

  String status;

  DateTime appliedAt;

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
