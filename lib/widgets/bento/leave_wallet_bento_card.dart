import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hrms_client/hrms_client.dart';

class LeaveWalletBentoCard extends StatelessWidget {
  final VoidCallback onApplyLeave;
  final List<LeaveSummary>? leaveSummaries;

  const LeaveWalletBentoCard({
    super.key,
    required this.onApplyLeave,
    this.leaveSummaries,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Color(0xFF1E3A8A),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Leave Credit Wallet',
                    style: GoogleFonts.poppins(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Annual 2026 Quota Balance',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: onApplyLeave,
                icon: const Icon(Icons.add_rounded, size: 14),
                label: Text(
                  'Apply',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Leave Meters (Dynamic from real backend quota)
          Builder(
            builder: (context) {
              int clTotal = 12;
              int clRem = 12;
              int slTotal = 6;
              int slRem = 6;
              int elTotal = 15;
              int elRem = 15;

              if (leaveSummaries != null && leaveSummaries!.isNotEmpty) {
                for (final s in leaveSummaries!) {
                  final cat = s.category.toLowerCase();
                  if (cat.contains('casual')) {
                    clTotal = s.totalQuotas.toInt();
                    clRem = s.remaining.toInt();
                  } else if (cat.contains('sick')) {
                    slTotal = s.totalQuotas.toInt();
                    slRem = s.remaining.toInt();
                  } else if (cat.contains('privilege') || cat.contains('earned')) {
                    elTotal = s.totalQuotas.toInt();
                    elRem = s.remaining.toInt();
                  }
                }
              }

              return Column(
                children: [
                  _buildLeaveMeter(
                    label: 'Casual Leave (CL)',
                    remaining: clRem,
                    total: clTotal,
                    color: const Color(0xFF1E3A8A),
                  ),
                  const SizedBox(height: 12),
                  _buildLeaveMeter(
                    label: 'Sick Leave (SL)',
                    remaining: slRem,
                    total: slTotal,
                    color: const Color(0xFF059669),
                  ),
                  const SizedBox(height: 12),
                  _buildLeaveMeter(
                    label: 'Earned Leave (EL)',
                    remaining: elRem,
                    total: elTotal,
                    color: const Color(0xFFD97706),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveMeter({
    required String label,
    required int remaining,
    required int total,
    required Color color,
  }) {
    final progress = (total - remaining) / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF334155),
              ),
            ),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$remaining',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  TextSpan(
                    text: ' / $total Left',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress.clamp(0.05, 1.0),
            minHeight: 6,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
