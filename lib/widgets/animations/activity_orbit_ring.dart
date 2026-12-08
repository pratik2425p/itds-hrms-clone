import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ActivityOrbitRingCard extends StatefulWidget {
  final double workProgress; // 0.0 to 1.0
  final double breakProgress; // 0.0 to 1.0
  final double focusProgress; // 0.0 to 1.0
  final String activeTimeString;
  final int breakMinutes;
  final bool isCheckedIn;

  const ActivityOrbitRingCard({
    super.key,
    this.workProgress = 0.0,
    this.breakProgress = 0.0,
    this.focusProgress = 0.0,
    this.activeTimeString = '00h 00m',
    this.breakMinutes = 0,
    this.isCheckedIn = false,
  });

  @override
  State<ActivityOrbitRingCard> createState() => _ActivityOrbitRingCardState();
}

class _ActivityOrbitRingCardState extends State<ActivityOrbitRingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sweepAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _sweepAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          // 3-Layer Orbit Rings Canvas
          SizedBox(
            width: 140,
            height: 140,
            child: AnimatedBuilder(
              animation: _sweepAnimation,
              builder: (context, _) {
                return CustomPaint(
                  painter: _OrbitRingsPainter(
                    sweepMultiplier: _sweepAnimation.value,
                    workProgress: widget.workProgress,
                    breakProgress: widget.breakProgress,
                    focusProgress: widget.focusProgress,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.activeTimeString,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          widget.isCheckedIn ? 'In Orbit' : 'Not Clocked In',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 18),

          // Ring Metrics Legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Daily Activity Rings',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'Shift, breaks & focus telemetry',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 12),
                _buildLegendItem(
                  color: const Color(0xFF1E3A8A),
                  label: 'Shift Hours',
                  value: widget.isCheckedIn
                      ? '${(widget.workProgress * 8.0).toStringAsFixed(1)} / 8h'
                      : '0.0 / 8h',
                ),
                const SizedBox(height: 6),
                _buildLegendItem(
                  color: const Color(0xFFF59E0B),
                  label: 'Break Used',
                  value: '${widget.breakMinutes}m / 60m',
                ),
                const SizedBox(height: 6),
                _buildLegendItem(
                  color: const Color(0xFF10B981),
                  label: 'Deep Focus',
                  value: widget.isCheckedIn
                      ? '${(widget.focusProgress * 100).toInt()}% High'
                      : '0% Idle',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF475569),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _OrbitRingsPainter extends CustomPainter {
  final double sweepMultiplier;
  final double workProgress;
  final double breakProgress;
  final double focusProgress;

  _OrbitRingsPainter({
    required this.sweepMultiplier,
    required this.workProgress,
    required this.breakProgress,
    required this.focusProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 9.0;
    const spacing = 13.0;

    // Outer Ring: Shift Hours (Radius ~ 60)
    _drawRing(
      canvas: canvas,
      center: center,
      radius: 60,
      strokeWidth: strokeWidth,
      progress: (workProgress * sweepMultiplier).clamp(0.0, 1.0),
      bgColor: const Color(0xFF1E3A8A).withValues(alpha: 0.12),
      fgGradient: const SweepGradient(
        colors: [Color(0xFF1E3A8A), Color(0xFF38BDF8)],
      ),
    );

    // Middle Ring: Break (Radius ~ 60 - spacing = 47)
    _drawRing(
      canvas: canvas,
      center: center,
      radius: 60 - spacing,
      strokeWidth: strokeWidth,
      progress: (breakProgress * sweepMultiplier).clamp(0.0, 1.0),
      bgColor: const Color(0xFFF59E0B).withValues(alpha: 0.12),
      fgGradient: const SweepGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFE05638)],
      ),
    );

    // Inner Ring: Focus (Radius ~ 47 - spacing = 34)
    _drawRing(
      canvas: canvas,
      center: center,
      radius: 47 - spacing,
      strokeWidth: strokeWidth,
      progress: (focusProgress * sweepMultiplier).clamp(0.0, 1.0),
      bgColor: const Color(0xFF10B981).withValues(alpha: 0.12),
      fgGradient: const SweepGradient(
        colors: [Color(0xFF059669), Color(0xFF34D399)],
      ),
    );
  }

  void _drawRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double strokeWidth,
    required double progress,
    required Color bgColor,
    required Gradient fgGradient,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track Background
    final bgPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    if (progress <= 0) return;

    // Active Arc
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    final fgPaint = Paint()
      ..shader = fgGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, startAngle, sweepAngle, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter oldDelegate) {
    return oldDelegate.sweepMultiplier != sweepMultiplier ||
        oldDelegate.workProgress != workProgress;
  }
}
