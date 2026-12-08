import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/theme/admin_colors.dart';

class AdminOverviewScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final VoidCallback onBroadcast;

  const AdminOverviewScreen({
    super.key,
    required this.onNavigate,
    required this.onBroadcast,
  });

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  bool _isLoading = true;
  List<EmployeeRecord> _employees = [];
  List<LeaveRecord> _pendingLeaves = [];
  List<FeedEntry> _feeds = [];
  int _realPresentCount = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final s = AdminServerpodService();
      final empFuture = s.getEmployees();
      final leavesFuture = s.getPendingApprovals();
      final feedsFuture = s.getFeeds();

      final results = await Future.wait([empFuture, leavesFuture, feedsFuture]);
      final empList = results[0] as List<EmployeeRecord>;
      final leaveList = results[1] as List<LeaveRecord>;
      final feedList = results[2] as List<FeedEntry>;

      int presentCount = 0;
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      for (final e in empList) {
        try {
          final att = await s.getTodayAttendance(employeeCode: e.code, dateStr: todayStr);
          if (att != null && att.inTime != null && att.inTime!.trim().isNotEmpty && att.inTime != '--') {
            presentCount++;
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _employees = empList;
          _pendingLeaves = leaveList;
          _feeds = feedList;
          _realPresentCount = presentCount;
        });
      }
    } catch (e) {
      debugPrint('Error loading admin dashboard: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Calculate department distribution
  Map<String, int> get _deptStats {
    final map = <String, int>{};
    for (final e in _employees) {
      map[e.department] = (map[e.department] ?? 0) + 1;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AdminColors.primaryBlue));
    }

    final totalCount = _employees.length;
    // Approvals count
    final pendingCount = _pendingLeaves.length;
    // Real present today
    final presentCount = _realPresentCount;
    final leaveCount = totalCount > 0 ? (totalCount - presentCount).clamp(0, totalCount) : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1050;
        final isMedium = constraints.maxWidth >= 720;

        final kpiCards = [
          _buildKpiCard(
            title: 'TOTAL WORKFORCE',
            value: totalCount.toString(),
            subtitle: 'Active Staff in ITDhrms',
            icon: Icons.groups_rounded,
            accentColor: AdminColors.primaryBlue,
            bgGradient: const [Color(0xFFEFF6FF), Colors.white],
            onTap: () => widget.onNavigate(3), // To Employee Master
          ),
          _buildKpiCard(
            title: 'PRESENT ON DUTY',
            value: presentCount.toString(),
            subtitle: totalCount > 0
                ? '${((presentCount / totalCount) * 100).round()}% Attendance Today'
                : '0% Attendance Today',
            icon: Icons.check_circle_rounded,
            accentColor: AdminColors.statusPresent,
            bgGradient: const [Color(0xFFECFDF5), Colors.white],
            onTap: () => widget.onNavigate(1), // To Muster Roll
          ),
          _buildKpiCard(
            title: 'ON LEAVE TODAY',
            value: leaveCount.toString(),
            subtitle: totalCount > 0 ? 'Scheduled Absences' : 'No Active Staff',
            icon: Icons.beach_access_rounded,
            accentColor: AdminColors.statusLeave,
            bgGradient: const [Color(0xFFFFFBEB), Colors.white],
            onTap: () => widget.onNavigate(1),
          ),
          _buildKpiCard(
            title: 'PENDING APPROVALS',
            value: pendingCount.toString(),
            subtitle: 'Requires HR Action',
            icon: Icons.pending_actions_rounded,
            accentColor: AdminColors.accentOrange,
            bgGradient: const [Color(0xFFFFF7ED), Colors.white],
            onTap: () => widget.onNavigate(2), // To Leave Hub
          ),
        ];

        final deptWidget = Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Workforce by Department',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AdminColors.textDark,
                          ),
                        ),
                        Text(
                          'Headcount distribution across divisions',
                          style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => widget.onNavigate(3),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                    label: Text('View Directory', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.primaryBlue,
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Department Grid Cards or Empty State
              if (_deptStats.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AdminColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AdminColors.borderLight),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AdminColors.primaryBlue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.people_outline_rounded, size: 28, color: AdminColors.primaryBlue),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Active Staff Members',
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your organization roster is completely clean. Click "+ Add Employee" above to register new team members.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                      ),
                    ],
                  ),
                )
              else
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: _deptStats.entries.map((e) {
                    return Container(
                      width: 220,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AdminColors.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AdminColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _getDeptColor(e.key).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(_getDeptIcon(e.key), color: _getDeptColor(e.key), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.key,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${e.value} Members',
                                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: AdminColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        );

        final pendingApprovalsWidget = Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pending Approvals',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AdminColors.textDark,
                          ),
                        ),
                        Text(
                          '${_pendingLeaves.length} requests awaiting HR decision',
                          style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => widget.onNavigate(2),
                    child: Text(
                      'View All',
                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.primaryBlue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

                      if (_pendingLeaves.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.done_all_rounded, size: 36, color: AdminColors.statusPresent),
                                const SizedBox(height: 10),
                                Text(
                                  'All requests processed!',
                                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                ),
                                Text(
                                  'No pending leaves waiting for approval.',
                                  style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _pendingLeaves.take(3).length,
                          separatorBuilder: (_, __) => const Divider(height: 16, color: AdminColors.borderLight),
                          itemBuilder: (ctx, i) {
                            final req = _pendingLeaves[i];
                            return Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AdminColors.navySidebar,
                                  child: Text(
                                    req.employeeCode.isNotEmpty ? req.employeeCode.substring(0, 2) : 'EM',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            req.employeeCode,
                                            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              req.category,
                                              style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFB45309)),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${req.startDate} to ${req.endDate} (${req.totalDays} Days)',
                                        style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.check_circle_outline_rounded, color: AdminColors.statusPresent, size: 22),
                                      tooltip: 'Approve',
                                      onPressed: () async {
                                        if (req.id != null) {
                                          await AdminServerpodService().approveLeave(req.id!);
                                          _loadDashboardData();
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.highlight_off_rounded, color: AdminColors.statusAbsent, size: 22),
                                      tooltip: 'Reject',
                                      onPressed: () async {
                                        if (req.id != null) {
                                          await AdminServerpodService().rejectLeave(req.id!, 'Declined by HR');
                                          _loadDashboardData();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                    ],
                  ),
                );

        Widget kpiRow;
        if (isWide) {
          kpiRow = Row(
            children: [
              Expanded(child: kpiCards[0]),
              const SizedBox(width: 16),
              Expanded(child: kpiCards[1]),
              const SizedBox(width: 16),
              Expanded(child: kpiCards[2]),
              const SizedBox(width: 16),
              Expanded(child: kpiCards[3]),
            ],
          );
        } else if (isMedium) {
          final cardWidth = (constraints.maxWidth - 56 - 16) / 2;
          kpiRow = Wrap(
            spacing: 16,
            runSpacing: 16,
            children: kpiCards.map((c) => SizedBox(width: cardWidth, child: c)).toList(),
          );
        } else {
          kpiRow = Column(
            children: kpiCards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)).toList(),
          );
        }

        Widget middleSection;
        if (isWide) {
          middleSection = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: deptWidget),
              const SizedBox(width: 24),
              Expanded(flex: 5, child: pendingApprovalsWidget),
            ],
          );
        } else {
          middleSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              deptWidget,
              const SizedBox(height: 24),
              pendingApprovalsWidget,
            ],
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Responsive KPI Stat Cards
              kpiRow,

              const SizedBox(height: 28),

              // Row 2: Department Breakdown & Pending Approvals
              middleSection,

              const SizedBox(height: 28),

              // Row 3: Company Feeds & Announcements
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Company Broadcasts & Announcements',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AdminColors.textDark,
                                ),
                              ),
                              Text(
                                'Official notices communicated to all employees',
                                style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: widget.onBroadcast,
                          icon: const Icon(Icons.campaign, size: 16, color: Colors.white),
                          label: Text('New Announcement', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminColors.navyPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    if (_feeds.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(Icons.campaign_outlined, size: 32, color: AdminColors.textMuted),
                              const SizedBox(height: 8),
                              Text(
                                'No announcements posted yet.',
                                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AdminColors.textMuted),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Click "New Announcement" above to broadcast a notice to staff.',
                                style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: _feeds.take(3).map((f) {
                          return Container(
                            width: 360,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AdminColors.surfaceLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AdminColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: AdminColors.royalIndigo,
                                      child: Text(
                                        f.authorInitials,
                                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            f.author,
                                            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: AdminColors.textDark),
                                          ),
                                          Text(
                                            f.postedTime,
                                            style: GoogleFonts.poppins(fontSize: 10, color: AdminColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  f.content,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textBody, height: 1.4),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required List<Color> bgGradient,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: bgGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accentColor.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AdminColors.textMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AdminColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AdminColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getDeptColor(String dept) {
    final d = dept.toLowerCase();
    if (d.contains('eng')) return const Color(0xFF2563EB);
    if (d.contains('log')) return const Color(0xFFF97316);
    if (d.contains('hr')) return const Color(0xFFEC4899);
    if (d.contains('qa')) return const Color(0xFF10B981);
    if (d.contains('des')) return const Color(0xFF8B5CF6);
    if (d.contains('oper')) return const Color(0xFF0D9488);
    return AdminColors.primaryBlue;
  }

  IconData _getDeptIcon(String dept) {
    final d = dept.toLowerCase();
    if (d.contains('eng')) return Icons.code_rounded;
    if (d.contains('log')) return Icons.local_shipping_rounded;
    if (d.contains('hr')) return Icons.people_outline_rounded;
    if (d.contains('qa')) return Icons.bug_report_outlined;
    if (d.contains('des')) return Icons.palette_outlined;
    if (d.contains('oper')) return Icons.precision_manufacturing_outlined;
    return Icons.business_rounded;
  }
}
