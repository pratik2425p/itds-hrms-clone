import 'package:flutter/material.dart';
import 'package:clone_app/screens/expenses/expense_claims_screen.dart';
import 'package:clone_app/screens/onboarding/onboarding_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_colors.dart';
import 'models/hrms_models.dart';
import 'services/auth_service.dart';
import 'services/attendance_tracker_service.dart';
import 'package:flutter/services.dart';
import 'widgets/sidebar_navigation.dart';
import 'widgets/header_banner.dart';
import 'widgets/mark_attendance_dialog.dart';
import 'widgets/check_out_dialog.dart';
import 'widgets/profile_menu_popup.dart';
import 'widgets/apply_leave_dialog.dart';
import 'widgets/command_palette_dialog.dart';
import 'widgets/floating_action_dock.dart';
import 'screens/screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService().init();
  runApp(const LogiLeadPortalApp());
}

typedef QuikchexPortalApp = LogiLeadPortalApp;

class LogiLeadPortalApp extends StatefulWidget {
  const LogiLeadPortalApp({super.key});

  @override
  State<LogiLeadPortalApp> createState() => _LogiLeadPortalAppState();
}

class _LogiLeadPortalAppState extends State<LogiLeadPortalApp> {
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _authService.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _authService.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITD - Enterprise Workforce & Operations Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.scaffoldBg,
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryOrange,
          primary: AppColors.primaryOrange,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: _authService.isLoggedIn
          ? const MainPortalScreen()
          : LoginScreen(onLoginSuccess: () => setState(() {})),
    );
  }
}

class MainPortalScreen extends StatefulWidget {
  const MainPortalScreen({super.key});

  @override
  State<MainPortalScreen> createState() => _MainPortalScreenState();
}

class _MainPortalScreenState extends State<MainPortalScreen> {
  int _selectedNavIndex = 0;
  bool _isProfileMenuOpen = false;
  Employee? _selectedProfileEmployee;

  @override
  void initState() {
    super.initState();
    AttendanceTrackerService().initTodayAttendance(AuthService().employeeCode);
  }

  void _onNavigate(int index) {
    setState(() {
      _selectedNavIndex = index;
      _isProfileMenuOpen = false;
    });
  }

