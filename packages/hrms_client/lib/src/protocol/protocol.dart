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
import 'hrms/attendance_entry.dart' as _i2;
import 'hrms/auth_response.dart' as _i3;
import 'hrms/employee.dart' as _i4;
import 'hrms/expense_claim.dart' as _i5;
import 'hrms/feed_entry.dart' as _i6;
import 'hrms/holiday_entry.dart' as _i7;
import 'hrms/leave_record.dart' as _i8;
import 'hrms/leave_summary.dart' as _i9;
import 'hrms/onboarding_task.dart' as _i10;
import 'hrms/user_account.dart' as _i11;
import 'package:hrms_client/src/protocol/hrms/attendance_entry.dart' as _i12;
import 'package:hrms_client/src/protocol/hrms/leave_record.dart' as _i13;
import 'package:hrms_client/src/protocol/hrms/leave_summary.dart' as _i14;
import 'package:hrms_client/src/protocol/hrms/employee.dart' as _i15;
import 'package:hrms_client/src/protocol/hrms/holiday_entry.dart' as _i16;
import 'package:hrms_client/src/protocol/hrms/feed_entry.dart' as _i17;
import 'package:hrms_client/src/protocol/hrms/expense_claim.dart' as _i18;
import 'package:hrms_client/src/protocol/hrms/onboarding_task.dart' as _i19;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i20;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i21;
export 'hrms/attendance_entry.dart';
export 'hrms/auth_response.dart';
export 'hrms/employee.dart';
export 'hrms/expense_claim.dart';
export 'hrms/feed_entry.dart';
export 'hrms/holiday_entry.dart';
export 'hrms/leave_record.dart';
export 'hrms/leave_summary.dart';
export 'hrms/onboarding_task.dart';
export 'hrms/user_account.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AttendanceEntry) {
      return _i2.AttendanceEntry.fromJson(data) as T;
    }
    if (t == _i3.AuthResponse) {
      return _i3.AuthResponse.fromJson(data) as T;
    }
    if (t == _i4.EmployeeRecord) {
      return _i4.EmployeeRecord.fromJson(data) as T;
    }
    if (t == _i5.ExpenseClaim) {
      return _i5.ExpenseClaim.fromJson(data) as T;
    }
    if (t == _i6.FeedEntry) {
      return _i6.FeedEntry.fromJson(data) as T;
    }
    if (t == _i7.HolidayEntry) {
      return _i7.HolidayEntry.fromJson(data) as T;
    }
    if (t == _i8.LeaveRecord) {
      return _i8.LeaveRecord.fromJson(data) as T;
    }
    if (t == _i9.LeaveSummary) {
      return _i9.LeaveSummary.fromJson(data) as T;
    }
    if (t == _i10.OnboardingTask) {
      return _i10.OnboardingTask.fromJson(data) as T;
    }
    if (t == _i11.UserAccount) {
      return _i11.UserAccount.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AttendanceEntry?>()) {
      return (data != null ? _i2.AttendanceEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.AuthResponse?>()) {
      return (data != null ? _i3.AuthResponse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.EmployeeRecord?>()) {
      return (data != null ? _i4.EmployeeRecord.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.ExpenseClaim?>()) {
      return (data != null ? _i5.ExpenseClaim.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.FeedEntry?>()) {
      return (data != null ? _i6.FeedEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.HolidayEntry?>()) {
      return (data != null ? _i7.HolidayEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.LeaveRecord?>()) {
      return (data != null ? _i8.LeaveRecord.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.LeaveSummary?>()) {
      return (data != null ? _i9.LeaveSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.OnboardingTask?>()) {
      return (data != null ? _i10.OnboardingTask.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.UserAccount?>()) {
      return (data != null ? _i11.UserAccount.fromJson(data) : null) as T;
    }
    if (t == List<_i12.AttendanceEntry>) {
      return (data as List)
              .map((e) => deserialize<_i12.AttendanceEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i13.LeaveRecord>) {
      return (data as List)
              .map((e) => deserialize<_i13.LeaveRecord>(e))
              .toList()
          as T;
    }
    if (t == List<_i14.LeaveSummary>) {
      return (data as List)
              .map((e) => deserialize<_i14.LeaveSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i15.EmployeeRecord>) {
      return (data as List)
              .map((e) => deserialize<_i15.EmployeeRecord>(e))
              .toList()
          as T;
    }
    if (t == List<_i16.HolidayEntry>) {
      return (data as List)
              .map((e) => deserialize<_i16.HolidayEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i17.FeedEntry>) {
      return (data as List).map((e) => deserialize<_i17.FeedEntry>(e)).toList()
          as T;
    }
    if (t == List<_i18.ExpenseClaim>) {
      return (data as List)
              .map((e) => deserialize<_i18.ExpenseClaim>(e))
              .toList()
          as T;
    }
    if (t == List<_i19.OnboardingTask>) {
      return (data as List)
              .map((e) => deserialize<_i19.OnboardingTask>(e))
              .toList()
          as T;
    }
    try {
      return _i20.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i21.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AttendanceEntry => 'AttendanceEntry',
      _i3.AuthResponse => 'AuthResponse',
      _i4.EmployeeRecord => 'EmployeeRecord',
      _i5.ExpenseClaim => 'ExpenseClaim',
      _i6.FeedEntry => 'FeedEntry',
      _i7.HolidayEntry => 'HolidayEntry',
      _i8.LeaveRecord => 'LeaveRecord',
      _i9.LeaveSummary => 'LeaveSummary',
      _i10.OnboardingTask => 'OnboardingTask',
      _i11.UserAccount => 'UserAccount',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('hrms.', '');
    }

    switch (data) {
      case _i2.AttendanceEntry():
        return 'AttendanceEntry';
      case _i3.AuthResponse():
        return 'AuthResponse';
      case _i4.EmployeeRecord():
        return 'EmployeeRecord';
      case _i5.ExpenseClaim():
        return 'ExpenseClaim';
      case _i6.FeedEntry():
        return 'FeedEntry';
      case _i7.HolidayEntry():
        return 'HolidayEntry';
      case _i8.LeaveRecord():
        return 'LeaveRecord';
      case _i9.LeaveSummary():
        return 'LeaveSummary';
      case _i10.OnboardingTask():
        return 'OnboardingTask';
      case _i11.UserAccount():
        return 'UserAccount';
    }
    className = _i20.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i21.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AttendanceEntry') {
      return deserialize<_i2.AttendanceEntry>(data['data']);
    }
    if (dataClassName == 'AuthResponse') {
      return deserialize<_i3.AuthResponse>(data['data']);
    }
    if (dataClassName == 'EmployeeRecord') {
      return deserialize<_i4.EmployeeRecord>(data['data']);
    }
    if (dataClassName == 'ExpenseClaim') {
      return deserialize<_i5.ExpenseClaim>(data['data']);
    }
    if (dataClassName == 'FeedEntry') {
      return deserialize<_i6.FeedEntry>(data['data']);
    }
    if (dataClassName == 'HolidayEntry') {
      return deserialize<_i7.HolidayEntry>(data['data']);
    }
    if (dataClassName == 'LeaveRecord') {
      return deserialize<_i8.LeaveRecord>(data['data']);
    }
    if (dataClassName == 'LeaveSummary') {
      return deserialize<_i9.LeaveSummary>(data['data']);
    }
    if (dataClassName == 'OnboardingTask') {
      return deserialize<_i10.OnboardingTask>(data['data']);
    }
    if (dataClassName == 'UserAccount') {
      return deserialize<_i11.UserAccount>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i20.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i21.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i20.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i21.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
