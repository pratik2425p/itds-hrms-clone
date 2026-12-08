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
import '../hrms/hrms_endpoint.dart' as _i2;
import 'package:hrms_server/src/generated/hrms/employee.dart' as _i3;
import 'package:hrms_server/src/generated/hrms/holiday_entry.dart' as _i4;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i5;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i6;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'hrms': _i2.HrmsEndpoint()
        ..initialize(
          server,
          'hrms',
          null,
        ),
    };
    connectors['hrms'] = _i1.EndpointConnector(
      name: 'hrms',
      endpoint: endpoints['hrms']!,
      methodConnectors: {
        'markCheckIn': _i1.MethodConnector(
          name: 'markCheckIn',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'inTime': _i1.ParameterDescription(
              name: 'inTime',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).markCheckIn(
                session,
                params['employeeCode'],
                params['inTime'],
                params['dateStr'],
              ),
        ),
        'markCheckOut': _i1.MethodConnector(
          name: 'markCheckOut',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'outTime': _i1.ParameterDescription(
              name: 'outTime',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'workingHours': _i1.ParameterDescription(
              name: 'workingHours',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).markCheckOut(
                session,
                params['employeeCode'],
                params['outTime'],
                params['dateStr'],
                params['workingHours'],
              ),
        ),
        'getAttendanceHistory': _i1.MethodConnector(
          name: 'getAttendanceHistory',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getAttendanceHistory(
                    session,
                    params['employeeCode'],
                  ),
        ),
        'getTodayAttendance': _i1.MethodConnector(
          name: 'getTodayAttendance',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getTodayAttendance(
                    session,
                    params['employeeCode'],
                    params['dateStr'],
                  ),
        ),
        'applyLeave': _i1.MethodConnector(
          name: 'applyLeave',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'startDate': _i1.ParameterDescription(
              name: 'startDate',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'endDate': _i1.ParameterDescription(
              name: 'endDate',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'totalDays': _i1.ParameterDescription(
              name: 'totalDays',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).applyLeave(
                session,
                params['employeeCode'],
                params['category'],
                params['startDate'],
                params['endDate'],
                params['totalDays'],
                params['reason'],
              ),
        ),
        'getLeaveApplications': _i1.MethodConnector(
          name: 'getLeaveApplications',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getLeaveApplications(
                    session,
                    params['employeeCode'],
                  ),
        ),
        'getLeaveSummaries': _i1.MethodConnector(
          name: 'getLeaveSummaries',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getLeaveSummaries(
                    session,
                    params['employeeCode'],
                  ),
        ),
        'cancelLeave': _i1.MethodConnector(
          name: 'cancelLeave',
          params: {
            'leaveId': _i1.ParameterDescription(
              name: 'leaveId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).cancelLeave(
                session,
                params['leaveId'],
                params['employeeCode'],
              ),
        ),
        'getAllLeaveApplications': _i1.MethodConnector(
          name: 'getAllLeaveApplications',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .getAllLeaveApplications(session),
        ),
        'getPendingApprovals': _i1.MethodConnector(
          name: 'getPendingApprovals',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .getPendingApprovals(session),
        ),
        'approveLeave': _i1.MethodConnector(
          name: 'approveLeave',
          params: {
            'leaveId': _i1.ParameterDescription(
              name: 'leaveId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'approverComment': _i1.ParameterDescription(
              name: 'approverComment',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).approveLeave(
                session,
                params['leaveId'],
                params['approverComment'],
              ),
        ),
        'rejectLeave': _i1.MethodConnector(
          name: 'rejectLeave',
          params: {
            'leaveId': _i1.ParameterDescription(
              name: 'leaveId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).rejectLeave(
                session,
                params['leaveId'],
                params['reason'],
              ),
        ),
        'recordPunchIn': _i1.MethodConnector(
          name: 'recordPunchIn',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'timestampIso': _i1.ParameterDescription(
              name: 'timestampIso',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).recordPunchIn(
                session,
                params['employeeCode'],
                params['timestampIso'],
                params['dateStr'],
              ),
        ),
        'recordPunchOut': _i1.MethodConnector(
          name: 'recordPunchOut',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'timestampIso': _i1.ParameterDescription(
              name: 'timestampIso',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).recordPunchOut(
                session,
                params['employeeCode'],
                params['timestampIso'],
                params['dateStr'],
              ),
        ),
        'recordBreakStart': _i1.MethodConnector(
          name: 'recordBreakStart',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'timestampIso': _i1.ParameterDescription(
              name: 'timestampIso',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).recordBreakStart(
                    session,
                    params['employeeCode'],
                    params['timestampIso'],
                    params['dateStr'],
                  ),
        ),
        'recordBreakEnd': _i1.MethodConnector(
          name: 'recordBreakEnd',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'timestampIso': _i1.ParameterDescription(
              name: 'timestampIso',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).recordBreakEnd(
                session,
                params['employeeCode'],
                params['timestampIso'],
                params['dateStr'],
              ),
        ),
        'getAttendanceSummary': _i1.MethodConnector(
          name: 'getAttendanceSummary',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getAttendanceSummary(
                    session,
                    params['employeeCode'],
                    params['dateStr'],
                  ),
        ),
        'getAttendanceEvents': _i1.MethodConnector(
          name: 'getAttendanceEvents',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'dateStr': _i1.ParameterDescription(
              name: 'dateStr',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getAttendanceEvents(
                    session,
                    params['employeeCode'],
                    params['dateStr'],
                  ),
        ),
        'getRoleBasedLeaves': _i1.MethodConnector(
          name: 'getRoleBasedLeaves',
          params: {
            'callerCode': _i1.ParameterDescription(
              name: 'callerCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'callerRole': _i1.ParameterDescription(
              name: 'callerRole',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getRoleBasedLeaves(
                    session,
                    params['callerCode'],
                    params['callerRole'],
                  ),
        ),
        'reviewLeaveApplication': _i1.MethodConnector(
          name: 'reviewLeaveApplication',
          params: {
            'leaveId': _i1.ParameterDescription(
              name: 'leaveId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'callerCode': _i1.ParameterDescription(
              name: 'callerCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'callerRole': _i1.ParameterDescription(
              name: 'callerRole',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'action': _i1.ParameterDescription(
              name: 'action',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'commentOrReason': _i1.ParameterDescription(
              name: 'commentOrReason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .reviewLeaveApplication(
                    session,
                    params['leaveId'],
                    params['callerCode'],
                    params['callerRole'],
                    params['action'],
                    params['commentOrReason'],
                  ),
        ),
        'getEmployees': _i1.MethodConnector(
          name: 'getEmployees',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getEmployees(session),
        ),
        'addEmployee': _i1.MethodConnector(
          name: 'addEmployee',
          params: {
            'employee': _i1.ParameterDescription(
              name: 'employee',
              type: _i1.getType<_i3.EmployeeRecord>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).addEmployee(
                session,
                params['employee'],
              ),
        ),
        'updateEmployee': _i1.MethodConnector(
          name: 'updateEmployee',
          params: {
            'employee': _i1.ParameterDescription(
              name: 'employee',
              type: _i1.getType<_i3.EmployeeRecord>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).updateEmployee(
                session,
                params['employee'],
              ),
        ),
        'getEmployeeByCode': _i1.MethodConnector(
          name: 'getEmployeeByCode',
          params: {
            'code': _i1.ParameterDescription(
              name: 'code',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getEmployeeByCode(
                    session,
                    params['code'],
                  ),
        ),
        'getHolidays': _i1.MethodConnector(
          name: 'getHolidays',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getHolidays(session),
        ),
        'addHoliday': _i1.MethodConnector(
          name: 'addHoliday',
          params: {
            'holiday': _i1.ParameterDescription(
              name: 'holiday',
              type: _i1.getType<_i4.HolidayEntry>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).addHoliday(
                session,
                params['holiday'],
              ),
        ),
        'getFeeds': _i1.MethodConnector(
          name: 'getFeeds',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getFeeds(session),
        ),
        'postFeed': _i1.MethodConnector(
          name: 'postFeed',
          params: {
            'author': _i1.ParameterDescription(
              name: 'author',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'authorInitials': _i1.ParameterDescription(
              name: 'authorInitials',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'content': _i1.ParameterDescription(
              name: 'content',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'postedTime': _i1.ParameterDescription(
              name: 'postedTime',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).postFeed(
                session,
                params['author'],
                params['authorInitials'],
                params['content'],
                params['postedTime'],
              ),
        ),
        'likeFeed': _i1.MethodConnector(
          name: 'likeFeed',
          params: {
            'feedId': _i1.ParameterDescription(
              name: 'feedId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).likeFeed(
                session,
                params['feedId'],
              ),
        ),
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'emailOrCode': _i1.ParameterDescription(
              name: 'emailOrCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).login(
                session,
                params['emailOrCode'],
                params['password'],
              ),
        ),
        'getCurrentUser': _i1.MethodConnector(
          name: 'getCurrentUser',
          params: {
            'token': _i1.ParameterDescription(
              name: 'token',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).getCurrentUser(
                session,
                params['token'],
              ),
        ),
        'logout': _i1.MethodConnector(
          name: 'logout',
          params: {
            'token': _i1.ParameterDescription(
              name: 'token',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).logout(
                session,
                params['token'],
              ),
        ),
        'getTickets': _i1.MethodConnector(
          name: 'getTickets',
          params: {
            'statusFilter': _i1.ParameterDescription(
              name: 'statusFilter',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'assignedTo': _i1.ParameterDescription(
              name: 'assignedTo',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).getTickets(
                session,
                statusFilter: params['statusFilter'],
                assignedTo: params['assignedTo'],
              ),
        ),
        'getTicketDetails': _i1.MethodConnector(
          name: 'getTicketDetails',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getTicketDetails(
                    session,
                    params['ticketId'],
                  ),
        ),
        'createClientTicket': _i1.MethodConnector(
          name: 'createClientTicket',
          params: {
            'ticketJson': _i1.ParameterDescription(
              name: 'ticketJson',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).createClientTicket(
                    session,
                    params['ticketJson'],
                  ),
        ),
        'assignTicketByManager': _i1.MethodConnector(
          name: 'assignTicketByManager',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'csPersonCode': _i1.ParameterDescription(
              name: 'csPersonCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'csPersonName': _i1.ParameterDescription(
              name: 'csPersonName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'managerComment': _i1.ParameterDescription(
              name: 'managerComment',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).assignTicketByManager(
                    session,
                    params['ticketId'],
                    params['csPersonCode'],
                    params['csPersonName'],
                    params['managerComment'],
                  ),
        ),
        'assignTicketByCs': _i1.MethodConnector(
          name: 'assignTicketByCs',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'developerCode': _i1.ParameterDescription(
              name: 'developerCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'developerName': _i1.ParameterDescription(
              name: 'developerName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'csComment': _i1.ParameterDescription(
              name: 'csComment',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).assignTicketByCs(
                    session,
                    params['ticketId'],
                    params['developerCode'],
                    params['developerName'],
                    params['csComment'],
                  ),
        ),
        'startDevWork': _i1.MethodConnector(
          name: 'startDevWork',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'devCode': _i1.ParameterDescription(
              name: 'devCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).startDevWork(
                session,
                params['ticketId'],
                params['devCode'],
              ),
        ),
        'completeDevWorkAndSendToTesting': _i1.MethodConnector(
          name: 'completeDevWorkAndSendToTesting',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'devCode': _i1.ParameterDescription(
              name: 'devCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'testerCode': _i1.ParameterDescription(
              name: 'testerCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'testerName': _i1.ParameterDescription(
              name: 'testerName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'devComment': _i1.ParameterDescription(
              name: 'devComment',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .completeDevWorkAndSendToTesting(
                    session,
                    params['ticketId'],
                    params['devCode'],
                    params['testerCode'],
                    params['testerName'],
                    params['devComment'],
                  ),
        ),
        'startTestingWork': _i1.MethodConnector(
          name: 'startTestingWork',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'testerCode': _i1.ParameterDescription(
              name: 'testerCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).startTestingWork(
                    session,
                    params['ticketId'],
                    params['testerCode'],
                  ),
        ),
        'completeTestingWork': _i1.MethodConnector(
          name: 'completeTestingWork',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'testerCode': _i1.ParameterDescription(
              name: 'testerCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'passed': _i1.ParameterDescription(
              name: 'passed',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'qaComment': _i1.ParameterDescription(
              name: 'qaComment',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).completeTestingWork(
                    session,
                    params['ticketId'],
                    params['testerCode'],
                    params['passed'],
                    params['qaComment'],
                  ),
        ),
        'markDeployedByDeveloper': _i1.MethodConnector(
          name: 'markDeployedByDeveloper',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'devCode': _i1.ParameterDescription(
              name: 'devCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deployNotes': _i1.ParameterDescription(
              name: 'deployNotes',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .markDeployedByDeveloper(
                    session,
                    params['ticketId'],
                    params['devCode'],
                    params['deployNotes'],
                  ),
        ),
        'closeTicketByCs': _i1.MethodConnector(
          name: 'closeTicketByCs',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'csCode': _i1.ParameterDescription(
              name: 'csCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'clientUpdateNote': _i1.ParameterDescription(
              name: 'clientUpdateNote',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).closeTicketByCs(
                    session,
                    params['ticketId'],
                    params['csCode'],
                    params['clientUpdateNote'],
                  ),
        ),
        'addTicketComment': _i1.MethodConnector(
          name: 'addTicketComment',
          params: {
            'ticketId': _i1.ParameterDescription(
              name: 'ticketId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'authorCode': _i1.ParameterDescription(
              name: 'authorCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'authorName': _i1.ParameterDescription(
              name: 'authorName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'authorRole': _i1.ParameterDescription(
              name: 'authorRole',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'message': _i1.ParameterDescription(
              name: 'message',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).addTicketComment(
                    session,
                    params['ticketId'],
                    params['authorCode'],
                    params['authorName'],
                    params['authorRole'],
                    params['message'],
                  ),
        ),
        'deleteHoliday': _i1.MethodConnector(
          name: 'deleteHoliday',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).deleteHoliday(
                session,
                params['id'],
              ),
        ),
        'getPolicies': _i1.MethodConnector(
          name: 'getPolicies',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getPolicies(session),
        ),
        'savePolicy': _i1.MethodConnector(
          name: 'savePolicy',
          params: {
            'policyJson': _i1.ParameterDescription(
              name: 'policyJson',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).savePolicy(
                session,
                params['policyJson'],
              ),
        ),
        'deletePolicy': _i1.MethodConnector(
          name: 'deletePolicy',
          params: {
            'policyId': _i1.ParameterDescription(
              name: 'policyId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint).deletePolicy(
                session,
                params['policyId'],
              ),
        ),
        'getAnnualLeavePolicies': _i1.MethodConnector(
          name: 'getAnnualLeavePolicies',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .getAnnualLeavePolicies(session),
        ),
        'updateAnnualLeavePolicies': _i1.MethodConnector(
          name: 'updateAnnualLeavePolicies',
          params: {
            'policiesJson': _i1.ParameterDescription(
              name: 'policiesJson',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .updateAnnualLeavePolicies(
                    session,
                    params['policiesJson'],
                  ),
        ),
        'deleteAnnualLeavePolicy': _i1.MethodConnector(
          name: 'deleteAnnualLeavePolicy',
          params: {
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['hrms'] as _i2.HrmsEndpoint)
                  .deleteAnnualLeavePolicy(
                    session,
                    params['category'],
                  ),
        ),
        'getExpenseClaims': _i1.MethodConnector(
          name: 'getExpenseClaims',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getExpenseClaims(
                    session,
                    employeeCode: params['employeeCode'],
                  ),
        ),
        'submitExpenseClaim': _i1.MethodConnector(
          name: 'submitExpenseClaim',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeName': _i1.ParameterDescription(
              name: 'employeeName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'title': _i1.ParameterDescription(
              name: 'title',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'amount': _i1.ParameterDescription(
              name: 'amount',
              type: _i1.getType<double>(),
              nullable: false,
            ),
            'expenseDate': _i1.ParameterDescription(
              name: 'expenseDate',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'notes': _i1.ParameterDescription(
              name: 'notes',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).submitExpenseClaim(
                    session,
                    employeeCode: params['employeeCode'],
                    employeeName: params['employeeName'],
                    title: params['title'],
                    category: params['category'],
                    amount: params['amount'],
                    expenseDate: params['expenseDate'],
                    notes: params['notes'],
                  ),
        ),
        'reviewExpenseClaim': _i1.MethodConnector(
          name: 'reviewExpenseClaim',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'reviewedBy': _i1.ParameterDescription(
              name: 'reviewedBy',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).reviewExpenseClaim(
                    session,
                    claimId: params['claimId'],
                    status: params['status'],
                    reviewedBy: params['reviewedBy'],
                  ),
        ),
        'getOnboardingTasks': _i1.MethodConnector(
          name: 'getOnboardingTasks',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'flowType': _i1.ParameterDescription(
              name: 'flowType',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).getOnboardingTasks(
                    session,
                    employeeCode: params['employeeCode'],
                    flowType: params['flowType'],
                  ),
        ),
        'createOnboardingTask': _i1.MethodConnector(
          name: 'createOnboardingTask',
          params: {
            'employeeCode': _i1.ParameterDescription(
              name: 'employeeCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'employeeName': _i1.ParameterDescription(
              name: 'employeeName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'flowType': _i1.ParameterDescription(
              name: 'flowType',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'taskTitle': _i1.ParameterDescription(
              name: 'taskTitle',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'assignedTo': _i1.ParameterDescription(
              name: 'assignedTo',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).createOnboardingTask(
                    session,
                    employeeCode: params['employeeCode'],
                    employeeName: params['employeeName'],
                    flowType: params['flowType'],
                    taskTitle: params['taskTitle'],
                    assignedTo: params['assignedTo'],
                  ),
        ),
        'toggleOnboardingTask': _i1.MethodConnector(
          name: 'toggleOnboardingTask',
          params: {
            'taskId': _i1.ParameterDescription(
              name: 'taskId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'isCompleted': _i1.ParameterDescription(
              name: 'isCompleted',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['hrms'] as _i2.HrmsEndpoint).toggleOnboardingTask(
                    session,
                    taskId: params['taskId'],
                    isCompleted: params['isCompleted'],
                  ),
        ),
      },
    );
    modules['serverpod_auth_idp'] = _i5.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_core'] = _i6.Endpoints()
      ..initializeEndpoints(server);
  }
}
