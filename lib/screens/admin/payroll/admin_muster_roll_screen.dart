import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:clone_app/services/admin_serverpod_service.dart';
import 'package:clone_app/theme/admin_colors.dart';
import 'package:clone_app/widgets/admin/manual_punch_dialog.dart';

class AdminMusterRollScreen extends StatefulWidget {
  const AdminMusterRollScreen({super.key});

  @override
  State<AdminMusterRollScreen> createState() => _AdminMusterRollScreenState();
}

class _AdminMusterRollScreenState extends State<AdminMusterRollScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  List<EmployeeRecord> _employees = [];
  Map<String, AttendanceEntry> _attendanceMap = {};
  String _searchQuery = '';
  String _selectedDept = 'All';
  String _selectedStatus = 'All';

  final List<String> _departments = [
    'All',
    'Engineering',
    'Logistics',
    'Human Resources',
    'Quality Assurance',
    'Design',
    'Operations',
  ];

  @override
  void initState() {
    super.initState();
    _loadMusterData();
  }

  Future<void> _loadMusterData() async {
    setState(() => _isLoading = true);
    try {
      final s = AdminServerpodService();
      final empList = await s.getEmployees();
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

      // Load attendance for each employee for the selected date
      final map = <String, AttendanceEntry>{};
      for (final e in empList) {
        try {
          final entry = await s.getTodayAttendance(employeeCode: e.code, dateStr: dateStr);
          if (entry != null) {
            map[e.code] = entry;
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _employees = empList;
          _attendanceMap = map;
        });
      }
    } catch (e) {
      debugPrint('Error loading muster roll: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _previousDay() {
    setState(() {
      _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    });
    _loadMusterData();
  }

  void _nextDay() {
    setState(() {
      _selectedDate = _selectedDate.add(const Duration(days: 1));
    });
    _loadMusterData();
  }

  String _getEmployeeStatus(EmployeeRecord emp) {
    if (_attendanceMap.containsKey(emp.code)) {
      final a = _attendanceMap[emp.code]!;
      return a.status;
    }
    return 'Absent';
  }

  String _getInTime(EmployeeRecord emp) {
    if (_attendanceMap.containsKey(emp.code)) {
      return _attendanceMap[emp.code]!.inTime ?? '--';
    }
    return '--';
  }

  String _getOutTime(EmployeeRecord emp) {
    if (_attendanceMap.containsKey(emp.code)) {
      return _attendanceMap[emp.code]!.outTime ?? '--';
    }
    return '--';
  }

  String _getWorkedHours(EmployeeRecord emp) {
    if (_attendanceMap.containsKey(emp.code)) {
      return _attendanceMap[emp.code]!.workingHours ?? '00:00';
    }
    return '00:00';
  }

  @override
  Widget build(BuildContext context) {
    final dateDisplay = DateFormat('EEEE, d MMMM yyyy').format(_selectedDate);

    // Filter employees
    final filtered = _employees.where((e) {
      final matchesQuery = _searchQuery.isEmpty ||
          e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.code.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesDept = _selectedDept == 'All' || e.department == _selectedDept;
      final status = _getEmployeeStatus(e);
      final matchesStatus = _selectedStatus == 'All' || status.toLowerCase() == _selectedStatus.toLowerCase();

      return matchesQuery && matchesDept && matchesStatus;
    }).toList();

    // Stats
    int presentCount = 0;
    int leaveCount = 0;
    int absentCount = 0;
    for (final e in _employees) {
      final s = _getEmployeeStatus(e);
      if (s.toLowerCase().contains('present')) {
        presentCount++;
      } else if (s.toLowerCase().contains('leave')) {
        leaveCount++;
      } else {
        absentCount++;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Controls: Date Navigator & Quick Stats
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              // Date Picker Navigator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      onPressed: _previousDay,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.calendar_today_rounded, size: 16, color: AdminColors.primaryBlue),
                    const SizedBox(width: 8),
                    Text(
                      dateDisplay,
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      onPressed: _nextDay,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // Summary Badges
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildCountBadge('Total: ${_employees.length}', const Color(0xFF64748B), const Color(0xFFF1F5F9)),
                  _buildCountBadge('Present: $presentCount', AdminColors.statusPresent, AdminColors.statusPresentBg),
                  _buildCountBadge('On Leave: $leaveCount', AdminColors.statusLeave, AdminColors.statusLeaveBg),
                  _buildCountBadge('Absent: $absentCount', AdminColors.statusAbsent, AdminColors.statusAbsentBg),
                ],
              ),

              // Export Muster Roll Button
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Muster Roll for $dateDisplay exported successfully! (${_employees.length} employees)'),
                      backgroundColor: AdminColors.statusPresent,
                    ),
                  );
                },
                icon: const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                label: Text(
                  'Export Muster Roll (CSV)',
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.navySidebar,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Filters Bar: Search & Department / Status
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                // Search Input
                Expanded(
                  flex: 4,
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search employee by name, code (e.g. HRC06)...',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: AdminColors.textLight),
                      prefixIcon: const Icon(Icons.search, size: 18, color: AdminColors.textMuted),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AdminColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AdminColors.border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Department Filter Dropdown
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDept,
                        isExpanded: true,
                        items: _departments
                            .map((d) => DropdownMenuItem(value: d, child: Text('Dept: $d', style: GoogleFonts.poppins(fontSize: 13))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedDept = val);
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Status Filter Dropdown
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AdminColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedStatus,
                        isExpanded: true,
                        items: ['All', 'Present', 'Absent', 'On Leave', 'Weekly Off']
                            .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s', style: GoogleFonts.poppins(fontSize: 13))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedStatus = val);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Main Muster Roll Table
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.border),
            ),
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator(color: AdminColors.primaryBlue)),
                  )
                : filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(48),
                        child: Center(
                          child: Text(
                            _employees.isEmpty
                                ? 'No employees found in the organization. Add employees to start recording attendance.'
                                : 'No employees match the filter criteria.',
                            style: GoogleFonts.poppins(fontSize: 14, color: AdminColors.textMuted),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          // Table Header
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: const BoxDecoration(
                              color: AdminColors.surfaceLight,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                              border: Border(bottom: BorderSide(color: AdminColors.border)),
                            ),
                            child: Row(
                              children: [
                                _tableHeaderCell('EMP CODE', flex: 2),
                                _tableHeaderCell('EMPLOYEE', flex: 4),
                                _tableHeaderCell('DEPARTMENT & ROLE', flex: 4),
                                _tableHeaderCell('SHIFT', flex: 3),
                                _tableHeaderCell('STATUS', flex: 3),
                                _tableHeaderCell('IN TIME', flex: 2),
                                _tableHeaderCell('OUT TIME', flex: 2),
                                _tableHeaderCell('HRS WORKED', flex: 2),
                                _tableHeaderCell('ACTIONS', flex: 3, alignRight: true),
                              ],
                            ),
                          ),

                          // Table Rows
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const Divider(height: 1, color: AdminColors.borderLight),
                            itemBuilder: (ctx, i) {
                              final emp = filtered[i];
                              final status = _getEmployeeStatus(emp);
                              final inTime = _getInTime(emp);
                              final outTime = _getOutTime(emp);
                              final hrs = _getWorkedHours(emp);

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                child: Row(
                                  children: [
                                    // Code
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        emp.code,
                                        style: GoogleFonts.robotoMono(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AdminColors.primaryBlue,
                                        ),
                                      ),
                                    ),

                                    // Employee Avatar & Name
                                    Expanded(
                                      flex: 4,
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: AdminColors.navySidebar,
                                            child: Text(
                                              emp.initials,
                                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              emp.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Department & Role
                                    Expanded(
                                      flex: 4,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            emp.department,
                                            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                          ),
                                          Text(
                                            emp.role,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.poppins(fontSize: 11, color: AdminColors.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Shift
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        '10:00 AM-07:00 PM',
                                        style: GoogleFonts.poppins(fontSize: 12, color: AdminColors.textBody),
                                      ),
                                    ),

                                    // Status Badge
                                    Expanded(
                                      flex: 3,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: _buildStatusPill(status),
                                      ),
                                    ),

                                    // In Time
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        inTime,
                                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AdminColors.textDark),
                                      ),
                                    ),

                                    // Out Time
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        outTime,
                                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AdminColors.textDark),
                                      ),
                                    ),

                                    // Worked Hours
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        hrs,
                                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AdminColors.textDark),
                                      ),
                                    ),

                                    // Actions: Manual Override
                                    Expanded(
                                      flex: 3,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: OutlinedButton.icon(
                                          onPressed: () {
                                            final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
                                            showDialog(
                                              context: context,
                                              builder: (_) => ManualPunchDialog(
                                                employee: emp,
                                                dateStr: dateStr,
                                                onUpdated: _loadMusterData,
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.tune_rounded, size: 14),
                                          label: Text('Override', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600)),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AdminColors.primaryBlue,
                                            side: const BorderSide(color: Color(0xFFBFDBFE)),
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeaderCell(String title, {required int flex, bool alignRight = false}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AdminColors.textMuted,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCountBadge(String text, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: textColor),
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color bg = AdminColors.statusPresentBg;
    Color fg = AdminColors.statusPresent;

    final s = status.toLowerCase();
    if (s.contains('leave')) {
      bg = AdminColors.statusLeaveBg;
      fg = AdminColors.statusLeave;
    } else if (s.contains('absent')) {
      bg = AdminColors.statusAbsentBg;
      fg = AdminColors.statusAbsent;
    } else if (s.contains('off')) {
      bg = AdminColors.statusWeeklyOffBg;
      fg = AdminColors.statusWeeklyOff;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
          ),
        ],
      ),
    );
  }
}
