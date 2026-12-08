import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/attendance_tracker_service.dart';

class FloatingActionDock extends StatefulWidget {
  final VoidCallback onOpenCommandPalette;
  final VoidCallback onMarkAttendance;
  final VoidCallback onCheckOut;
  final VoidCallback onRequestLeave;
  final VoidCallback onDownloadPayslip;
  final VoidCallback onRaiseTicket;

  const FloatingActionDock({
    super.key,
    required this.onOpenCommandPalette,
    required this.onMarkAttendance,
    required this.onCheckOut,
    required this.onRequestLeave,
    required this.onDownloadPayslip,
    required this.onRaiseTicket,
  });

  @override
  State<FloatingActionDock> createState() => _FloatingActionDockState();
}

class _FloatingActionDockState extends State<FloatingActionDock>
    with SingleTickerProviderStateMixin {
  double? _cursorX;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  double _getScaleForItem(double itemCenterX) {
    if (_cursorX == null) return 1.0;
    final dist = (_cursorX! - itemCenterX).abs();
    const maxDist = 90.0;
    if (dist > maxDist) return 1.0;
    final factor = (1.0 - (dist / maxDist)).clamp(0.0, 1.0);
    // Smooth quadratic ease
    return 1.0 + (factor * factor * 0.28);
  }

  @override
  Widget build(BuildContext context) {
    final tracker = AttendanceTrackerService();
    final isCheckedIn = tracker.isCheckedIn;
    final isCheckedOut = tracker.isCheckedOut;

    // Approximate center X positions for items in dock
    const punchCenterX = 65.0;
    const leaveCenterX = 160.0;
    const payslipCenterX = 205.0;
    const ticketCenterX = 250.0;
    const searchCenterX = 345.0;

    return Center(
      child: MouseRegion(
        onHover: (e) => setState(() => _cursorX = e.localPosition.dx),
        onExit: (_) => setState(() => _cursorX = null),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xE60B0B0E), // Jet Matte Charcoal Black with 90% opacity
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: const Color(0xFF1E3A8A).withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Direct Attendance Punch Capsule with Biometric Pulsing
              Transform.scale(
                scale: _getScaleForItem(punchCenterX),
                child: Material(
                  color: isCheckedIn && !isCheckedOut
                      ? const Color(0xFF10B981).withValues(alpha: 0.18)
                      : const Color(0xFF1E3A8A),
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    onTap: isCheckedIn && !isCheckedOut
                        ? widget.onCheckOut
                        : widget.onMarkAttendance,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: isCheckedIn && !isCheckedOut
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF10B981).withValues(
                                              alpha: 0.2 + (_pulseController.value * 0.4),
                                            ),
                                            blurRadius: 8 + (_pulseController.value * 6),
                                            spreadRadius: 1 + (_pulseController.value * 2),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: child,
                              );
                            },
                            child: Icon(
                              isCheckedIn && !isCheckedOut
                                  ? Icons.logout_rounded
                                  : Icons.fingerprint_rounded,
                              size: 16,
                              color: isCheckedIn && !isCheckedOut
                                  ? const Color(0xFF34D399)
                                  : Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isCheckedIn && !isCheckedOut
                                ? 'Check Out (${tracker.inTime ?? ""})'
                                : (isCheckedIn && isCheckedOut
                                    ? 'Shift Done'
                                    : 'Punch In'),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isCheckedIn && !isCheckedOut
                                  ? const Color(0xFF34D399)
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),
              _buildDivider(),
              const SizedBox(width: 8),

              // 2. Apply Leave Action (Magnetic Scale)
              _buildDockIcon(
                centerX: leaveCenterX,
                icon: Icons.calendar_month_rounded,
                tooltip: 'Apply Leave',
                onTap: widget.onRequestLeave,
              ),

              const SizedBox(width: 6),

              // 3. Download Payslip Action (Magnetic Scale)
              _buildDockIcon(
                centerX: payslipCenterX,
                icon: Icons.receipt_long_rounded,
                tooltip: 'Download Payslip',
                onTap: widget.onDownloadPayslip,
              ),

              const SizedBox(width: 6),

              // 4. Raise Helpdesk Ticket (Magnetic Scale)
              _buildDockIcon(
                centerX: ticketCenterX,
                icon: Icons.confirmation_number_rounded,
                tooltip: 'Raise IT/HR Ticket',
                onTap: widget.onRaiseTicket,
              ),

              const SizedBox(width: 8),
              _buildDivider(),
              const SizedBox(width: 8),

              // 5. Spotlight Search Pill (Cmd + K) with Magnetic Scale
              Transform.scale(
                scale: _getScaleForItem(searchCenterX),
                child: Material(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: widget.onOpenCommandPalette,
                    borderRadius: BorderRadius.circular(20),
                    hoverColor: Colors.white.withValues(alpha: 0.18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 14,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Quick Actions',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '⌘K',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDockIcon({
    required double centerX,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final scale = _getScaleForItem(centerX);

    return Tooltip(
      message: tooltip,
      textStyle: GoogleFonts.poppins(fontSize: 11, color: Colors.white),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Transform.scale(
        scale: scale,
        child: Material(
          color: scale > 1.05
              ? Colors.white.withValues(alpha: 0.18)
              : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 18,
                color: scale > 1.05 ? Colors.white : Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 20,
      color: Colors.white.withValues(alpha: 0.15),
    );
  }
}
