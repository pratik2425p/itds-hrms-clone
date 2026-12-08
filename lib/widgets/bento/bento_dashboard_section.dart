import 'package:flutter/material.dart';
import 'package:hrms_client/hrms_client.dart';
import '../../services/attendance_tracker_service.dart';
import '../animations/tilt_card.dart';
import '../animations/activity_orbit_ring.dart';
import 'sun_horizon_shift_card.dart';
import 'leave_wallet_bento_card.dart';
import 'payslip_peek_bento_card.dart';

class BentoDashboardSection extends StatelessWidget {
  final VoidCallback onPunchIn;
  final VoidCallback onCheckOut;
  final VoidCallback onApplyLeave;
  final VoidCallback? onViewDirectory;
  final VoidCallback? onDownloadPayslip;
  final VoidCallback? onOpenPayroll;
  final List<LeaveSummary>? leaveSummaries;

  const BentoDashboardSection({
    super.key,
    required this.onPunchIn,
    required this.onCheckOut,
    required this.onApplyLeave,
    this.onViewDirectory,
    this.onDownloadPayslip,
    this.onOpenPayroll,
    this.leaveSummaries,
  });

  @override
  Widget build(BuildContext context) {
    final tracker = AttendanceTrackerService();

    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) {
        final isCheckedIn = tracker.isCheckedIn;
        final workProg = tracker.targetProgress;
        final breakMins = tracker.totalBreakMinutes;
        final breakProg = (breakMins / 60.0).clamp(0.0, 1.0);
        final focusProg = isCheckedIn ? (workProg * 0.9).clamp(0.1, 1.0) : 0.0;
        final hours = tracker.netWorkingMinutes ~/ 60;
        final mins = tracker.netWorkingMinutes % 60;
        final activeTimeStr = '${hours.toString().padLeft(2, '0')}h ${mins.toString().padLeft(2, '0')}m';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Sun-Horizon Shift Tracker with Break Controls & 8h Target
            TiltCard(
              maxTiltAngle: 0.04,
              child: SunHorizonShiftCard(
                onPunchIn: onPunchIn,
                onCheckOut: onCheckOut,
              ),
            ),

            const SizedBox(height: 18),

            // 2. Middle Row: Activity Orbit Rings + Leave Wallet
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: TiltCard(
                    child: ActivityOrbitRingCard(
                      workProgress: workProg,
                      breakProgress: breakProg,
                      focusProgress: focusProg,
                      activeTimeString: activeTimeStr,
                      breakMinutes: breakMins,
                      isCheckedIn: isCheckedIn,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  flex: 6,
                  child: TiltCard(
                    child: LeaveWalletBentoCard(
                      onApplyLeave: onApplyLeave,
                      leaveSummaries: leaveSummaries,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // 3. Company Buzz & Upcoming Holidays
            const TiltCard(
              maxTiltAngle: 0.04,
              child: CompanyBuzzBentoCard(),
            ),
          ],
        );
      },
    );
  }
}
