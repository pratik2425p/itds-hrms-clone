import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/attendance_tracker_service.dart';
import 'package:clone_app/services/auth_service.dart';
import 'package:clone_app/services/serverpod_service.dart';
import 'package:clone_app/models/hrms_models.dart';
import 'package:clone_app/models/ticket_models.dart';
import 'package:clone_app/screens/ticketing/ticket_detail_dialog.dart';
import 'package:clone_app/widgets/mark_attendance_dialog.dart';
import 'package:clone_app/widgets/check_out_dialog.dart';
import 'package:clone_app/widgets/apply_leave_dialog.dart';
import 'package:clone_app/widgets/bento/bento_dashboard_section.dart';
import 'package:clone_app/widgets/animations/staggered_reveal.dart';
import 'package:clone_app/widgets/animations/confetti_overlay.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateToScreen;
  final VoidCallback onOpenLeaveDialog;

  const DashboardScreen({
    super.key,
    required this.onNavigateToScreen,
    required this.onOpenLeaveDialog,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<AttendanceRow> _dashboardAttendance;
  List<AttendanceEntry> _rawAttendance = [];
  final List<LeaveSummary> _leaveSummaries = [];
  List<ClientTicket> _recentTickets = [];
  List<HolidayEntry> _upcomingHolidays = [];
  final _searchHistoryController = TextEditingController();
  bool _isLoading = true;

  // View state: 'timeline' or 'timecard'
  String _activeViewMode = 'timeline';
  late final String _selectedMonth;
  final ScrollController _calendarStripScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateFormat('MMMM yyyy').format(DateTime.now());
    _dashboardAttendance = [];
    _loadLiveBackendData();
    AttendanceTrackerService().addListener(_onTrackerChanged);
  }

  @override
  void dispose() {
    AttendanceTrackerService().removeListener(_onTrackerChanged);
    _searchHistoryController.dispose();
    _calendarStripScrollController.dispose();
    super.dispose();
  }

  void _onTrackerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadLiveBackendData() async {
    setState(() => _isLoading = true);
    try {
      final serverpod = ServerpodService();
      final empCode = AuthService().employeeCode;

      // Attendance
      final attendance = await serverpod.getAttendanceHistory(employeeCode: empCode);
      _rawAttendance = attendance;
      if (attendance.isNotEmpty) {
        _dashboardAttendance = attendance.take(8).map((e) {
          final isPresent = e.status.toLowerCase() == 'present';
          return AttendanceRow(
            status: e.status,
            date: e.date,
            inTime: e.inTime ?? '--:--',
            outTime: e.outTime ?? '--:--',
            workingHrs: e.workingHours ?? '--:--',
            statusColor: isPresent ? const Color(0xFF10B981) : const Color(0xFFEF4444),
          );
        }).toList();
      } else {
        _dashboardAttendance = [];
      }

      // Leave Summaries
      final leaveSummaries = await serverpod.getLeaveSummaries(employeeCode: empCode);
      if (leaveSummaries.isNotEmpty) {
        _leaveSummaries.clear();
        _leaveSummaries.addAll(leaveSummaries);
      }

      // Holidays
      final holidays = await serverpod.getHolidays();
      if (holidays.isNotEmpty) {
        _upcomingHolidays = holidays.take(3).toList();
      }

      // Tickets
      final tickets = await serverpod.getTickets();
      if (tickets.isNotEmpty) {
        _recentTickets = tickets.take(3).toList();
      }
    } catch (e) {
      debugPrint('Error loading dashboard backend data: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openMarkAttendance() {
    showDialog(
      context: context,
      builder: (ctx) => MarkAttendanceDialog(
        onAttendanceMarked: () {
          _loadLiveBackendData();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attendance marked successfully for today!'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        },
      ),
    );
  }

  void _openCheckOut() {
    showDialog(
      context: context,
      builder: (ctx) => CheckOutDialog(
        onCheckedOut: () {
          _loadLiveBackendData();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Shift completed & check-out logged!'),
              backgroundColor: Color(0xFF1E3A8A),
            ),
          );
        },
      ),
    );
  }

  void _openApplyLeave() {
    showDialog(
      context: context,
      builder: (ctx) => ApplyLeaveDialog(
        onSubmitted: () {
          _loadLiveBackendData();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Leave application submitted for approval!'),
              backgroundColor: Color(0xFF1E3A8A),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final tracker = AttendanceTrackerService();

    if (_isLoading) {
      return Container(
        color: const Color(0xFFF8FAFC),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
        ),
      );
    }

    return Container(
      color: const Color(0xFFF8FAFC),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 26, 32, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. PAGE HEADER (Title + Search / Month Picker / Add Time Off)
            StaggeredReveal(
              delay: Duration.zero,
              child: _buildPageHeader(context),
            ),

            const SizedBox(height: 24),

            // 2. SMART BENTO-GRID DASHBOARD (Sun-Horizon, Focus Mode, Leave Wallet, Team Pulse & Payslip)
            StaggeredReveal(
              delay: const Duration(milliseconds: 60),
              child: BentoDashboardSection(
                leaveSummaries: _leaveSummaries,
                onPunchIn: () {
                  _openMarkAttendance();
                  ConfettiOverlay.show(context);
                },
                onCheckOut: _openCheckOut,
                onApplyLeave: () {
                  _openApplyLeave();
                  ConfettiOverlay.show(context);
                },
                onViewDirectory: () => widget.onNavigateToScreen(2),
                onDownloadPayslip: () {
                  ConfettiOverlay.show(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Salary voucher downloaded (October 2026.pdf)!'),
                      backgroundColor: Color(0xFF1E3A8A),
                    ),
                  );
                },
                onOpenPayroll: () => widget.onNavigateToScreen(5),
              ),
            ),

            const SizedBox(height: 26),

            // 3. EMPLOYEE DETAILS CARD + 2x2 KPI STAT METRICS
            StaggeredReveal(
              delay: const Duration(milliseconds: 120),
              child: _buildEmployeeDetailsAndKpiSection(auth, tracker),
            ),

            const SizedBox(height: 24),

            // 4. MONTHLY ATTENDANCE STREAK / CALENDAR STRIP
            StaggeredReveal(
              delay: const Duration(milliseconds: 180),
              child: _buildMonthlyAttendanceStrip(tracker),
            ),

            const SizedBox(height: 24),

            // 5. ATTENDANCE HISTORY (TIMECARD / TIMELINE VIEW)
            StaggeredReveal(
              delay: const Duration(milliseconds: 240),
              child: _buildAttendanceHistorySection(tracker),
            ),

            const SizedBox(height: 24),

            // 6. COMPLEMENTARY SECTION: Active Tickets & Operations
            StaggeredReveal(
              delay: const Duration(milliseconds: 300),
              child: _buildBottomOperationsSection(),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // 1. PAGE HEADER (Exact Dribbble Style)
  // =========================================================================
  Widget _buildPageHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Human Resource',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Track employee attendance accurately and manage time effortlessly.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),

        // Action Controls
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Refresh Button
            InkWell(
              onTap: _loadLiveBackendData,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Center(
                  child: Icon(
                    Icons.refresh_rounded,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Month Selector Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _selectedMonth,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                ],
              ),
            ),

          ],
        ),
      ],
    );
  }

  // =========================================================================
  // 2. EXECUTIVE KPI PERFORMANCE STRIP (Non-repetitive)
  // =========================================================================
  Widget _buildEmployeeDetailsAndKpiSection(
    AuthService auth,
    AttendanceTrackerService tracker,
  ) {
    return _buildKpiMetricsStrip(tracker);
  }



  // --- Executive 4-Card KPI Performance Strip (Dynamic) ---
  Widget _buildKpiMetricsStrip(AttendanceTrackerService tracker) {
    final totalLogged = _rawAttendance.where((a) {
      final s = a.status.toLowerCase();
      return s == 'present' || s == 'half day';
    }).length + (tracker.isCheckedIn ? 1 : 0);

    final totalRecords = _rawAttendance.length + (tracker.isCheckedIn ? 1 : 0);
    final String attendanceRate;
    if (totalRecords == 0) {
      attendanceRate = '0.0%';
    } else {
      final rate = (totalLogged / totalRecords) * 100.0;
      attendanceRate = '${rate.toStringAsFixed(1)}%';
    }

    final String avgIn;
    final String avgInSuffix;
    if (tracker.inTime != null && tracker.inTime!.isNotEmpty) {
      avgIn = tracker.inTime!;
      avgInSuffix = 'today in-time';
    } else if (_rawAttendance.isNotEmpty) {
      final firstWithIn = _rawAttendance.where((a) => a.inTime != null && a.inTime!.isNotEmpty).firstOrNull;
      avgIn = firstWithIn?.inTime ?? '--:--';
      avgInSuffix = 'last in-time';
    } else {
      avgIn = '--:--';
      avgInSuffix = 'not clocked in';
    }

    final activeOvertime = tracker.netWorkingMinutes > 480
        ? '${tracker.netWorkingMinutes - 480} mins'
        : '0 mins';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 900;
        final cards = [
          _buildDribbbleKpiCard(
            title: 'Attendance Rate',
            primaryValue: attendanceRate,
            suffix: totalRecords == 0 ? 'no logs yet' : 'on-time',
            icon: Icons.verified_user_rounded,
            iconColor: const Color(0xFF10B981),
          ),
          _buildDribbbleKpiCard(
            title: 'Total Logged Days',
            primaryValue: '$totalLogged',
            suffix: 'days YTD',
            icon: Icons.calendar_month_rounded,
            iconColor: const Color(0xFF1E3A8A),
          ),
          _buildDribbbleKpiCard(
            title: 'Avg Daily In-Time',
            primaryValue: avgIn,
            suffix: avgInSuffix,
            icon: Icons.alarm_on_rounded,
            iconColor: const Color(0xFF3B82F6),
          ),
          _buildDribbbleKpiCard(
            title: 'Shift Overtime',
            primaryValue: activeOvertime,
            suffix: 'logged today',
            icon: Icons.timer_outlined,
            iconColor: const Color(0xFFD97706),
          ),
        ];

        if (isNarrow) {
          return Column(
            children: [
              Row(children: [Expanded(child: cards[0]), const SizedBox(width: 14), Expanded(child: cards[1])]),
              const SizedBox(height: 14),
              Row(children: [Expanded(child: cards[2]), const SizedBox(width: 14), Expanded(child: cards[3])]),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 14),
            Expanded(child: cards[1]),
            const SizedBox(width: 14),
            Expanded(child: cards[2]),
            const SizedBox(width: 14),
            Expanded(child: cards[3]),
          ],
        );
      },
    );
  }

  Widget _buildDribbbleKpiCard({
    required String title,
    required String primaryValue,
    required String suffix,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      primaryValue,
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      suffix,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<int, String> _buildMonthStatusMap() {
    final map = <int, String>{};
    final now = DateTime.now();
    for (final row in _rawAttendance) {
      try {
        DateTime? dt;
        if (row.date.contains('-')) {
          final parts = row.date.split('-');
          if (parts[0].length == 4) {
            dt = DateTime.parse(row.date);
          } else if (parts.length >= 3 && parts[2].length == 4) {
            dt = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          }
        }
        if (dt != null && dt.month == now.month && dt.year == now.year) {
          map[dt.day] = row.status;
        }
      } catch (_) {}
    }
    if (AttendanceTrackerService().isCheckedIn) {
      map[now.day] = 'Present';
    }
    return map;
  }

  // =========================================================================
  // 3. MONTHLY ATTENDANCE STREAK / CALENDAR STRIP (Exact Dribbble Style)
  // =========================================================================
  Widget _buildMonthlyAttendanceStrip(AttendanceTrackerService tracker) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Attendance Title + Colored Legend
          Row(
            children: [
              Text(
                'Attendance',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              // Legend
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _buildLegendItem(const Color(0xFF10B981), 'Present'),
                  _buildLegendItem(const Color(0xFFF97316), 'Late'),
                  _buildLegendItem(const Color(0xFFEF4444), 'Half Day', isRing: true),
                  _buildLegendItem(const Color(0xFF8B5CF6), 'Day Off'),
                  _buildLegendItem(const Color(0xFFEC4899), 'Holiday'),
                  _buildLegendItem(const Color(0xFFCBD5E1), 'Weekend'),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Horizontal Date Badges Strip (Day 01 to End of Month)
          Builder(
            builder: (context) {
              final now = DateTime.now();
              final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
              final statusMap = _buildMonthStatusMap();

              return SizedBox(
                height: 70,
                child: ListView.separated(
                  controller: _calendarStripScrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: daysInMonth,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (ctx, index) {
                    final dayInt = index + 1;
                    final dayNumber = dayInt.toString().padLeft(2, '0');
                    final dayDate = DateTime(now.year, now.month, dayInt);
                    final isWeekend = dayDate.weekday == DateTime.saturday || dayDate.weekday == DateTime.sunday;
                    final status = statusMap[dayInt]?.toLowerCase();

                    final isPresent = status == 'present';
                    final isLate = status == 'late';
                    final isHalfDay = status == 'half day';
                    final isDayOff = status == 'day off' || status == 'weekly off';
                    final isHoliday = status == 'holiday';

                    return Column(
                      children: [
                        // Day Number
                        Text(
                          dayNumber,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: dayInt == now.day ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Circular Status Icon
                        if (isPresent)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else if (isLate)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF97316),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.access_time_filled_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else if (isHalfDay)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFEF4444),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          )
                        else if (isHoliday)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEC4899),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else if (isDayOff)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFF8B5CF6),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.beach_access_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else if (isWeekend)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                          )
                        else
                          // Unpunched clean neutral circle
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: dayInt == now.day ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: dayInt == now.day ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, {bool isRing = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isRing ? Colors.white : color,
            shape: BoxShape.circle,
            border: isRing ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // 4. ATTENDANCE HISTORY (TIMELINE & TIMECARD VIEW - Exact Dribbble Style)
  // =========================================================================
  Widget _buildAttendanceHistorySection(AttendanceTrackerService tracker) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title & Action
          Row(
            children: [
              Text(
                'Attendance History',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              // Refresh Button
              InkWell(
                onTap: _loadLiveBackendData,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.refresh_rounded,
                      size: 15,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Download Report Button
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Monthly attendance report downloaded!'),
                      backgroundColor: Color(0xFF1E3A8A),
                    ),
                  );
                },
                icon: const Icon(Icons.download_rounded, size: 14),
                label: Text(
                  'Download Report',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Sub-Bar: [Timecard | Timeline] Toggle on Left + Search & Filters on Right
          Row(
            children: [
              // Toggle: [Timecard] [Timeline] Floating Pill Dock
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF091124),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildViewToggleButton(
                      icon: Icons.access_time_rounded,
                      label: 'Timecard',
                      isSelected: _activeViewMode == 'timecard',
                      onTap: () => setState(() => _activeViewMode = 'timecard'),
                    ),
                    _buildViewToggleButton(
                      icon: Icons.timeline_rounded,
                      label: 'Timeline',
                      isSelected: _activeViewMode == 'timeline',
                      onTap: () => setState(() => _activeViewMode = 'timeline'),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Search Input
              SizedBox(
                width: 170,
                height: 38,
                child: TextField(
                  controller: _searchHistoryController,
                  style: GoogleFonts.poppins(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Search history...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF94A3B8),
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: Color(0xFF94A3B8),
                    ),
                    contentPadding: EdgeInsets.zero,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Color(0xFF1E3A8A)),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Filter Pill
              _buildFilterPill(icon: Icons.filter_list_rounded, label: 'Filter'),

              const SizedBox(width: 8),

              // Sort Pill
              _buildFilterPill(icon: Icons.swap_vert_rounded, label: 'Sort'),
            ],
          ),

          const SizedBox(height: 20),

          // Main View Content: Either Visual Timeline or Tabular Timecard
          if (_activeViewMode == 'timeline')
            _buildVisualTimelineView(tracker)
          else
            _buildTabularTimecardView(),
        ],
      ),
    );
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      elevation: isSelected ? 2 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        hoverColor: Colors.white.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? const Color(0xFF1E3A8A) : Colors.white70,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF1E3A8A) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill({required IconData icon, required String label}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: const Color(0xFF64748B)),
              const SizedBox(width: 5),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Visual Schedule Timeline (Gantt Chart as in Dribbble reference) ---
  Widget _buildVisualTimelineView(AttendanceTrackerService tracker) {
    final hours = [
      '10:00 am',
      '11:00 am',
      '12:00 pm',
      '01:00 pm',
      '02:00 pm',
      '03:00 pm',
      '04:00 pm',
      '05:00 pm',
      '06:00 pm',
      '07:00 pm',
      '08:00 pm',
      '09:00 pm',
    ];

    // Live days schedule
    final days = <({String breakHrs, String date, String day, bool hasOt, String inTime, String outTime, String workHrs})>[];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 840),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hours Header
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      'Date',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  ...hours.map(
                    (h) => Container(
                      width: 58,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        h,
                        style: GoogleFonts.poppins(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),

            // Timeline Rows or Empty State
            if (days.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No shift records found for this period',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ),
              )
            else
              ...days.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      // Date block: "[Mon] 26 Oct 2026"
                      SizedBox(
                        width: 140,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.day,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.date,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Green Shift Bar (Exact Dribbble Style)
                      Container(
                        width: 320,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                          border: const Border(
                            left: BorderSide(color: Color(0xFF10B981), width: 3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.inTime} - ${item.outTime}',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Work: ${item.workHrs} • Break: ${item.breakHrs}',
                              style: GoogleFonts.poppins(
                                fontSize: 9.5,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Striped Break Container
                      Container(
                        width: 90,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Center(
                          child: Text(
                            'Break',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      // Overtime badge
                      if (item.hasOt)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFFEDD5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 12,
                                color: Color(0xFFEA580C),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Overtime',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFEA580C),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // --- Tabular Timecard View (Alternative clean table) ---
  Widget _buildTabularTimecardView() {
    if (_dashboardAttendance.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Center(
          child: Text(
            'No attendance history recorded yet.',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF94A3B8)),
          ),
        ),
      );
    }

    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.6),
        1: FlexColumnWidth(2.0),
        2: FlexColumnWidth(2.0),
        3: FlexColumnWidth(2.2),
        4: FlexColumnWidth(1.8),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
          ),
          children: [
            _timecardHeader('DATE'),
            _timecardHeader('IN TIME'),
            _timecardHeader('OUT TIME'),
            _timecardHeader('WORKING HRS'),
            _timecardHeader('STATUS'),
          ],
        ),
        ..._dashboardAttendance.map(
          (row) => TableRow(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFF8FAFC), width: 1)),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Text(
                  row.date,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Text(
                  row.inTime,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Text(
                  row.outTime,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Text(
                  row.workingHrs,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: row.statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    row.status.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: row.statusColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timecardHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF64748B),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // =========================================================================
  // 5. BOTTOM OPERATIONS: Office Tickets & Holidays & Shift Punching
  // =========================================================================
  Widget _buildBottomOperationsSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 950;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Recent Tickets
              Expanded(
                flex: 6,
                child: _buildRecentTicketsCard(),
              ),
              const SizedBox(width: 20),
              // Right: Holidays & Quick Punch
              Expanded(
                flex: 4,
                child: _buildHolidaysAndPunchCard(),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              _buildRecentTicketsCard(),
              const SizedBox(height: 20),
              _buildHolidaysAndPunchCard(),
            ],
          );
        }
      },
    );
  }

  Widget _buildRecentTicketsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                size: 18,
                color: Color(0xFF0D9488),
              ),
              const SizedBox(width: 8),
              Text(
                'Recent Support Tickets',
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => widget.onNavigateToScreen(11),
                child: Text(
                  'Manage Desk ➔',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0D9488),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_recentTickets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No open tickets. All requests resolved!',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _recentTickets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final t = _recentTickets[i];
                return InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => TicketDetailDialog(
                        ticketId: t.id,
                        onTicketUpdated: _loadLiveBackendData,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: t.priorityColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            t.ticketNumber,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: t.priorityColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'Client: ${t.clientName} • Stage: ${t.currentStageName}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Color(0xFF94A3B8),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHolidaysAndPunchCard() {
    final tracker = AttendanceTrackerService();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.018),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.speed_rounded,
                size: 18,
                color: Color(0xFF1E3A8A),
              ),
              const SizedBox(width: 8),
              Text(
                'Shift Operations',
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Direct Punch Control Widget
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tracker.isCheckedIn ? 'ACTIVE SHIFT' : 'SHIFT SCHEDULED',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: tracker.isCheckedIn
                            ? const Color(0xFF10B981)
                            : const Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tracker.isCheckedIn
                          ? (tracker.workingHours ?? '03:27 Hrs')
                          : '09:30 AM - 06:30 PM',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (tracker.isCheckedIn && !tracker.isCheckedOut)
                  ElevatedButton(
                    onPressed: _openCheckOut,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'End Shift',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else if (tracker.isCheckedIn && tracker.isCheckedOut)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Completed',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: _openMarkAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Punch In',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Upcoming Holidays List
          Text(
            'Upcoming Holidays',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          ..._upcomingHolidays.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      h.date,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB45309),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      h.name,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
