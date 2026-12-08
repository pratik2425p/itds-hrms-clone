import 'package:flutter/material.dart';

class TiltCard extends StatefulWidget {
  final Widget child;
  final double maxTiltAngle;
  final BorderRadius? borderRadius;
  final bool enableSheen;

  const TiltCard({
    super.key,
    required this.child,
    this.maxTiltAngle = 0.08, // Radians (~4.5 degrees)
    this.borderRadius,
    this.enableSheen = true,
  });

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _tiltXAnim;
  late Animation<double> _tiltYAnim;

  double _currentTiltX = 0.0;
  double _currentTiltY = 0.0;
  Offset _localCursor = Offset.zero;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _tiltXAnim = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _tiltYAnim = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final localPos = event.localPosition;

    // Normalize from -1.0 to 1.0 relative to center
    final normX = ((localPos.dx / width) - 0.5) * 2.0;
    final normY = ((localPos.dy / height) - 0.5) * 2.0;

    setState(() {
      _isHovered = true;
      _localCursor = localPos;
      // Tilting around X-axis depends on Y offset, tilting around Y-axis depends on X offset
      _currentTiltX = -normY * widget.maxTiltAngle;
      _currentTiltY = normX * widget.maxTiltAngle;
    });
  }

  void _onExit(PointerEvent event) {
    _tiltXAnim = Tween<double>(begin: _currentTiltX, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _tiltYAnim = Tween<double>(begin: _currentTiltY, end: 0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    _animController.forward(from: 0).then((_) {
      if (mounted) {
        setState(() {
          _isHovered = false;
          _currentTiltX = 0;
          _currentTiltY = 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final radius = widget.borderRadius ?? BorderRadius.circular(18);

        return MouseRegion(
          onHover: (e) => _onHover(e, constraints),
          onExit: _onExit,
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              final tx = _animController.isAnimating ? _tiltXAnim.value : _currentTiltX;
              final ty = _animController.isAnimating ? _tiltYAnim.value : _currentTiltY;

              final s = _isHovered ? 1.015 : 1.0;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001) // 3D Perspective depth
                  ..rotateX(tx)
                  ..rotateY(ty)
                  ..scale(s, s, 1.0),
                child: Stack(
                  clipBehavior: Clip.antiAlias,
                  children: [
                    child!,
                    // Holographic Specular Light Sheen Overlay
                    if (widget.enableSheen && _isHovered)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ClipRRect(
                            borderRadius: radius,
                            child: CustomPaint(
                              painter: _SpecularSheenPainter(
                                cursorPosition: _localCursor,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _SpecularSheenPainter extends CustomPainter {
  final Offset cursorPosition;

  _SpecularSheenPainter({required this.cursorPosition});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          (cursorPosition.dx / size.width) * 2 - 1,
          (cursorPosition.dy / size.height) * 2 - 1,
        ),
        radius: 0.65,
        colors: [
          Colors.white.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _SpecularSheenPainter oldDelegate) {
    return oldDelegate.cursorPosition != cursorPosition;
  }
}
