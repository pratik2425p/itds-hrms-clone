import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CommandPaletteDialog extends StatefulWidget {
  final VoidCallback onMarkAttendance;
  final VoidCallback onCheckOut;
  final VoidCallback onRequestLeave;
  final VoidCallback onRegularize;
  final VoidCallback onDownloadPayslip;
  final VoidCallback onRaiseTicket;
  final ValueChanged<int> onNavigate;

  const CommandPaletteDialog({
    super.key,
    required this.onMarkAttendance,
    required this.onCheckOut,
    required this.onRequestLeave,
    required this.onRegularize,
    required this.onDownloadPayslip,
    required this.onRaiseTicket,
    required this.onNavigate,
  });

  static void show(
    BuildContext context, {
    required VoidCallback onMarkAttendance,
    required VoidCallback onCheckOut,
    required VoidCallback onRequestLeave,
    required VoidCallback onRegularize,
    required VoidCallback onDownloadPayslip,
    required VoidCallback onRaiseTicket,
    required ValueChanged<int> onNavigate,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) => CommandPaletteDialog(
        onMarkAttendance: onMarkAttendance,
        onCheckOut: onCheckOut,
        onRequestLeave: onRequestLeave,
        onRegularize: onRegularize,
        onDownloadPayslip: onDownloadPayslip,
        onRaiseTicket: onRaiseTicket,
        onNavigate: onNavigate,
      ),
    );
  }

  @override
  State<CommandPaletteDialog> createState() => _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends State<CommandPaletteDialog> {
  final TextEditingController _queryController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quickActions = [
      _CommandItem(
        icon: Icons.fingerprint_rounded,
        title: 'Punch In / Mark Attendance',
        subtitle: 'Log your daily shift punch-in with timestamp',
        category: 'Quick Actions',
        action: () {
          Navigator.of(context).pop();
          widget.onMarkAttendance();
        },
      ),
      _CommandItem(
        icon: Icons.logout_rounded,
        title: 'Check Out / End Shift',
        subtitle: 'Wrap up your daily shift and record out-time',
        category: 'Quick Actions',
        action: () {
          Navigator.of(context).pop();
          widget.onCheckOut();
        },
      ),
      _CommandItem(
        icon: Icons.date_range_rounded,
        title: 'Apply Leave (Casual / Sick / Earned)',
        subtitle: 'Submit a new leave application for approval',
        category: 'Quick Actions',
        action: () {
          Navigator.of(context).pop();
          widget.onRequestLeave();
        },
      ),
      _CommandItem(
        icon: Icons.history_rounded,
        title: 'Regularize Attendance',
        subtitle: 'Submit a request for missed or correction punch',
        category: 'Quick Actions',
        action: () {
          Navigator.of(context).pop();
          widget.onRegularize();
        },
      ),
      _CommandItem(
        icon: Icons.receipt_long_rounded,
        title: 'Download Latest Payslip',
        subtitle: 'Official salary slip with breakdown in PDF format',
        category: 'Quick Actions',
        action: () {
          Navigator.of(context).pop();
          widget.onDownloadPayslip();
        },
      ),
      _CommandItem(
        icon: Icons.support_agent_rounded,
        title: 'Raise IT / HR Support Ticket',
        subtitle: 'Report hardware, software, or HR payroll query',
        category: 'Quick Actions',
        action: () {
          Navigator.of(context).pop();
          widget.onRaiseTicket();
        },
      ),
      // Navigation
      _CommandItem(
        icon: Icons.dashboard_rounded,
        title: 'Go to Dashboard Overview',
        subtitle: 'Shift overview, attendance timecard & operations',
        category: 'Navigation',
        action: () {
          Navigator.of(context).pop();
          widget.onNavigate(0);
        },
      ),
      _CommandItem(
        icon: Icons.approval_rounded,
        title: 'Go to Approvals & Requests',
        subtitle: 'Pending leave requests and team approvals',
        category: 'Navigation',
        action: () {
          Navigator.of(context).pop();
          widget.onNavigate(1);
        },
      ),
      _CommandItem(
        icon: Icons.people_alt_rounded,
        title: 'Go to Employee Directory',
        subtitle: 'Search team members, contacts and department roles',
        category: 'Navigation',
        action: () {
          Navigator.of(context).pop();
          widget.onNavigate(2);
        },
      ),
      _CommandItem(
        icon: Icons.badge_rounded,
        title: 'Go to My Profile & Documents',
        subtitle: 'View personal information, bank and tax details',
        category: 'Navigation',
        action: () {
          Navigator.of(context).pop();
          widget.onNavigate(3);
        },
      ),
      _CommandItem(
        icon: Icons.calendar_month_rounded,
        title: 'Go to Calendar & Holidays',
        subtitle: 'View company holidays, events & team leave plan',
        category: 'Navigation',
        action: () {
          Navigator.of(context).pop();
          widget.onNavigate(4);
        },
      ),
      _CommandItem(
        icon: Icons.payments_rounded,
        title: 'Go to Payroll & Payslips',
        subtitle: 'View salary history, TDS deductions & tax forms',
        category: 'Navigation',
        action: () {
          Navigator.of(context).pop();
          widget.onNavigate(5);
        },
      ),
    ];

    final filtered = quickActions.where((item) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
    }).toList();

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 620,
          constraints: const BoxConstraints(maxHeight: 520),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Search Input Box
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF1E3A8A),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _queryController,
                        focusNode: _focusNode,
                        onChanged: (val) => setState(() => _query = val),
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Type a command, employee name, or action...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF94A3B8),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    // ESC badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        'ESC',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // Results List
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No matching commands found for "$_query"',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final showHeader = index == 0 ||
                              filtered[index - 1].category != item.category;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showHeader)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                                  child: Text(
                                    item.category.toUpperCase(),
                                    style: GoogleFonts.poppins(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF94A3B8),
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: item.action,
                                  borderRadius: BorderRadius.circular(12),
                                  hoverColor: const Color(0xFFF1F5F9),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF8FAFC),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: const Color(0xFFE2E8F0),
                                            ),
                                          ),
                                          child: Icon(
                                            item.icon,
                                            size: 16,
                                            color: const Color(0xFF1E3A8A),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF0F172A),
                                                ),
                                              ),
                                              Text(
                                                item.subtitle,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  color: const Color(0xFF64748B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.keyboard_return_rounded,
                                          size: 14,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),

              // Bottom Footer Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Text(
                      'Navigate with click or arrow keys',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        '⌘K',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Search Palette',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CommandItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String category;
  final VoidCallback action;

  _CommandItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.action,
  });
}
