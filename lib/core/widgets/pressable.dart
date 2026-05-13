import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// cubic-bezier(0.16, 1, 0.3, 1) — the "snappy spring" curve used by iOS
const _kSpring = Cubic(0.16, 1.0, 0.3, 1.0);

/// Drop-in GestureDetector replacement with spring-scale press feedback.
/// Replaces repetitive onTapDown/Up/Cancel + AnimatedScale patterns.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.haptic = true,
    this.pressDuration = const Duration(milliseconds: 120),
    this.releaseDuration = const Duration(milliseconds: 300),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final Duration pressDuration;
  final Duration releaseDuration;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.pressDuration);
    _scaleAnim = Tween<double>(begin: 1.0, end: widget.scale).animate(
      CurvedAnimation(parent: _ctrl, curve: _kSpring),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _down(_) {
    _ctrl.animateTo(1.0, duration: widget.pressDuration, curve: Curves.easeIn);
  }

  void _up(_) {
    _ctrl.animateTo(0.0, duration: widget.releaseDuration, curve: _kSpring);
    if (widget.haptic) HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  void _cancel() {
    _ctrl.animateTo(0.0, duration: widget.releaseDuration, curve: _kSpring);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? _down : null,
      onTapUp: enabled ? _up : null,
      onTapCancel: enabled ? _cancel : null,
      child: ScaleTransition(scale: _scaleAnim, child: widget.child),
    );
  }
}
