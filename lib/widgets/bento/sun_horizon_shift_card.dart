import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/attendance_tracker_service.dart';
import '../break_action_dialog.dart';

class SunHorizonShiftCard extends StatefulWidget {
  final VoidCallback onPunchIn;
  final VoidCallback onCheckOut;

  const SunHorizonShiftCard({
    super.key,
    required this.onPunchIn,
    required this.onCheckOut,
  });

  @override
  State<SunHorizonShiftCard> createState() => _SunHorizonShiftCardState();
}

class _SunHorizonShiftCardState extends State<SunHorizonShiftCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _sunPulseController;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _sunPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _sunPulseController.dispose();
    super.dispose();
  }

  void _openBreakDialog() {
    showDialog(
      context: context,
      builder: (ctx) => BreakActionDialog(
        onBreakChanged: () {
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = AttendanceTrackerService();

    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) {
        final isCheckedIn = tracker.isCheckedIn;
        final isOnBreak = tracker.isOnBreak;
        final status = tracker.status;
        final progress = tracker.targetProgress;

        final netHours = tracker.netWorkingMinutes ~/ 60;
        final netMins = tracker.netWorkingMinutes % 60;
        final netFormatted = '${netHours.toString().padLeft(2, '0')}h ${netMins.toString().padLeft(2, '0')}m';

        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Title + Shift Mode Badge + Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFEA580C).withValues(alpha: 0.32),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.wb_sunny_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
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
                              'Shift Horizon & Net Work Tracker',
                              style: GoogleFonts.poppins(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bolt_rounded, size: 12, color: Color(0xFF0284C7)),
                                  const SizedBox(width: 3),
                                  Text(
                                    '8H FLEXI SHIFT',
                                    style: GoogleFonts.poppins(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF334155),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          'Target: 8h working duration (excluding breaks) • Automated break deduction • Live clock',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: const Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Live Attendance Status Badge
                  _buildStatusBadge(status, isOnBreak, tracker),
                ],
              ),

              const SizedBox(height: 20),

              // KPI Metric Cards: First Punch In | Final Punch Out | Total Breaks | Net Working | Remaining to 8h
              Row(
                children: [
                  Expanded(
                    child: _MetricCardTile(
                      label: 'First Punch In',
                      value: tracker.inTime ?? '--:--',
                      icon: Icons.login_rounded,
                      iconColor: const Color(0xFF2563EB),
                      iconBg: const Color(0xFFEFF6FF),
                      subtext: tracker.firstPunchInTime != null ? 'Recorded on time' : 'Awaiting punch in',
                      subtextIcon: tracker.firstPunchInTime != null ? Icons.check_circle_rounded : Icons.schedule_rounded,
                      subtextColor: tracker.firstPunchInTime != null ? const Color(0xFF059669) : const Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCardTile(
                      label: tracker.punchOutCount > 1
                          ? 'Punch Out (#${tracker.punchOutCount})'
                          : 'Final Punch Out',
                      value: tracker.outTime ?? '--:--',
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFE11D48),
                      iconBg: const Color(0xFFFFF1F2),
                      subtext: tracker.latestPunchOutTime != null
                          ? 'Latest exit logged'
                          : (tracker.isCheckedIn ? 'Shift in progress' : 'Not recorded'),
                      subtextIcon: tracker.latestPunchOutTime != null
                          ? Icons.done_all_rounded
                          : (tracker.isCheckedIn ? Icons.hourglass_top_rounded : Icons.pending_outlined),
                      subtextColor: tracker.latestPunchOutTime != null
                          ? const Color(0xFFE11D48)
                          : (tracker.isCheckedIn ? const Color(0xFFD97706) : const Color(0xFF94A3B8)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCardTile(
                      label: 'Total Break Time',
                      value: tracker.totalBreakFormatted,
                      icon: Icons.coffee_rounded,
                      iconColor: const Color(0xFFD97706),
                      iconBg: const Color(0xFFFEF3C7),
                      subtext: '${tracker.breaks.where((b) => b['status'] == 'COMPLETED').length} break(s) today',
                      subtextIcon: Icons.coffee_outlined,
                      subtextColor: const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCardTile(
                      label: 'Net Working Hours',
                      value: netFormatted,
                      icon: Icons.timer_rounded,
                      iconColor: const Color(0xFF059669),
                      iconBg: const Color(0xFFDCFCE7),
                      cardBg: const Color(0xFFF0FDF4),
                      borderColor: const Color(0xFF86EFAC),
                      valueColor: const Color(0xFF065F46),
                      isHero: true,
                      trailingBadge: tracker.status == 'WORKING'
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF16A34A),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'LIVE',
                                    style: GoogleFonts.poppins(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF15803D),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : null,
                      subtext: '${(progress * 100).toInt()}% of 8h goal achieved',
                      subtextIcon: Icons.insights_rounded,
                      subtextColor: const Color(0xFF047857),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCardTile(
                      label: 'Remaining to 8h',
                      value: tracker.remainingDurationStr,
                      icon: Icons.hourglass_top_rounded,
                      iconColor: tracker.remainingMinutes == 0 ? const Color(0xFF059669) : const Color(0xFF7C3AED),
                      iconBg: tracker.remainingMinutes == 0 ? const Color(0xFFDCFCE7) : const Color(0xFFF5F3FF),
                      cardBg: tracker.remainingMinutes == 0 ? const Color(0xFFF0FDF4) : Colors.white,
                      borderColor: tracker.remainingMinutes == 0 ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
                      valueColor: tracker.remainingMinutes == 0 ? const Color(0xFF065F46) : const Color(0xFF4C1D95),
                      subtext: tracker.remainingMinutes == 0 ? 'Goal Completed 🎉' : 'Daily Shift Target',
                      subtextIcon: tracker.remainingMinutes == 0 ? Icons.celebration_rounded : Icons.flag_rounded,
                      subtextColor: tracker.remainingMinutes == 0 ? const Color(0xFF059669) : const Color(0xFF6D28D9),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Visual 8-Hour Target Progress Orbit Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          size: 14,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '8-Hour Daily Shift Progress',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: tracker.remainingMinutes == 0
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${(progress * 100).toInt()}% Done',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: tracker.remainingMinutes == 0
                                ? const Color(0xFF15803D)
                                : const Color(0xFF2563EB),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    tracker.remainingMinutes == 0
                        ? '🎉 8-Hour Daily Goal Completed • Overtime Active'
                        : '${tracker.remainingMinutes ~/ 60}h ${tracker.remainingMinutes % 60}m remaining to shift completion',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: tracker.remainingMinutes == 0 ? const Color(0xFF15803D) : const Color(0xFFD97706),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Progress Bar with Solar Flare marker and milestone ticks
              LayoutBuilder(
                builder: (context, constraints) {
                  final totalWidth = constraints.maxWidth;
                  return Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Track background
                          Container(
                            height: 12,
                            width: totalWidth,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                            ),
                          ),
                          // Milestone notch markers (25%, 50%, 75%)
                          ...[0.25, 0.50, 0.75].map((pct) {
                            return Positioned(
                              left: totalWidth * pct - 1,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 2,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            );
                          }),
                          // Progress fill with multi-stop gradient
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            height: 12,
                            width: (totalWidth * progress).clamp(0.0, totalWidth),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF0A1E4A), // Brand Navy
                                  Color(0xFF2563EB), // Royal Blue
                                  Color(0xFF0284C7), // Sky Blue
                                  Color(0xFF10B981), // Emerald
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          // Glowing Sun Marker
                          Positioned(
                            left: ((totalWidth * progress) - 10).clamp(0.0, totalWidth - 20),
                            top: -4,
                            child: AnimatedBuilder(
                              animation: _sunPulseController,
                              builder: (context, _) {
                                final pulse = _sunPulseController.value;
                                return Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const RadialGradient(
                                      colors: [
                                        Colors.white,
                                        Color(0xFFF59E0B),
                                        Color(0xFFEA580C),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFF59E0B).withValues(
                                          alpha: 0.4 + (pulse * 0.4),
                                        ),
                                        blurRadius: 8 + (pulse * 6),
                                        spreadRadius: 2,
                                      ),
                                    ],
                                    border: Border.all(color: Colors.white, width: 2.2),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Milestone Labels Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMilestoneLabel('0h Start', progress >= 0.0),
                          _buildMilestoneLabel('2h (25%)', progress >= 0.25),
                          _buildMilestoneLabel('4h Half Shift (50%)', progress >= 0.50),
                          _buildMilestoneLabel('6h (75%)', progress >= 0.75),
                          _buildMilestoneLabel('8h Target 🎯', progress >= 1.0),
                        ],
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 20),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 16),

              // Action Buttons Row: Punch In | Break Actions | Punch Out | Event Logs
              Row(
                children: [
                  // Action 1: Punch In
                  if (!isCheckedIn) ...[
                    ElevatedButton.icon(
                      onPressed: widget.onPunchIn,
                      icon: const Icon(Icons.fingerprint_rounded, size: 18),
                      label: Text('Punch In', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A1E4A),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: const Color(0xFF0A1E4A).withValues(alpha: 0.3),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  // Action 2: Break Management (Start / End Break)
                  if (isCheckedIn) ...[
                    ElevatedButton.icon(
                      onPressed: _openBreakDialog,
                      icon: Icon(
                        isOnBreak ? Icons.play_arrow_rounded : Icons.coffee_rounded,
                        size: 18,
                      ),
                      label: Text(
                        isOnBreak
                            ? 'End Break (${tracker.currentBreakElapsedStr})'
                            : 'Take a Break',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOnBreak ? const Color(0xFF10B981) : const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: (isOnBreak ? const Color(0xFF10B981) : const Color(0xFFD97706)).withValues(alpha: 0.3),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  // Action 3: Punch Out (Supports multiple punch outs)
                  if (isCheckedIn) ...[
                    ElevatedButton.icon(
                      onPressed: isOnBreak ? null : widget.onCheckOut,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(
                        tracker.punchOutCount > 0 ? 'Punch Out Again' : 'Punch Out',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE11D48),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0xFFCBD5E1),
                        disabledForegroundColor: const Color(0xFF94A3B8),
                        elevation: 2,
                        shadowColor: const Color(0xFFE11D48).withValues(alpha: 0.3),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (isOnBreak) ...[
                      const SizedBox(width: 8),
                      Text(
                        '(End break to punch out)',
                        style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF94A3B8)),
                      ),
                    ],
                    const SizedBox(width: 12),
                  ],

                  const Spacer(),

                  // Toggle Details / Event History
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _showDetails = !_showDetails);
                    },
                    icon: Icon(
                      _showDetails ? Icons.expand_less_rounded : Icons.history_rounded,
                      size: 17,
                      color: const Color(0xFF475569),
                    ),
                    label: Text(
                      _showDetails
                          ? 'Hide Audit History'
                          : 'Audit History (${tracker.events.length})',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    ),
                  ),
                ],
              ),

              // Expandable Event History & Break Details
              if (_showDetails) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history_toggle_off_rounded, size: 16, color: Color(0xFF0F172A)),
                          const SizedBox(width: 8),
                          Text(
                            'Chronological Punch & Break Events (Audit History):',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (tracker.events.isEmpty && tracker.breaks.isEmpty)
                        Text(
                          'No events recorded for today yet.',
                          style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF64748B)),
                        )
                      else ...[
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: tracker.events.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (ctx, i) {
                            final evt = tracker.events[i];
                            final type = evt['eventType']?.toString() ?? '';
                            final time = evt['timeFormatted']?.toString() ?? '';
                            final notes = evt['notes']?.toString() ?? '';

                            Color dotColor = const Color(0xFF1E3A8A);
                            IconData icon = Icons.circle;
                            if (type == 'PUNCH_IN') {
                              dotColor = const Color(0xFF15803D);
                              icon = Icons.login_rounded;
                            } else if (type == 'PUNCH_OUT') {
                              dotColor = const Color(0xFFE05638);
                              icon = Icons.logout_rounded;
                            } else if (type == 'BREAK_START') {
                              dotColor = const Color(0xFFD97706);
                              icon = Icons.coffee_rounded;
                            } else if (type == 'BREAK_END') {
                              dotColor = const Color(0xFF059669);
                              icon = Icons.play_arrow_rounded;
                            }

                            return Row(
                              children: [
                                Icon(icon, size: 15, color: dotColor),
                                const SizedBox(width: 8),
                                Text(
                                  time,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: dotColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    type,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: dotColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    notes,
                                    style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B)),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildMilestoneLabel(String text, bool isReached) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: isReached ? FontWeight.w600 : FontWeight.w400,
        color: isReached ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
      ),
    );
  }

  Widget _buildStatusBadge(String status, bool isOnBreak, AttendanceTrackerService tracker) {
    Color bg;
    Color border;
    Color text;
    String label;
    IconData icon;

    if (isOnBreak) {
      bg = const Color(0xFFFEF3C7);
      border = const Color(0xFFFDE68A);
      text = const Color(0xFF92400E);
      label = 'ON BREAK • ${tracker.currentBreakElapsedStr}';
      icon = Icons.coffee_rounded;
    } else if (status == 'WORKING') {
      bg = const Color(0xFFDCFCE7);
      border = const Color(0xFF86EFAC);
      text = const Color(0xFF15803D);
      label = 'WORKING • Live: ${tracker.elapsedDurationStr}';
      icon = Icons.circle;
    } else if (status == 'COMPLETED') {
      bg = const Color(0xFFEFF6FF);
      border = const Color(0xFFBFDBFE);
      text = const Color(0xFF1E40AF);
      label = 'SHIFT COMPLETED • Net: ${tracker.workingHours}';
      icon = Icons.check_circle_rounded;
    } else {
      bg = const Color(0xFFF1F5F9);
      border = const Color(0xFFE2E8F0);
      text = const Color(0xFF64748B);
      label = 'READY TO PUNCH IN';
      icon = Icons.radio_button_unchecked_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: text.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == 'WORKING')
            AnimatedBuilder(
              animation: _sunPulseController,
              builder: (context, _) {
                final pulse = _sunPulseController.value;
                return Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.3 + pulse * 0.5),
                        blurRadius: 4 + pulse * 4,
                        spreadRadius: 1 + pulse * 1.5,
                      ),
                    ],
                  ),
                );
              },
            )
          else
            Icon(icon, size: 13, color: text),
          const SizedBox(width: 7),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: text,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Advanced interactive metric card tile with smooth hover lift and distinct typography
class _MetricCardTile extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String subtext;
  final IconData? subtextIcon;
  final Color? subtextColor;
  final Color? cardBg;
  final Color? borderColor;
  final Color? valueColor;
  final Widget? trailingBadge;
  final bool isHero;

  const _MetricCardTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.subtext,
    this.subtextIcon,
    this.subtextColor,
    this.cardBg,
    this.borderColor,
    this.valueColor,
    this.trailingBadge,
    this.isHero = false,
  });

  @override
  State<_MetricCardTile> createState() => _MetricCardTileState();
}

