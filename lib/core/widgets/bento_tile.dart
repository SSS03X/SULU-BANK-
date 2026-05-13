import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Bento Grid cell — the fundamental layout block for the dashboard.
///
/// Wrap in [Expanded] at the call site to control flex within a Row.
/// Scale-on-press (0.98) is built in when [onTap] is provided.
class BentoTile extends StatefulWidget {
  const BentoTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.color = AppColors.bgSecondary,
    this.borderColor = AppColors.borderSubtle,
    this.onTap,
    this.height,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;
  final double? height;
  final double? width;

  @override
  State<BentoTile> createState() => _BentoTileState();
}

class _BentoTileState extends State<BentoTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap!();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: widget.borderRadius,
            border: Border.all(color: widget.borderColor),
          ),
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
  }
}
