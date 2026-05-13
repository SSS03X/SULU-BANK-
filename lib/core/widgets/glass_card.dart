import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Glassmorphism container — wraps any child in a frosted-glass surface.
///
/// Used for modals, overlapping tiles, tab bars, and any element that needs
/// depth against the dark scaffold. The blur + subtle white overlay create
/// the illusion of frosted glass without actual translucency.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blurSigma = 15.0,
    this.overlayOpacity = 0.03,
    this.borderColor = AppColors.borderSubtle,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  /// Blur intensity — 15 is the Sulu standard.
  final double blurSigma;

  /// Subtle white overlay on top of the blur (default: 0.03 ≈ 3%).
  final double overlayOpacity;

  final Color borderColor;

  /// Override the tinted background. When null, uses the white overlay at
  /// [overlayOpacity].
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.white.withValues(alpha: overlayOpacity),
            borderRadius: borderRadius,
            border: Border.all(color: borderColor),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