class _MetricCardTileState extends State<_MetricCardTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final effectiveBg = widget.cardBg ?? Colors.white;
    final effectiveBorder = widget.borderColor ??
        (widget.isHero ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0));

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -2.5 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isHovered
                ? (widget.isHero ? const Color(0xFF10B981) : const Color(0xFFCBD5E1))
                : effectiveBorder,
            width: widget.isHero ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: (widget.isHero ? const Color(0xFF10B981) : Colors.black).withValues(
                alpha: _isHovered ? (widget.isHero ? 0.14 : 0.06) : (widget.isHero ? 0.08 : 0.02),
              ),
              blurRadius: _isHovered ? 12 : 6,
              offset: Offset(0, _isHovered ? 4 : 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Row: Icon badge + Label
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: widget.iconBg,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Center(
                    child: Icon(widget.icon, size: 14, color: widget.iconColor),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.label,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Middle: Hero Value + optional live badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    widget.value,
                    style: GoogleFonts.poppins(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: widget.valueColor ?? const Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.trailingBadge != null) ...[
                  const SizedBox(width: 6),
                  widget.trailingBadge!,
                ],
              ],
            ),
            const SizedBox(height: 6),

            // Bottom: Subtitle with icon or indicator
            Row(
              children: [
                if (widget.subtextIcon != null) ...[
                  Icon(
                    widget.subtextIcon,
                    size: 11.5,
                    color: widget.subtextColor ?? const Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    widget.subtext,
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: widget.subtextColor ?? const Color(0xFF94A3B8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
