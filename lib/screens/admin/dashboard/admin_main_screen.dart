import 'package:flutter/material.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/widgets/admin/admin_sidebar.dart';
import 'package:clone_app/widgets/admin/admin_header.dart';
import 'package:clone_app/widgets/admin/admin_add_employee_dialog.dart';
import 'package:clone_app/widgets/admin/broadcast_announcement_dialog.dart';
import 'admin_overview_screen.dart';
import 'package:clone_app/screens/admin/payroll/admin_muster_roll_screen.dart';
import 'package:clone_app/screens/admin/attendance_leaves/admin_leave_management_screen.dart';
import 'package:clone_app/screens/admin/employees/admin_employee_master_screen.dart';
import 'package:clone_app/screens/admin/payroll/admin_payroll_screen.dart';
import 'package:clone_app/screens/admin/attendance_leaves/admin_holidays_policies_screen.dart';
import 'package:clone_app/screens/admin/ticketing/admin_ticketing_overview_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;
  int _refreshCounter = 0;

  final List<({String title, String subtitle})> _meta = [
    (
      title: 'Executive Workforce Overview',
      subtitle: 'Real-time key metrics, employee headcounts & daily company snapshot'
    ),
    (
      title: 'Daily Attendance Muster Roll',
      subtitle: 'Live organization-wide check-in logs, punctuality metrics & overrides'
    ),
    (
      title: 'Leave & Absence Management',
      subtitle: 'Review, approve, or reject employee leave applications'
    ),
    (
      title: 'Workforce Master Directory',
      subtitle: 'Official registry of ITDhrms personnel, departments & contacts'
    ),
    (
      title: 'Corporate Payroll & Salary Register',
      subtitle: 'Compensation structures, net pay calculations & downloadable payslips'
    ),
    (
      title: 'Statutory Policies & Holiday Calendar',
      subtitle: 'Annual declared holidays, leave rules & work shift compliance'
    ),
    (
      title: 'ITD Operations & SLA Command Center',
      subtitle: 'Real-time client ticketing pipeline, developer velocity & SLA breach monitoring'
    ),
  ];

  void _triggerRefresh() {
    setState(() {
      _refreshCounter++;
    });
  }

  void _showAddEmployeeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdminAddEmployeeDialog(
        onEmployeeAdded: () {
          _triggerRefresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Employee successfully onboarded to Database!'),
              backgroundColor: AdminColors.statusPresent,
            ),
          );
        },
      ),
    );
  }

  void _showBroadcastDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => BroadcastAnnouncementDialog(
        onPosted: () {
          _triggerRefresh();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Broadcast notice published to all employees!'),
              backgroundColor: AdminColors.primaryBlue,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta[_selectedIndex];

    return Scaffold(
      backgroundColor: AdminColors.background,
      body: Row(
        children: [
          // Left Navigation Drawer
          AdminSidebar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
          ),

          // Right Body Area (Header + Screen)
          Expanded(
            child: Column(
              children: [
                // Top Global Enterprise Header
                AdminHeader(
                  title: meta.title,
                  subtitle: meta.subtitle,
                  onAddEmployee: _showAddEmployeeDialog,
                  onBroadcast: _showBroadcastDialog,
                  onRefresh: _triggerRefresh,
                ),

                // Main Content Screen
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey('screen_$_selectedIndex-$_refreshCounter'),
                    child: _buildCurrentScreen(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return AdminOverviewScreen(
          onNavigate: (index) {
            setState(() => _selectedIndex = index);
          },
          onBroadcast: _showBroadcastDialog,
        );
      case 1:
        return const AdminMusterRollScreen();
      case 2:
        return const AdminLeaveManagementScreen();
      case 3:
        return const AdminEmployeeMasterScreen();
      case 4:
        return const AdminPayrollScreen();
      case 5:
        return const AdminHolidaysPoliciesScreen();
      case 6:
        return const AdminTicketingOverviewScreen();
      default:
        return AdminOverviewScreen(
          onNavigate: (index) {
            setState(() => _selectedIndex = index);
          },
          onBroadcast: _showBroadcastDialog,
        );
    }
  }
}
