import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum SuluButtonVariant { primary, secondary, ghost }

/// Sulu Bank's atomic button.
///
/// - **primary**: Lime fill (#D1FF00), dark label — main CTA.
/// - **secondary**: 10%-Lime fill, Lime label — supporting actions.
/// - **ghost**: Transparent fill, subtle border, muted label — destructive / tertiary.
///
/// All variants scale to 0.98 on press and fade to 40% when disabled.
class SuluButton extends StatefulWidget {
  const SuluButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SuluButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final SuluButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double height;

  @override
  State<SuluButton> createState() => _SuluButtonState();
}

class _SuluButtonState extends State<SuluButton> {
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.isLoading;

  Color get _bg => switch (widget.variant) {
        SuluButtonVariant.primary   => AppColors.accentPrimary,
        SuluButtonVariant.secondary => AppColors.accentMuted,
        SuluButtonVariant.ghost     => Colors.transparent,
      };

  Color get _fg => switch (widget.variant) {
        SuluButtonVariant.primary   => AppColors.bgPrimary,
        SuluButtonVariant.secondary => AppColors.accentPrimary,
        SuluButtonVariant.ghost     => AppColors.textSecondary,
      };

  BoxBorder? get _border => switch (widget.variant) {
        SuluButtonVariant.ghost => Border.all(color: AppColors.borderSubtle),
        _                       => null,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: _disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onPressed!();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: _disabled ? 0.4 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(16),
              border: _border,
            ),
            alignment: Alignment.center,
            child: widget.isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _fg,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: _fg, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: _fg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
