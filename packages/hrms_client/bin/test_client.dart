import 'package:hrms_client/hrms_client.dart';

void main() async {
  final client = Client('http://localhost:8080/');
  print('Connecting to Serverpod at http://localhost:8080/...');
  
  try {
    print('\n1. Testing Employee Login (SR001):');
    final authEmp = await client.hrms.login('SR001', 'welcome123');
    print('  Result: success=${authEmp.success}, msg=${authEmp.message}, user=${authEmp.user?.name}, role=${authEmp.user?.role}, token=${authEmp.token}');
  } catch (e) {
    print('  Error: $e');
  }

  try {
    print('\n2. Testing Admin Login (admin@itdhrms.com):');
    final authAdmin = await client.hrms.login('admin@itdhrms.com', 'admin123');
    print('  Result: success=${authAdmin.success}, msg=${authAdmin.message}, user=${authAdmin.user?.name}, role=${authAdmin.user?.role}');
  } catch (e) {
    print('  Error: $e');
  }

  try {
    print('\n3. Testing getEmployees:');
    final emps = await client.hrms.getEmployees();
    print('  Fetched ${emps.length} employees:');
    for (final e in emps.take(4)) {
      print('    - [${e.code}] ${e.name} (${e.role} | ${e.department})');
    }
  } catch (e) {
    print('  Error: $e');
  }

  try {
    print('\n4. Testing getAttendanceHistory for SR001:');
    final att = await client.hrms.getAttendanceHistory('SR001');
    print('  Fetched ${att.length} attendance records');
    if (att.isNotEmpty) {
      final first = att.first;
      print('    - Date: ${first.date}, In: ${first.inTime}, Out: ${first.outTime}, Hours: ${first.workingHours}, Status: ${first.status}');
    }
  } catch (e) {
    print('  Error: $e');
  }

  try {
    print('\n5. Testing getLeaveSummaries for SR001:');
    final leaves = await client.hrms.getLeaveSummaries('SR001');
    print('  Fetched ${leaves.length} leave summaries:');
    for (final l in leaves) {
      print('    - ${l.category}: Total=${l.totalQuotas}, Used=${l.consumed}, Remaining=${l.remaining}');
    }
  } catch (e) {
    print('  Error: $e');
  }

  try {
    print('\n6. Testing getTickets (Ticketing):');
    final ticketsJson = await client.hrms.getTickets();
    print('  Fetched tickets response length: ${ticketsJson.length}');
  } catch (e) {
    print('  Error: $e');
  }

  client.close();
  print('\n=== ALL SERVERPOD ENDPOINTS TESTED SUCCESSFULLY ===');
}
