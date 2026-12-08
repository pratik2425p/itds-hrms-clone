import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import '../config/app_config.dart';
import '../models/company_policy.dart';

class AdminServerpodService {
  static final AdminServerpodService _instance = AdminServerpodService._internal();
  factory AdminServerpodService() => _instance;

  late Client client;
  bool _initialized = false;

  AdminServerpodService._internal() {
    init();
  }

  void init() {
    if (_initialized) return;
    client = Client(
      AppConfig.serverUrl,
    )..connectivityMonitor = kIsWeb ? null : FlutterConnectivityMonitor();
    _initialized = true;
  }

  // ==================== AUTHENTICATION ====================

  Future<AuthResponse> login({
    required String emailOrCode,
    required String password,
  }) async {
    return await client.hrms.login(emailOrCode, password);
  }

  Future<AuthResponse> getCurrentUser(String token) async {
    return await client.hrms.getCurrentUser(token);
  }

  Future<bool> logout(String token) async {
    return await client.hrms.logout(token);
  }

  // ==================== EMPLOYEES ====================

  Future<List<EmployeeRecord>> getEmployees() async {
    return await client.hrms.getEmployees();
  }

  Future<EmployeeRecord> addEmployee(EmployeeRecord employee) async {
    return await client.hrms.addEmployee(employee);
  }

  Future<EmployeeRecord?> updateEmployee(EmployeeRecord employee) async {
    return await client.hrms.updateEmployee(employee);
  }

  Future<EmployeeRecord?> getEmployeeByCode(String code) async {
    return await client.hrms.getEmployeeByCode(code);
  }

  // ==================== ATTENDANCE ====================

  Future<List<AttendanceEntry>> getAttendanceHistory(String employeeCode) async {
    return await client.hrms.getAttendanceHistory(employeeCode);
  }

  Future<AttendanceEntry?> getTodayAttendance({
    required String employeeCode,
    required String dateStr,
  }) async {
    return await client.hrms.getTodayAttendance(employeeCode, dateStr);
  }

  Future<AttendanceEntry> markCheckIn({
    required String employeeCode,
    required String inTime,
    required String dateStr,
  }) async {
    return await client.hrms.markCheckIn(employeeCode, inTime, dateStr);
  }

  Future<AttendanceEntry?> markCheckOut({
    required String employeeCode,
    required String outTime,
    required String dateStr,
    required String workingHours,
  }) async {
    return await client.hrms.markCheckOut(employeeCode, outTime, dateStr, workingHours);
  }

  // ==================== LEAVE & APPROVALS ====================

  Future<List<LeaveRecord>> getAllLeaveApplications() async {
    return await client.hrms.getAllLeaveApplications();
  }

  Future<List<LeaveRecord>> getPendingApprovals() async {
    return await client.hrms.getPendingApprovals();
  }

  Future<bool> approveLeave(int leaveId, {String? comment}) async {
    return await client.hrms.approveLeave(leaveId, comment);
  }

  Future<bool> rejectLeave(int leaveId, String reason) async {
    return await client.hrms.rejectLeave(leaveId, reason);
  }

  Future<List<Map<String, dynamic>>> getRoleBasedLeaves({
    required String callerCode,
    required String callerRole,
  }) async {
    final res = await client.hrms.getRoleBasedLeaves(callerCode, callerRole);
    final raw = jsonDecode(res) as List<dynamic>;
    return raw.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>> reviewLeaveApplication({
    required int leaveId,
    required String callerCode,
    required String callerRole,
    required String action,
    String? commentOrReason,
  }) async {
    final res = await client.hrms.reviewLeaveApplication(
      leaveId,
      callerCode,
      callerRole,
      action,
      commentOrReason,
    );
    return jsonDecode(res) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getAttendanceSummary({
    required String employeeCode,
    required String dateStr,
  }) async {
    final res = await client.hrms.getAttendanceSummary(employeeCode, dateStr);
    return jsonDecode(res) as Map<String, dynamic>;
  }

  Future<List<LeaveSummary>> getLeaveSummaries(String employeeCode) async {
    return await client.hrms.getLeaveSummaries(employeeCode);
  }

  /// Get annual leave policies and quotas
  Future<List<Map<String, dynamic>>> getAnnualLeavePolicies() async {
    try {
      final jsonStr = await client.hrms.getAnnualLeavePolicies();
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      debugPrint('Error getting annual leave policies: $e');
      return [];
    }
  }

  /// Update annual leave policies and quotas
  Future<Map<String, dynamic>> updateAnnualLeavePolicies(List<Map<String, dynamic>> policies) async {
    try {
      final jsonStr = jsonEncode(policies);
      final res = await client.hrms.updateAnnualLeavePolicies(jsonStr);
      return jsonDecode(res) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error updating annual leave policies: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Delete an annual leave policy
  Future<bool> deleteAnnualLeavePolicy(String category) async {
    try {
      return await client.hrms.deleteAnnualLeavePolicy(category);
    } catch (e) {
      debugPrint('Error deleting annual leave policy: $e');
      return false;
    }
  }

  // ==================== HOLIDAYS & POLICIES ====================

  Future<List<HolidayEntry>> getHolidays() async {
    return await client.hrms.getHolidays();
  }

  Future<HolidayEntry> addHoliday(HolidayEntry holiday) async {
    return await client.hrms.addHoliday(holiday);
  }

  Future<bool> deleteHoliday(int holidayId) async {
    return await client.hrms.deleteHoliday(holidayId);
  }

  Future<List<CompanyPolicy>> getPolicies() async {
    try {
      final jsonStr = await client.hrms.getPolicies();
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list.map((item) => CompanyPolicy.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error getting policies: $e');
      return [];
    }
  }

  Future<bool> savePolicy(CompanyPolicy policy) async {
    try {
      final jsonStr = jsonEncode(policy.toJson());
      return await client.hrms.savePolicy(jsonStr);
    } catch (e) {
      debugPrint('Error saving policy: $e');
      return false;
    }
  }

  Future<bool> deletePolicy(int policyId) async {
    try {
      return await client.hrms.deletePolicy(policyId);
    } catch (e) {
      debugPrint('Error deleting policy: $e');
      return false;
    }
  }

  // ==================== FEEDS ====================

  Future<List<FeedEntry>> getFeeds() async {
    return await client.hrms.getFeeds();
  }

  Future<FeedEntry> postFeed({
    required String author,
    required String authorInitials,
    required String content,
    required String postedTime,
  }) async {
    return await client.hrms.postFeed(author, authorInitials, content, postedTime);
  }
}
