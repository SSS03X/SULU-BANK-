import 'dart:math' show sin, cos, pi;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Subtle animated mesh-gradient background.
/// Wrap once at screen level; uses RepaintBoundary so the rest of the
/// widget tree is NOT invalidated on every animation frame.
class MeshGradientBackground extends StatefulWidget {
  const MeshGradientBackground({super.key, required this.child});
  final Widget child;

  @override
  State<MeshGradientBackground> createState() => _MeshGradientBackgroundState();
}

class _MeshGradientBackgroundState extends State<MeshGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: AppColors.bgPrimary)),
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, _) => CustomPaint(painter: _MeshPainter(t: _ctrl.value)),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _MeshPainter extends CustomPainter {
  const _MeshPainter({required this.t});
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    // Lime bloom — upper-left, slow drift
    _blob(
      canvas,
      Offset(
        size.width * (0.10 + 0.14 * sin(t * pi * 2)),
        size.height * (0.06 + 0.10 * cos(t * pi * 1.7)),
      ),
      size.width * 0.52,
      AppColors.accentPrimary,
      0.048,
    );

    // Lime bloom — lower-right, medium drift
    _blob(
      canvas,
      Offset(
        size.width * (0.85 + 0.13 * cos(t * pi * 1.5)),
        size.height * (0.74 + 0.11 * sin(t * pi * 2.1)),
      ),
      size.width * 0.42,
      AppColors.accentPrimary,
      0.028,
    );

    // Deep-green volume — center, slow oscillation
    _blob(
      canvas,
      Offset(
        size.width * (0.46 + 0.09 * sin(t * pi * 3.1 + 1.0)),
        size.height * (0.40 + 0.13 * cos(t * pi * 2.4 + 0.5)),
      ),
      size.width * 0.35,
      const Color(0xFF1A3300),
      0.11,
    );
  }

  void _blob(Canvas canvas, Offset center, double radius, Color color, double alpha) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.t != t;
}
