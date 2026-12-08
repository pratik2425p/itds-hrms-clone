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
import 'dart:async' as _i2;
import 'package:hrms_client/src/protocol/hrms/attendance_entry.dart' as _i3;
import 'package:hrms_client/src/protocol/hrms/leave_record.dart' as _i4;
import 'package:hrms_client/src/protocol/hrms/leave_summary.dart' as _i5;
import 'package:hrms_client/src/protocol/hrms/employee.dart' as _i6;
import 'package:hrms_client/src/protocol/hrms/holiday_entry.dart' as _i7;
import 'package:hrms_client/src/protocol/hrms/feed_entry.dart' as _i8;
import 'package:hrms_client/src/protocol/hrms/auth_response.dart' as _i9;
import 'package:hrms_client/src/protocol/hrms/expense_claim.dart' as _i10;
import 'package:hrms_client/src/protocol/hrms/onboarding_task.dart' as _i11;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i12;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i13;
import 'protocol.dart' as _i14;

/// {@category Endpoint}
class EndpointHrms extends _i1.EndpointRef {
  EndpointHrms(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'hrms';

  /// Mark Check-In for an employee
  _i2.Future<_i3.AttendanceEntry> markCheckIn(
    String employeeCode,
    String inTime,
    String dateStr,
  ) => caller.callServerEndpoint<_i3.AttendanceEntry>(
    'hrms',
    'markCheckIn',
    {
      'employeeCode': employeeCode,
      'inTime': inTime,
      'dateStr': dateStr,
    },
  );

  /// Mark Check-Out for an employee
  _i2.Future<_i3.AttendanceEntry?> markCheckOut(
    String employeeCode,
    String outTime,
    String dateStr,
    String workingHours,
  ) => caller.callServerEndpoint<_i3.AttendanceEntry?>(
    'hrms',
    'markCheckOut',
    {
      'employeeCode': employeeCode,
      'outTime': outTime,
      'dateStr': dateStr,
      'workingHours': workingHours,
    },
  );

  /// Get attendance history for employee
  _i2.Future<List<_i3.AttendanceEntry>> getAttendanceHistory(
    String employeeCode,
  ) => caller.callServerEndpoint<List<_i3.AttendanceEntry>>(
    'hrms',
    'getAttendanceHistory',
    {'employeeCode': employeeCode},
  );

  /// Get today's attendance entry for an employee
  _i2.Future<_i3.AttendanceEntry?> getTodayAttendance(
    String employeeCode,
    String dateStr,
  ) => caller.callServerEndpoint<_i3.AttendanceEntry?>(
    'hrms',
    'getTodayAttendance',
    {
      'employeeCode': employeeCode,
      'dateStr': dateStr,
    },
  );

  /// Apply for a new leave
  _i2.Future<_i4.LeaveRecord> applyLeave(
    String employeeCode,
    String category,
    String startDate,
    String endDate,
    double totalDays,
    String? reason,
  ) => caller.callServerEndpoint<_i4.LeaveRecord>(
    'hrms',
    'applyLeave',
    {
      'employeeCode': employeeCode,
      'category': category,
      'startDate': startDate,
      'endDate': endDate,
      'totalDays': totalDays,
      'reason': reason,
    },
  );

  /// Get list of leave applications
  _i2.Future<List<_i4.LeaveRecord>> getLeaveApplications(String employeeCode) =>
      caller.callServerEndpoint<List<_i4.LeaveRecord>>(
        'hrms',
        'getLeaveApplications',
        {'employeeCode': employeeCode},
      );

  /// Get leave balance summaries for an employee dynamically computed from annual policy
  _i2.Future<List<_i5.LeaveSummary>> getLeaveSummaries(String employeeCode) =>
      caller.callServerEndpoint<List<_i5.LeaveSummary>>(
        'hrms',
        'getLeaveSummaries',
        {'employeeCode': employeeCode},
      );

  /// Cancel a pending leave application
  _i2.Future<bool> cancelLeave(
    int leaveId,
    String employeeCode,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'cancelLeave',
    {
      'leaveId': leaveId,
      'employeeCode': employeeCode,
    },
  );

  /// Get all leave applications (for manager/HR overview)
  _i2.Future<List<_i4.LeaveRecord>> getAllLeaveApplications() =>
      caller.callServerEndpoint<List<_i4.LeaveRecord>>(
        'hrms',
        'getAllLeaveApplications',
        {},
      );

  /// Get pending approvals
  _i2.Future<List<_i4.LeaveRecord>> getPendingApprovals() =>
      caller.callServerEndpoint<List<_i4.LeaveRecord>>(
        'hrms',
        'getPendingApprovals',
        {},
      );

  /// Approve a leave application
  _i2.Future<bool> approveLeave(
    int leaveId,
    String? approverComment,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'approveLeave',
    {
      'leaveId': leaveId,
      'approverComment': approverComment,
    },
  );

  /// Reject a leave application with a reason
  _i2.Future<bool> rejectLeave(
    int leaveId,
    String reason,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'rejectLeave',
    {
      'leaveId': leaveId,
      'reason': reason,
    },
  );

  /// Punch In with exact timestamp and attendance event history
  _i2.Future<String> recordPunchIn(
    String employeeCode,
    String timestampIso,
    String dateStr,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'recordPunchIn',
    {
      'employeeCode': employeeCode,
      'timestampIso': timestampIso,
      'dateStr': dateStr,
    },
  );

  /// Punch Out supporting multiple punch outs, with latest as final punch out
  _i2.Future<String> recordPunchOut(
    String employeeCode,
    String timestampIso,
    String dateStr,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'recordPunchOut',
    {
      'employeeCode': employeeCode,
      'timestampIso': timestampIso,
      'dateStr': dateStr,
    },
  );

  /// Start a Break with sequence validation (must be punched in, not already on break)
  _i2.Future<String> recordBreakStart(
    String employeeCode,
    String timestampIso,
    String dateStr,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'recordBreakStart',
    {
      'employeeCode': employeeCode,
      'timestampIso': timestampIso,
      'dateStr': dateStr,
    },
  );

  /// End an active break with sequence validation
  _i2.Future<String> recordBreakEnd(
    String employeeCode,
    String timestampIso,
    String dateStr,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'recordBreakEnd',
    {
      'employeeCode': employeeCode,
      'timestampIso': timestampIso,
      'dateStr': dateStr,
    },
  );

  /// Get daily attendance summary, live working duration, break totals, remaining 8h hours
  _i2.Future<String> getAttendanceSummary(
    String employeeCode,
    String dateStr,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'getAttendanceSummary',
    {
      'employeeCode': employeeCode,
      'dateStr': dateStr,
    },
  );

  /// Get chronological attendance events history
  _i2.Future<String> getAttendanceEvents(
    String employeeCode,
    String dateStr,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'getAttendanceEvents',
    {
      'employeeCode': employeeCode,
      'dateStr': dateStr,
    },
  );

  /// Get leave applications strictly filtered by caller role and hierarchy
  _i2.Future<String> getRoleBasedLeaves(
    String callerCode,
    String callerRole,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'getRoleBasedLeaves',
    {
      'callerCode': callerCode,
      'callerRole': callerRole,
    },
  );

  /// Review (Approve / Reject) leave applications with backend security authorization
  _i2.Future<String> reviewLeaveApplication(
    int leaveId,
    String callerCode,
    String callerRole,
    String action,
    String? commentOrReason,
  ) => caller.callServerEndpoint<String>(
    'hrms',
    'reviewLeaveApplication',
    {
      'leaveId': leaveId,
      'callerCode': callerCode,
      'callerRole': callerRole,
      'action': action,
      'commentOrReason': commentOrReason,
    },
  );

  /// Get all employees
  _i2.Future<List<_i6.EmployeeRecord>> getEmployees() =>
      caller.callServerEndpoint<List<_i6.EmployeeRecord>>(
        'hrms',
        'getEmployees',
        {},
      );

  /// Add a new employee
  _i2.Future<_i6.EmployeeRecord> addEmployee(_i6.EmployeeRecord employee) =>
      caller.callServerEndpoint<_i6.EmployeeRecord>(
        'hrms',
        'addEmployee',
        {'employee': employee},
      );

  /// Update an existing employee profile
  _i2.Future<_i6.EmployeeRecord?> updateEmployee(_i6.EmployeeRecord employee) =>
      caller.callServerEndpoint<_i6.EmployeeRecord?>(
        'hrms',
        'updateEmployee',
        {'employee': employee},
      );

  /// Get employee by employee code
  _i2.Future<_i6.EmployeeRecord?> getEmployeeByCode(String code) =>
      caller.callServerEndpoint<_i6.EmployeeRecord?>(
        'hrms',
        'getEmployeeByCode',
        {'code': code},
      );

  /// Get company holidays
  _i2.Future<List<_i7.HolidayEntry>> getHolidays() =>
      caller.callServerEndpoint<List<_i7.HolidayEntry>>(
        'hrms',
        'getHolidays',
        {},
      );

  /// Add holiday
  _i2.Future<_i7.HolidayEntry> addHoliday(_i7.HolidayEntry holiday) =>
      caller.callServerEndpoint<_i7.HolidayEntry>(
        'hrms',
        'addHoliday',
        {'holiday': holiday},
      );

  /// Get all employee feeds
  _i2.Future<List<_i8.FeedEntry>> getFeeds() =>
      caller.callServerEndpoint<List<_i8.FeedEntry>>(
        'hrms',
        'getFeeds',
        {},
      );

  /// Post a new feed
  _i2.Future<_i8.FeedEntry> postFeed(
    String author,
    String authorInitials,
    String content,
    String postedTime,
  ) => caller.callServerEndpoint<_i8.FeedEntry>(
    'hrms',
    'postFeed',
    {
      'author': author,
      'authorInitials': authorInitials,
      'content': content,
      'postedTime': postedTime,
    },
  );

  /// Like a feed
  _i2.Future<_i8.FeedEntry?> likeFeed(int feedId) =>
      caller.callServerEndpoint<_i8.FeedEntry?>(
        'hrms',
        'likeFeed',
        {'feedId': feedId},
      );

  /// User login with email / employeeCode and password
  _i2.Future<_i9.AuthResponse> login(
    String emailOrCode,
    String password,
  ) => caller.callServerEndpoint<_i9.AuthResponse>(
    'hrms',
    'login',
    {
      'emailOrCode': emailOrCode,
      'password': password,
    },
  );

  /// Get current user profile by session token
  _i2.Future<_i9.AuthResponse> getCurrentUser(String token) =>
      caller.callServerEndpoint<_i9.AuthResponse>(
        'hrms',
        'getCurrentUser',
        {'token': token},
      );

  /// Logout user
  _i2.Future<bool> logout(String token) => caller.callServerEndpoint<bool>(
    'hrms',
    'logout',
    {'token': token},
  );

  /// Get list of tickets (with optional status or owner filters)
  _i2.Future<String> getTickets({
    String? statusFilter,
    String? assignedTo,
  }) => caller.callServerEndpoint<String>(
    'hrms',
    'getTickets',
    {
      'statusFilter': statusFilter,
      'assignedTo': assignedTo,
    },
  );

  /// Get details of a single ticket including timeline history and comments
  _i2.Future<String> getTicketDetails(int ticketId) =>
      caller.callServerEndpoint<String>(
        'hrms',
        'getTicketDetails',
        {'ticketId': ticketId},
      );

  /// Create a new ticket (e.g. by Client or Portal)
  _i2.Future<String> createClientTicket(String ticketJson) =>
      caller.callServerEndpoint<String>(
        'hrms',
        'createClientTicket',
        {'ticketJson': ticketJson},
      );

  /// Manager reviews and assigns ticket to a CS Person
  _i2.Future<bool> assignTicketByManager(
    int ticketId,
    String csPersonCode,
    String csPersonName,
    String? managerComment,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'assignTicketByManager',
    {
      'ticketId': ticketId,
      'csPersonCode': csPersonCode,
      'csPersonName': csPersonName,
      'managerComment': managerComment,
    },
  );

  /// CS Person understands requirement, adds comments, and assigns to a Developer
  _i2.Future<bool> assignTicketByCs(
    int ticketId,
    String developerCode,
    String developerName,
    String? csComment,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'assignTicketByCs',
    {
      'ticketId': ticketId,
      'developerCode': developerCode,
      'developerName': developerName,
      'csComment': csComment,
    },
  );

  /// Developer taps Start Work -> Timer starts
  _i2.Future<bool> startDevWork(
    int ticketId,
    String devCode,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'startDevWork',
    {
      'ticketId': ticketId,
      'devCode': devCode,
    },
  );

  /// Developer finishes work, stops timer, and sends to QA / Tester
  _i2.Future<bool> completeDevWorkAndSendToTesting(
    int ticketId,
    String devCode,
    String testerCode,
    String testerName,
    String? devComment,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'completeDevWorkAndSendToTesting',
    {
      'ticketId': ticketId,
      'devCode': devCode,
      'testerCode': testerCode,
      'testerName': testerName,
      'devComment': devComment,
    },
  );

  /// Tester starts testing -> Timer starts
  _i2.Future<bool> startTestingWork(
    int ticketId,
    String testerCode,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'startTestingWork',
    {
      'ticketId': ticketId,
      'testerCode': testerCode,
    },
  );

  /// Tester finishes testing (Passed -> assigned back to Developer for deployment, or Failed -> sent back for fix)
  _i2.Future<bool> completeTestingWork(
    int ticketId,
    String testerCode,
    bool passed,
    String? qaComment,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'completeTestingWork',
    {
      'ticketId': ticketId,
      'testerCode': testerCode,
      'passed': passed,
      'qaComment': qaComment,
    },
  );

  /// Developer deploys fix to Production -> Assigned back to CS Person
  _i2.Future<bool> markDeployedByDeveloper(
    int ticketId,
    String devCode,
    String? deployNotes,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'markDeployedByDeveloper',
    {
      'ticketId': ticketId,
      'devCode': devCode,
      'deployNotes': deployNotes,
    },
  );

  /// CS Person verifies deployment, marks All Done and gives update to client
  _i2.Future<bool> closeTicketByCs(
    int ticketId,
    String csCode,
    String? clientUpdateNote,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'closeTicketByCs',
    {
      'ticketId': ticketId,
      'csCode': csCode,
      'clientUpdateNote': clientUpdateNote,
    },
  );

  /// Add comment to a ticket
  _i2.Future<bool> addTicketComment(
    int ticketId,
    String authorCode,
    String authorName,
    String authorRole,
    String message,
  ) => caller.callServerEndpoint<bool>(
    'hrms',
    'addTicketComment',
    {
      'ticketId': ticketId,
      'authorCode': authorCode,
      'authorName': authorName,
      'authorRole': authorRole,
      'message': message,
    },
  );

  /// Delete a holiday by id
  _i2.Future<bool> deleteHoliday(int id) => caller.callServerEndpoint<bool>(
    'hrms',
    'deleteHoliday',
    {'id': id},
  );

  /// Get company policies as JSON string
  _i2.Future<String> getPolicies() => caller.callServerEndpoint<String>(
    'hrms',
    'getPolicies',
    {},
  );

  /// Save or update a company policy
  _i2.Future<bool> savePolicy(String policyJson) =>
      caller.callServerEndpoint<bool>(
        'hrms',
        'savePolicy',
        {'policyJson': policyJson},
      );

  /// Delete a company policy
  _i2.Future<bool> deletePolicy(int policyId) =>
      caller.callServerEndpoint<bool>(
        'hrms',
        'deletePolicy',
        {'policyId': policyId},
      );

  /// ==================== ANNUAL LEAVE POLICY & QUOTAS ====================
  /// Get annual leave policies and quotas as JSON string
  _i2.Future<String> getAnnualLeavePolicies() =>
      caller.callServerEndpoint<String>(
        'hrms',
        'getAnnualLeavePolicies',
        {},
      );

  /// Update annual leave policies and quotas (bulk or single)
  _i2.Future<String> updateAnnualLeavePolicies(String policiesJson) =>
      caller.callServerEndpoint<String>(
        'hrms',
        'updateAnnualLeavePolicies',
        {'policiesJson': policiesJson},
      );

  /// Delete an annual leave policy
  _i2.Future<bool> deleteAnnualLeavePolicy(String category) =>
      caller.callServerEndpoint<bool>(
        'hrms',
        'deleteAnnualLeavePolicy',
        {'category': category},
      );

  _i2.Future<List<_i10.ExpenseClaim>> getExpenseClaims({
    String? employeeCode,
  }) => caller.callServerEndpoint<List<_i10.ExpenseClaim>>(
    'hrms',
    'getExpenseClaims',
    {'employeeCode': employeeCode},
  );

  _i2.Future<_i10.ExpenseClaim> submitExpenseClaim({
    required String employeeCode,
    required String employeeName,
    required String title,
    required String category,
    required double amount,
    required DateTime expenseDate,
    String? notes,
  }) => caller.callServerEndpoint<_i10.ExpenseClaim>(
    'hrms',
    'submitExpenseClaim',
    {
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'title': title,
      'category': category,
      'amount': amount,
      'expenseDate': expenseDate,
      'notes': notes,
    },
  );

  _i2.Future<_i10.ExpenseClaim?> reviewExpenseClaim({
    required int claimId,
    required String status,
    required String reviewedBy,
  }) => caller.callServerEndpoint<_i10.ExpenseClaim?>(
    'hrms',
    'reviewExpenseClaim',
    {
      'claimId': claimId,
      'status': status,
      'reviewedBy': reviewedBy,
    },
  );

  _i2.Future<List<_i11.OnboardingTask>> getOnboardingTasks({
    String? employeeCode,
    String? flowType,
  }) => caller.callServerEndpoint<List<_i11.OnboardingTask>>(
    'hrms',
    'getOnboardingTasks',
    {
      'employeeCode': employeeCode,
      'flowType': flowType,
    },
  );

  _i2.Future<_i11.OnboardingTask> createOnboardingTask({
    required String employeeCode,
    required String employeeName,
    required String flowType,
    required String taskTitle,
    String? assignedTo,
  }) => caller.callServerEndpoint<_i11.OnboardingTask>(
    'hrms',
    'createOnboardingTask',
    {
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'flowType': flowType,
      'taskTitle': taskTitle,
      'assignedTo': assignedTo,
    },
  );

  _i2.Future<_i11.OnboardingTask?> toggleOnboardingTask({
    required int taskId,
    required bool isCompleted,
  }) => caller.callServerEndpoint<_i11.OnboardingTask?>(
    'hrms',
    'toggleOnboardingTask',
    {
      'taskId': taskId,
      'isCompleted': isCompleted,
    },
  );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _i12.Caller(client);
    serverpod_auth_core = _i13.Caller(client);
  }

  late final _i12.Caller serverpod_auth_idp;

  late final _i13.Caller serverpod_auth_core;
}

class Client extends _i1.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i1.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i1.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i14.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    hrms = EndpointHrms(this);
    modules = Modules(this);
  }

  late final EndpointHrms hrms;

  late final Modules modules;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {'hrms': hrms};

  @override
  Map<String, _i1.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