  void _showMarkAttendanceDialog() {
    showDialog(
      context: context,
      builder: (ctx) => MarkAttendanceDialog(
        onAttendanceMarked: () {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attendance marked successfully for today!'),
              backgroundColor: AppColors.presentGreen,
            ),
          );
        },
      ),
    );
  }

  void _showCheckOutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => CheckOutDialog(
        onCheckedOut: () {
          setState(() {});
        },
      ),
    );
  }

  void _showApplyLeaveDialog() {
    showDialog(
      context: context,
      builder: (ctx) => ApplyLeaveDialog(
        onSubmitted: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Leave application submitted for approval!'),
              backgroundColor: AppColors.primaryOrange,
            ),
          );
        },
      ),
    );
  }

  void _showCommandPalette() {
    CommandPaletteDialog.show(
      context,
      onMarkAttendance: _showMarkAttendanceDialog,
      onCheckOut: _showCheckOutDialog,
      onRequestLeave: _showApplyLeaveDialog,
      onRegularize: () => _onNavigate(6),
      onDownloadPayslip: _handleDownloadPayslip,
      onRaiseTicket: () => _onNavigate(6),
      onNavigate: _onNavigate,
    );
  }

  void _handleDownloadPayslip() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Official salary voucher (October 2026.pdf) downloaded!'),
        backgroundColor: Color(0xFF1E3A8A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _showCommandPalette,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _showCommandPalette,
      },
      child: FocusScope(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          drawer: isDesktop
              ? null
              : Drawer(
                  child: SidebarNavigation(
                    selectedIndex: _selectedNavIndex,
                    onDestinationSelected: (index) {
                      _onNavigate(index);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
          body: Stack(
            children: [
              Row(
                children: [
                  if (isDesktop)
                    // Enterprise Sidebar Navigation
                    SidebarNavigation(
                      selectedIndex: _selectedNavIndex,
                      onDestinationSelected: _onNavigate,
                    ),

                  // Main Application View
                  Expanded(
                    child: Column(
                      children: [
                        // Dynamic Modern Header
                        Row(
                          children: [
                            if (!isDesktop)
                              Builder(
                                builder: (ctx) => Container(
                                  color: Colors.white,
                                  padding: const EdgeInsets.only(left: 8),
                                  child: IconButton(
                                    icon: const Icon(Icons.menu_rounded, color: AppColors.textDark),
                                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                                    tooltip: 'Menu',
                                  ),
                                ),
                              ),
                            Expanded(child: _buildHeaderBanner()),
                          ],
                        ),

                        // Screen Body
                        Expanded(
                          child: _buildCurrentScreen(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Profile Menu Dropdown Overlay
              if (_isProfileMenuOpen)
                Positioned(
                  top: 64,
                  right: 24,
                  child: ProfileMenuPopup(
                    onSignOut: () {
                      setState(() => _isProfileMenuOpen = false);
                      AuthService().logout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Signed out successfully')),
                      );
                    },
                    onNotificationSettings: () {
                      setState(() => _isProfileMenuOpen = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notification Settings opened')),
                      );
                    },
                    onHelpCenter: () {
                      setState(() => _isProfileMenuOpen = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Help Center opened')),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    switch (_selectedNavIndex) {
      case 0:
        return HeaderBanner(
          title: 'Dashboard Overview',
          subtitle: 'Welcome back, ${AuthService().displayName} • Have a productive shift!',
          isDashboard: true,
          onMarkAttendance: _showMarkAttendanceDialog,
          onCheckOut: _showCheckOutDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () {
            setState(() {
              _isProfileMenuOpen = !_isProfileMenuOpen;
            });
          },
        );
      case 1:
        return HeaderBanner(
          title: 'Approvals & Requests',
          subtitle: 'Review team approval requests and notifications.',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 2:
        return HeaderBanner(
          title: 'Employee Directory',
          subtitle: 'Employee personal details are noted under this section.',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 3:
        return HeaderBanner(
          title: 'Employee Profile',
          subtitle: 'Employee details can be mentioned under this section.',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 4:
        return HeaderBanner(
          title: 'Milestones & Celebrations',
          subtitle: 'Celebrate company achievements, birthdays, and work anniversaries.',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 5:
        return HeaderBanner(
          title: 'Roster Record',
          subtitle: 'Employee Roster records must be noted under this section',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 6:
        return HeaderBanner(
          title: 'Attendance Record',
          subtitle: 'Employee Attendance records must be noted under this section',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 7:
        return HeaderBanner(
          title: 'Holidays & Company Policies',
          subtitle: 'Official corporate holidays, rules, and workplace policies published by ITDhrms HR Operations',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 8:
        return HeaderBanner(
          title: 'My Leave Applications',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 9:
        return HeaderBanner(
          title: 'Calendar',
          subtitle: 'Comprehensive Calendar View of Company-Wide Events',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 10:
        return HeaderBanner(
          title: 'My Salary & Payslips',
          subtitle: 'Monthly Compensation Breakdown & Official Payslip Vouchers',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      case 11:
        return HeaderBanner(
          title: 'ITD Case Management & Ticketing',
          subtitle: 'Intelligent Technology Development • End-to-End Resolution Workflow & Activity Timers',
          onBack: () => _onNavigate(0),
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
      default:
        return HeaderBanner(
          title: 'Dashboard',
          isDashboard: true,
          onMarkAttendance: _showMarkAttendanceDialog,
          onRequestLeave: _showApplyLeaveDialog,
          onRegularization: () => _onNavigate(6),
          onManageProfile: () => _onNavigate(3),
          onProfileTap: () => setState(() => _isProfileMenuOpen = !_isProfileMenuOpen),
        );
    }
  }

  Widget _buildCurrentScreen() {
    switch (_selectedNavIndex) {
      case 0:
        return DashboardScreen(
          onNavigateToScreen: _onNavigate,
          onOpenLeaveDialog: _showApplyLeaveDialog,
        );
      case 1:
        return ApprovalsScreen(onBack: () => _onNavigate(0));
      case 2:
        return EmployeeDirectoryScreen(
          onSelectEmployeeForProfile: (emp) {
            setState(() {
              _selectedProfileEmployee = emp;
              _selectedNavIndex = 3;
            });
          },
        );
      case 3:
        return EmployeeProfileScreen(employee: _selectedProfileEmployee);
      case 4:
        return const CalendarScreen();
      case 5:
        return const RosterRecordScreen();
      case 6:
        return const AttendanceRecordScreen();
      case 7:
        return const GeneralInfoScreen();
      case 8:
        return LeaveApplicationsScreen(onOpenApplyLeave: _showApplyLeaveDialog);
      case 9:
        return const CalendarScreen();
      case 10:
        return const MyPayslipScreen();
      case 11:
        return TicketingScreen(currentUserCode: AuthService().employeeCode);
      case 16:
        return const ExpenseClaimsScreen();
      case 17:
        return const OnboardingScreen();
      case 12:
        if (AuthService().role.toLowerCase() != 'admin') {
          return DashboardScreen(
            onNavigateToScreen: _onNavigate,
            onOpenLeaveDialog: _showApplyLeaveDialog,
          );
        }
        return ClientPortalScreen(
          onBackToInternal: () => _onNavigate(11),
        );
      case 13:
        if (AuthService().role.toLowerCase() != 'admin') {
          return DashboardScreen(
            onNavigateToScreen: _onNavigate,
            onOpenLeaveDialog: _showApplyLeaveDialog,
          );
        }
        return const AdminMainScreen();
      default:
        return DashboardScreen(
          onNavigateToScreen: _onNavigate,
          onOpenLeaveDialog: _showApplyLeaveDialog,
        );
    }
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(
            'ITD ENTERPRISE WORKFORCE & IT OPERATIONS • ALL RIGHTS RESERVED © 2026',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.presentGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Live Cloud Sync Connected • v2.5.0',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
