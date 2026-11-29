import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Mẫu 3 — Pulse Dot + Heading Arrow:
/// Chấm trung tâm phát sáng màu cam thương hiệu (#FC6011) kèm viền trắng
/// và mũi tên tam giác tách rời phía trước xoay mượt theo hướng di chuyển.
class UserLocationMarker extends StatefulWidget {
  final double headingDegrees;

  const UserLocationMarker({
    super.key,
    required this.headingDegrees,
  });

  @override
  State<UserLocationMarker> createState() => _UserLocationMarkerState();
}

class _UserLocationMarkerState extends State<UserLocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  double _targetAngleRad = 0.0;
  double _prevAngleRad = 0.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _targetAngleRad = widget.headingDegrees * math.pi / 180.0;
    _prevAngleRad = _targetAngleRad;
  }

  @override
  void didUpdateWidget(covariant UserLocationMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.headingDegrees != widget.headingDegrees) {
      // Shortest angular path so 355° -> 5° rotates +10° instead of -350°
      final newRad = widget.headingDegrees * math.pi / 180.0;
      double diff = (newRad - _targetAngleRad) % (2 * math.pi);
      if (diff > math.pi) diff -= 2 * math.pi;
      if (diff < -math.pi) diff += 2 * math.pi;
      _prevAngleRad = _targetAngleRad;
      _targetAngleRad = _targetAngleRad + diff;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft animated pulse halo
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) {
              final t = _pulseController.value;
              final size = 24.0 + (t * 24.0);
              final opacity = (1.0 - t) * 0.35;
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFC6011).withValues(alpha: opacity),
                ),
              );
            },
          ),
          // Smoothly rotated heading arrow detached ahead of the center dot
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: _prevAngleRad, end: _targetAngleRad),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            builder: (_, angleRad, child) {
              return Transform.rotate(
                angle: angleRad,
                child: child,
              );
            },
            child: SizedBox(
              width: 56,
              height: 56,
              child: Align(
                alignment: Alignment.topCenter,
                child: CustomPaint(
                  size: const Size(14, 11),
                  painter: _HeadingArrowPainter(),
                ),
              ),
            ),
          ),
          // Crisp white ring + #FC6011 center dot
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFFFC6011),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFC6011).withValues(alpha: 0.45),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadingArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height * 0.72)
      ..lineTo(0, size.height)
      ..close();

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawPath(path.shift(const Offset(0, 1)), shadowPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, borderPaint);

    final fillPaint = Paint()
      ..color = const Color(0xFFFC6011)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

