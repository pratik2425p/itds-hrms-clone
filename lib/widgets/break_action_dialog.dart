import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/attendance_tracker_service.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';

class BreakActionDialog extends StatefulWidget {
  final VoidCallback onBreakChanged;

  const BreakActionDialog({super.key, required this.onBreakChanged});

  @override
  State<BreakActionDialog> createState() => _BreakActionDialogState();
}

class _BreakActionDialogState extends State<BreakActionDialog> {
  final _tracker = AttendanceTrackerService();
  bool _isLoading = false;

  Future<void> _handleStartBreak() async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final empCode = AuthService().employeeCode;

      final res = await _tracker.startBreak(
        employeeCode: empCode,
        dateStr: dateStr,
        breakStartTime: now,
      );

      if (res['success'] != true) {
        throw Exception(res['message'] ?? 'Failed to start break');
      }

      if (mounted) {
        widget.onBreakChanged();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Break started! Timer is running.'),
            backgroundColor: const Color(0xFFD97706),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.absentRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleEndBreak() async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final empCode = AuthService().employeeCode;

      final res = await _tracker.endBreak(
        employeeCode: empCode,
        dateStr: dateStr,
        breakEndTime: now,
      );

      if (res['success'] != true) {
        throw Exception(res['message'] ?? 'Failed to end break');
      }

      if (mounted) {
        widget.onBreakChanged();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Break ended! Duration: ${res['breakDurationMinutes']} mins. Total today: ${res['totalBreakMinutes']} mins.'),
            backgroundColor: AppColors.presentGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.absentRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnBreak = _tracker.isOnBreak;
    final now = DateTime.now();
    final timeStr = DateFormat('hh:mm a').format(now);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isOnBreak ? Icons.coffee_rounded : Icons.pause_circle_filled_rounded,
                          color: const Color(0xFFD97706),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOnBreak ? 'Active Break in Progress' : 'Start Work Break',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            isOnBreak
                                ? 'Elapsed: ${_tracker.currentBreakElapsedStr}'
                                : 'Pauses net work calculation',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Status Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Current Time:', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                        Text(timeStr, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Completed Breaks Today:', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                        Text('${_tracker.breaks.where((b) => b['status'] == 'COMPLETED').length} break(s)', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Break Duration:', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                        Text(_tracker.totalBreakFormatted, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFFD97706))),
                      ],
                    ),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Net Work Hours so far:', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        Text(_tracker.workingHours ?? '00h 00m', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF1E3A8A))),
                      ],
                    ),
                  ],
                ),
              ),

              // Today's Break List
              if (_tracker.breaks.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  "Today's Break Log:",
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF334155)),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _tracker.breaks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (ctx, i) {
                      final b = _tracker.breaks[i];
                      final isComp = b['status'] == 'COMPLETED';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isComp ? Colors.white : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isComp ? Icons.check_circle_outline : Icons.timelapse_rounded,
                              size: 15,
                              color: isComp ? const Color(0xFF15803D) : const Color(0xFFB45309),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Break #${i + 1}: ${b['startTimeFormatted'] ?? '--'} → ${b['endTimeFormatted'] ?? 'Ongoing'}',
                              style: GoogleFonts.poppins(fontSize: 11.5, fontWeight: FontWeight.w500, color: const Color(0xFF1E293B)),
                            ),
                            const Spacer(),
                            Text(
                              isComp ? '${b['durationMinutes']} mins' : 'In Progress',
                              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: isComp ? const Color(0xFF64748B) : const Color(0xFFB45309)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppColors.borderLight),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : (isOnBreak ? _handleEndBreak : _handleStartBreak),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOnBreak ? const Color(0xFF10B981) : const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isLoading
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(
                              isOnBreak ? 'End Break Now' : 'Start Break',
                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
