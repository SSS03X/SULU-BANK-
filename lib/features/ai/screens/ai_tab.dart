import 'dart:math' show pi;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class AiTab extends StatelessWidget {
  const AiTab({super.key});

  static const _insights = [
    _InsightData(
      Icons.trending_down_rounded,
      Color(0xFFFF3D3D),
      'Расходы выше нормы',
      'Апрельские траты на 23% выше чем в марте.',
    ),
    _InsightData(
      Icons.savings_outlined,
      Color(0xFFD1FF00),
      'Можно сэкономить',
      'Готовя дома 3 раза в неделю, сэкономишь ~\$800/мес.',
    ),
    _InsightData(
      Icons.replay_rounded,
      Color(0xFF7C3AED),
      'Повторяющиеся платежи',
      '4 подписки — \$74.96/мес. Проверь нужные.',
    ),
  ];

  static const _prompts = ['Как сэкономить?', 'Анализ расходов', 'Инвест идеи', 'Бюджет'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _AiHeader(),
          const SizedBox(height: 24),
          const _FinancialScore(),
          const SizedBox(height: 24),
          Text('Инсайты', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 12),
          for (final ins in _insights) ...[
            _InsightCard(data: ins),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          Text('Быстрые вопросы', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _prompts.map((p) => _QuickChip(label: p)).toList(),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/ai_chat'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.accentMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppColors.accentPrimary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Задать вопрос AI советнику...',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_rounded, color: AppColors.accentPrimary, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _AiHeader extends StatelessWidget {
  const _AiHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI Советник', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 2),
            Text(
              'Персональная аналитика',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.accentPrimary.withValues(alpha: 0.25),
                AppColors.accentPrimary.withValues(alpha: 0.1),
              ],
            ),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
          ),
          child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accentPrimary, size: 22),
        ),
      ],
    );
  }
}

// ── Financial score ───────────────────────────────────────────────────────────

class _FinancialScore extends StatelessWidget {
  const _FinancialScore();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 0.78),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeOutCubic,
            builder: (_, progress, child) => SizedBox(
              width: 100,
              height: 100,
              child: CustomPaint(
                painter: _ScoreGaugePainter(progress: progress),
                child: Center(
                  child: Text(
                    '${(78 * progress).toInt()}',
                    style: AppTextStyles.displayMedium.copyWith(fontSize: 28),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Финансовый\nрейтинг', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Хорошо',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.accentPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Тратишь разумно, но есть возможность роста.',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreGaugePainter extends CustomPainter {
  const _ScoreGaugePainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = pi * 0.75;
    const totalSweep = pi * 1.5;

    canvas.drawArc(
      rect,
      startAngle,
      totalSweep,
      false,
      Paint()
        ..color = AppColors.bgTertiary
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    if (progress <= 0) return;

    canvas.drawArc(
      rect,
      startAngle,
      totalSweep * progress,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + totalSweep,
          colors: const [Color(0xFFFF3D3D), Color(0xFFFFAA00), Color(0xFFD1FF00)],
          tileMode: TileMode.clamp,
        ).createShader(rect)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ScoreGaugePainter old) => old.progress != progress;
}

// ── Insight card ──────────────────────────────────────────────────────────────

class _InsightData {
  const _InsightData(this.icon, this.color, this.title, this.subtitle);
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.data});
  final _InsightData data;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, color: data.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(data.subtitle, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Quick chip ────────────────────────────────────────────────────────────────

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
