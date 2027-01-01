import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/aafiya_colors.dart';

class ProgressRing extends StatelessWidget {
  final double progress; // 0..1
  final double size;
  final double strokeWidth;
  final Widget? child;
  final List<Color>? colors;

  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 86,
    this.strokeWidth = 8,
    this.child,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AafiyaColors.isDark(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0.0, 1.0),
          strokeWidth: strokeWidth,
          trackColor: isDark ? AafiyaColors.darkSurfaceSoft : AafiyaColors.lightSurface,
          colors: colors ?? const [AafiyaColors.primaryStart, AafiyaColors.secondaryStart],
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final List<Color> colors;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final arcPaint = Paint()
      ..shader = SweepGradient(
        colors: [...colors, colors.first],
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}
