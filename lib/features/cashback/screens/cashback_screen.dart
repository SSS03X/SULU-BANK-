import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class CashbackScreen extends StatelessWidget {
  const CashbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              _CashbackHeader(),
              SizedBox(height: 44),
              _HeroAmount(),
              SizedBox(height: 36),
              _PlanCard(),
              SizedBox(height: 36),
              _SavingsRow(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _CashbackHeader extends StatelessWidget {
  const _CashbackHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              'Вернуться',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.textPrimary),
            ),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            _HeaderAvatar(color: AppColors.bgSecondary),
            Positioned(
              left: 22,
              child: _HeaderAvatar(color: AppColors.bgTertiary),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeaderAvatar extends StatelessWidget {
  const _HeaderAvatar({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: AppColors.borderSubtle, width: 1.5),
      ),
    );
  }
}

// ── Hero amount ───────────────────────────────────────────────────────────────

class _HeroAmount extends StatelessWidget {
  const _HeroAmount();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '0',
                style: AppTextStyles.displayLarge.copyWith(fontSize: 64),
              ),
              const WidgetSpan(child: SizedBox(width: 6)),
              TextSpan(
                text: '\$',
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'КЭШБЕК ЗА АПРЕЛЬ',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 2.0,
          ),
        ),
      ],
    );
  }
}

// ── Plan card ─────────────────────────────────────────────────────────────────

class _PlanCard extends StatelessWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'БАЗОВЫЙ',
                style: AppTextStyles.headlineSmall.copyWith(
                  letterSpacing: 1.2,
                ),
              ),
              const Icon(
                Icons.more_horiz_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 28),
          const _AnimatedCashbackArc(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 8),
              Text('Активный план', style: AppTextStyles.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Animated arc ──────────────────────────────────────────────────────────────

class _AnimatedCashbackArc extends StatelessWidget {
  const _AnimatedCashbackArc();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 0.82),
      duration: const Duration(milliseconds: 1600),
      curve: Curves.easeOutCubic,
      builder: (_, progress, child) {
        return SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(200, 200),
                painter: _ArcPainter(progress: progress),
              ),
              // Inner circle
              Container(
                width: 152,
                height: 152,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bgSecondary,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'КЭШБЕК',
                      style: AppTextStyles.labelSmall.copyWith(
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '1.5%',
                      style: AppTextStyles.displayMedium.copyWith(
                        fontSize: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Arc painter ───────────────────────────────────────────────────────────────

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.progress});
  final double progress;

  static const _strokeWidth = 12.0;
  // Start at 12 o'clock (-π/2), sweep ~300 degrees max
  static const _startAngle = -pi / 2;
  static const _maxSweep = pi * 1.67; // ≈ 300°

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - _strokeWidth / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.bgTertiary
        ..strokeWidth = _strokeWidth
        ..style = PaintingStyle.stroke,
    );

    if (progress <= 0) return;

    final sweepActual = _maxSweep * progress;

    // Gradient arc
    final gradient = SweepGradient(
      startAngle: _startAngle,
      endAngle: _startAngle + _maxSweep,
      colors: const [Color(0xFFFF3D3D), Color(0xFFD1FF00)],
      tileMode: TileMode.clamp,
    );

    canvas.drawArc(
      rect,
      _startAngle,
      sweepActual,
      false,
      Paint()
        ..shader = gradient.createShader(rect)
        ..strokeWidth = _strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress;
}

// ── Savings row ───────────────────────────────────────────────────────────────

class _SavingsRow extends StatelessWidget {
  const _SavingsRow();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'СЕЙЧАС В СБЕРЕЖЕНИЯХ',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textTertiary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '0',
                style: AppTextStyles.displayMedium.copyWith(fontSize: 34),
              ),
              const WidgetSpan(child: SizedBox(width: 5)),
              TextSpan(
                text: '\$',
                style: AppTextStyles.headlineLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
