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

abstract class AttendanceEntry implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
