import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConfettiOverlay {
  static void show(BuildContext context) {
    final overlayState = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _ConfettiBurstWidget(
        onFinished: () => entry.remove(),
      ),
    );

    overlayState.insert(entry);
  }
}

class _ConfettiBurstWidget extends StatefulWidget {
  final VoidCallback onFinished;

  const _ConfettiBurstWidget({required this.onFinished});

  @override
  State<_ConfettiBurstWidget> createState() => _ConfettiBurstWidgetState();
}

class _ConfettiBurstWidgetState extends State<_ConfettiBurstWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    const colors = [
      Color(0xFF1E3A8A), // Dark Navy
      Color(0xFFF59E0B), // Warm Gold
      Color(0xFF10B981), // Emerald
      Color(0xFFE05638), // Terracotta Coral
      Color(0xFF38BDF8), // Cyan
    ];

    // Generate 50 luxury confetti pieces
    for (int i = 0; i < 50; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = 180 + _random.nextDouble() * 260;
      _particles.add(
        _Particle(
          x: 0,
          y: 0,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 160, // bias upwards
          rotation: _random.nextDouble() * math.pi * 2,
          rotationSpeed: (_random.nextDouble() - 0.5) * 8,
          color: colors[_random.nextInt(colors.length)],
          width: 8 + _random.nextDouble() * 8,
          height: 12 + _random.nextDouble() * 10,
        ),
      );
    }

    _controller.forward().then((_) {
      widget.onFinished();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            return CustomPaint(
              painter: _ConfettiPainter(
                progress: t,
                particles: _particles,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Particle {
  double x;
  double y;
  final double vx;
  final double vy;
  double rotation;
  final double rotationSpeed;
  final Color color;
  final double width;
  final double height;

  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.width,
    required this.height,
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_Particle> particles;

  _ConfettiPainter({required this.progress, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.35);
    const gravity = 420.0;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final p in particles) {
      final t = progress * 2.2;
      final curX = origin.dx + p.vx * t;
      final curY = origin.dy + p.vy * t + 0.5 * gravity * t * t;
      final rot = p.rotation + p.rotationSpeed * progress;

      canvas.save();
      canvas.translate(curX, curY);
      canvas.rotate(rot);

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.width, height: p.height),
          const Radius.circular(2),
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
