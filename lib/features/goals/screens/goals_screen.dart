import 'dart:math' show pi;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late Animation<double> _entryAnim;

  static const _goals = [
    _Goal(
      emoji: '',
      title: 'iPhone 16 Pro',
      category: 'Электроника',
      saved: 650,
      target: 1200,
      color: Color(0xFF3D9BFF),
      deadline: 'Июль 2025',
    ),
    _Goal(
      emoji: '',
      title: 'Отпуск в Дубае',
      category: 'Путешествия',
      saved: 1800,
      target: 3000,
      color: Color(0xFFFFAA00),
      deadline: 'Сентябрь 2025',
    ),
    _Goal(
      emoji: '',
      title: 'Резервный фонд',
      category: 'Безопасность',
      saved: 4200,
      target: 5000,
      color: Color(0xFF4CAF50),
      deadline: 'Декабрь 2025',
    ),
    _Goal(
      emoji: '',
      title: 'Новый ноутбук',
      category: 'Электроника',
      saved: 200,
      target: 2500,
      color: Color(0xFF7C3AED),
      deadline: 'Март 2026',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
    _entryAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  double get _totalSaved => _goals.fold(0, (s, g) => s + g.saved);
  double get _totalTarget => _goals.fold(0, (s, g) => s + g.target);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: FadeTransition(
          opacity: _entryAnim,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _GoalsHeader(onBack: () => Navigator.pop(context)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SummaryCard(saved: _totalSaved, target: _totalTarget),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Мои цели', style: AppTextStyles.headlineSmall),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.accentMuted,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.add_rounded, color: AppColors.accentPrimary, size: 16),
                                const SizedBox(width: 4),
                                Text('Добавить', style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (final goal in _goals) ...[
                        _GoalCard(goal: goal),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Models ─────────────────────────────────────────────────────────────────────

class _Goal {
  const _Goal({
    required this.emoji,
    required this.title,
    required this.category,
    required this.saved,
    required this.target,
    required this.color,
    required this.deadline,
  });
  final String emoji;
  final String title;
  final String category;
  final double saved;
  final double target;
  final Color color;
  final String deadline;

  double get progress => saved / target;
}

// ── Header ─────────────────────────────────────────────────────────────────────

class _GoalsHeader extends StatelessWidget {
  const _GoalsHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text('Вернуться', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
          ),
        ),
        Text('Цели', style: AppTextStyles.headlineLarge),
        const SizedBox(width: 90),
      ],
    );
  }
}

// ── Summary card ───────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.saved, required this.target});
  final double saved;
  final double target;

  @override
  Widget build(BuildContext context) {
    final progress = saved / target;
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (_, value, child) => SizedBox(
              width: 72,
              height: 72,
              child: CustomPaint(
                painter: _ArcPainter(progress: value, color: AppColors.accentPrimary),
                child: child,
              ),
            ),
            child: Center(
              child: Text(
                '${(progress * 100).toInt()}%',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.accentPrimary, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Общий прогресс', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                const SizedBox(height: 4),
                Text('\$${saved.toStringAsFixed(0)}', style: AppTextStyles.headlineLarge.copyWith(color: AppColors.accentPrimary)),
                Text('из \$${target.toStringAsFixed(0)}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Goal card ──────────────────────────────────────────────────────────────────

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});
  final _Goal goal;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(20),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: goal.progress),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (_, value, child) => SizedBox(
              width: 64,
              height: 64,
              child: CustomPaint(
                painter: _ArcPainter(progress: value, color: goal.color),
                child: child,
              ),
            ),
            child: Center(
              child: Text(
                goal.emoji.isNotEmpty ? goal.emoji : _categoryIcon(goal.category),
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        goal.title,
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: goal.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '${(goal.progress * 100).toInt()}%',
                        style: AppTextStyles.labelSmall.copyWith(color: goal.color, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(goal.category, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: goal.progress),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, child) => LinearProgressIndicator(
                      value: value,
                      backgroundColor: AppColors.bgTertiary,
                      valueColor: AlwaysStoppedAnimation(goal.color),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('\$${goal.saved.toStringAsFixed(0)}', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                    Text(goal.deadline, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _categoryIcon(String category) {
    return switch (category) {
      'Электроника' => '',
      'Путешествия' => '',
      'Безопасность' => '',
      _ => '',
    };
  }
}

// ── Arc painter ────────────────────────────────────────────────────────────────

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 5;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = color.withValues(alpha: 0.12);

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = color;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        progress * 2 * pi,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress || old.color != color;
}
