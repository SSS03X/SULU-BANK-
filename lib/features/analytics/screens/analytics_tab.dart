import 'dart:math' show max, min, pi;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class AnalyticsTab extends StatefulWidget {
  const AnalyticsTab({super.key});

  @override
  State<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends State<AnalyticsTab> with SingleTickerProviderStateMixin {
  int _period = 1;
  late AnimationController _entryCtrl;

  static const _incomeDatasets = [
    [3200.0, 3200.0, 3200.0, 3200.0, 3200.0, 3200.0, 3200.0],
    [3000.0, 3000.0, 3200.0, 3200.0, 3500.0, 3200.0, 3300.0, 3400.0, 3200.0, 3600.0, 3400.0, 3800.0],
    [28000.0, 31000.0, 35000.0, 33000.0, 38000.0, 36000.0, 40000.0, 39000.0, 42000.0, 44000.0, 41000.0, 46000.0],
  ];
  static const _expenseDatasets = [
    [420.0, 850.0, 1200.0, 680.0, 1450.0, 920.0, 540.0],
    [1200.0, 980.0, 1450.0, 1100.0, 1680.0, 1320.0, 890.0, 1550.0, 1200.0, 1400.0, 1050.0, 1800.0],
    [8500.0, 7200.0, 9100.0, 8800.0, 10200.0, 9500.0, 11000.0, 10500.0, 9800.0, 11500.0, 10800.0, 12000.0],
  ];
  static const _xLabels = [
    ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
    ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек'],
    ['2020', '2021', '2022', '2023', '2024', '2025'],
  ];
  static const _totalIncome = ['22,400', '39,600', '433,000'];
  static const _totalExpense = ['6,060', '14,725', '118,600'];
  static const _pnl = ['+16,340', '+24,875', '+314,400'];
  static const _pnlPct = ['+2.34%', '+8.4%', '+18.5%'];

  static const _categories = [
    _CategoryData('Еда и рестораны', '3,420', 0.42, Color(0xFFD1FF00)),
    _CategoryData('Покупки', '2,100', 0.27, Color(0xFF3D9BFF)),
    _CategoryData('Транспорт', '1,280', 0.18, Color(0xFF7C3AED)),
    _CategoryData('Подписки', '890', 0.13, Color(0xFFFF3D3D)),
  ];

  static const _volumeSparkline = [12000.0, 14500.0, 11000.0, 15000.0, 13500.0, 16000.0, 14725.0];
  static const _pnlSparkline = [1.2, 1.8, 0.9, 2.1, 1.6, 2.8, 2.34];
  static const _growthSparkline = [10.0, 12.4, 14.0, 13.2, 15.5, 17.0, 18.5];
  static const _cashbackSparkline = [180.0, 210.0, 195.0, 240.0, 220.0, 255.0, 268.0];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TerminalHeader(period: _period),
          const SizedBox(height: 16),
          // P&L summary bar
          _PnlSummaryBar(pnl: _pnl[_period], pnlPct: _pnlPct[_period]),
          const SizedBox(height: 16),
          // Dual chart
          GlassCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                // Legend + period toggle
                Row(
                  children: [
                    _LegendDot(color: AppColors.accentPrimary, label: 'Доходы'),
                    const SizedBox(width: 14),
                    _LegendDot(color: const Color(0xFFFF6B6B), label: 'Расходы'),
                    const Spacer(),
                    _PeriodToggle(period: _period, onChanged: (p) => setState(() => _period = p)),
                  ],
                ),
                const SizedBox(height: 12),
                _DualAnimatedChart(
                  incomeData: _incomeDatasets[_period],
                  expenseData: _expenseDatasets[_period],
                  xLabels: _xLabels[_period],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Bento grid 2x2
          _BentoGrid(
            income: _totalIncome[_period],
            expense: _totalExpense[_period],
            volumeSparkline: _volumeSparkline,
            pnlSparkline: _pnlSparkline,
            growthSparkline: _growthSparkline,
            cashbackSparkline: _cashbackSparkline,
          ),
          const SizedBox(height: 20),
          // Asset allocation
          Text('Распределение расходов', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 12),
          _AllocationDonut(categories: _categories),
          const SizedBox(height: 14),
          for (final c in _categories) ...[
            _CategoryBar(data: c),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          // Goals CTA
          _GoalsCta(),
        ],
      ),
    );
  }
}

// ── Terminal header ────────────────────────────────────────────────────────────

class _TerminalHeader extends StatelessWidget {
  const _TerminalHeader({required this.period});
  final int period;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}  '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pro Аналитика', style: AppTextStyles.headlineLarge),
              const SizedBox(height: 3),
              Text(dateStr, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF50).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4CAF50),
                  boxShadow: [BoxShadow(color: const Color(0xFF4CAF50).withValues(alpha: 0.6), blurRadius: 4)],
                ),
              ),
              Text('Live', style: AppTextStyles.labelSmall.copyWith(color: const Color(0xFF4CAF50), fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

// ── P&L summary bar ────────────────────────────────────────────────────────────

class _PnlSummaryBar extends StatelessWidget {
  const _PnlSummaryBar({required this.pnl, required this.pnlPct});
  final String pnl;
  final String pnlPct;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.accentPrimary.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Чистый доход', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                    const SizedBox(height: 4),
                    Text(
                      '$pnl сом',
                      style: AppTextStyles.headlineLarge.copyWith(color: AppColors.accentPrimary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accentPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      pnlPct,
                      style: AppTextStyles.headlineSmall.copyWith(color: AppColors.accentPrimary),
                    ),
                    Text('P&L', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Legend dot ─────────────────────────────────────────────────────────────────

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 4)],
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

// ── Period toggle ──────────────────────────────────────────────────────────────

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({required this.period, required this.onChanged});
  final int period;
  final ValueChanged<int> onChanged;

  static const _labels = ['7Д', '1М', '1Г'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 3; i++)
            GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: period == i ? AppColors.accentPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _labels[i],
                  style: AppTextStyles.labelSmall.copyWith(
                    color: period == i ? AppColors.bgPrimary : AppColors.textSecondary,
                    fontWeight: period == i ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Dual animated chart ────────────────────────────────────────────────────────

class _DualAnimatedChart extends StatefulWidget {
  const _DualAnimatedChart({required this.incomeData, required this.expenseData, required this.xLabels});
  final List<double> incomeData;
  final List<double> expenseData;
  final List<String> xLabels;

  @override
  State<_DualAnimatedChart> createState() => _DualAnimatedChartState();
}

class _DualAnimatedChartState extends State<_DualAnimatedChart> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late AnimationController _drawCtrl;
  late Animation<double> _anim;
  late Animation<double> _drawAnim;
  List<double> _prevIncome = [];
  List<double> _prevExpense = [];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);

    // Draw-on animation runs once on first mount (1.4 s, spring curve)
    _drawCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _drawAnim = CurvedAnimation(
      parent: _drawCtrl,
      curve: const Cubic(0.16, 1.0, 0.3, 1.0),
    );
    _ctrl.forward();
    _drawCtrl.forward();
  }

  @override
  void didUpdateWidget(_DualAnimatedChart old) {
    super.didUpdateWidget(old);
    if (old.incomeData != widget.incomeData) {
      _prevIncome = old.incomeData;
      _prevExpense = old.expenseData;
      _ctrl.forward(from: 0);
      // Re-draw on period change
      _drawCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _drawCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_anim, _drawAnim]),
          builder: (_, _) => SizedBox(
            height: 170,
            width: double.infinity,
            child: CustomPaint(
              painter: _DualChartPainter(
                prevIncome: _prevIncome,
                prevExpense: _prevExpense,
                incomeData: widget.incomeData,
                expenseData: widget.expenseData,
                progress: _anim.value,
                drawProgress: _drawAnim.value,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _XAxisLabels(labels: widget.xLabels),
      ],
    );
  }
}

class _DualChartPainter extends CustomPainter {
  const _DualChartPainter({
    required this.prevIncome,
    required this.prevExpense,
    required this.incomeData,
    required this.expenseData,
    required this.progress,
    required this.drawProgress,
  });
  final List<double> prevIncome;
  final List<double> prevExpense;
  final List<double> incomeData;
  final List<double> expenseData;
  final double progress;
  final double drawProgress;

  @override
  void paint(Canvas canvas, Size size) {
    if (incomeData.isEmpty || expenseData.isEmpty) return;

    final allCurrent = [...incomeData, ...expenseData];
    final allPrev = [...prevIncome, ...prevExpense];
    final combined = [...allCurrent, if (allPrev.isNotEmpty) ...allPrev];
    final maxVal = combined.fold<double>(double.negativeInfinity, max);
    final minVal = combined.fold<double>(double.infinity, min);
    final range = (maxVal - minVal).abs();
    final eff = range < 1e-6 ? 1.0 : range;

    const padTop = 12.0;
    const padBottom = 6.0;

    // Grid lines always fully visible
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (int i = 1; i <= 3; i++) {
      final y = padTop + (size.height - padTop - padBottom) * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Clip to animated width so lines "draw on" from left to right
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * drawProgress, size.height));
    _drawLine(canvas, size, prevIncome, incomeData, AppColors.accentPrimary, padTop, padBottom, minVal, eff);
    _drawLine(canvas, size, prevExpense, expenseData, const Color(0xFFFF6B6B), padTop, padBottom, minVal, eff);
    canvas.restore();
  }

  void _drawLine(
    Canvas canvas, Size size,
    List<double> prev, List<double> curr,
    Color color,
    double padTop, double padBottom,
    double minVal, double eff,
  ) {
    final count = curr.length;
    final interpolated = List.generate(count, (i) {
      final p = i < prev.length ? prev[i] : 0.0;
      return p + (curr[i] - p) * progress;
    });

    Offset pt(int i, double v) {
      final x = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
      final y = padTop + (1.0 - (v - minVal) / eff) * (size.height - padTop - padBottom);
      return Offset(x, y);
    }

    final pts = List.generate(count, (i) => pt(i, interpolated[i]));
    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final dx = (pts[i + 1].dx - pts[i].dx) * 0.45;
      linePath.cubicTo(
        pts[i].dx + dx, pts[i].dy,
        pts[i + 1].dx - dx, pts[i + 1].dy,
        pts[i + 1].dx, pts[i + 1].dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Last point glow dot
    final last = pts.last;
    canvas.drawCircle(last, 5, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(last, 3.5, Paint()..color = AppColors.bgSecondary);
    canvas.drawCircle(last, 3.5, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_DualChartPainter old) =>
      old.progress != progress || old.incomeData != incomeData;
}

class _XAxisLabels extends StatelessWidget {
  const _XAxisLabels({required this.labels});
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    const maxShow = 7;
    final toShow = labels.length <= maxShow
        ? labels
        : [for (int i = 0; i < maxShow; i++) labels[(i * (labels.length - 1) ~/ (maxShow - 1))]];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: toShow
          .map((l) => Text(l, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10)))
          .toList(),
    );
  }
}

// ── Bento grid ─────────────────────────────────────────────────────────────────

class _BentoGrid extends StatelessWidget {
  const _BentoGrid({
    required this.income,
    required this.expense,
    required this.volumeSparkline,
    required this.pnlSparkline,
    required this.growthSparkline,
    required this.cashbackSparkline,
  });
  final String income;
  final String expense;
  final List<double> volumeSparkline;
  final List<double> pnlSparkline;
  final List<double> growthSparkline;
  final List<double> cashbackSparkline;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _BentoTile(
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.accentPrimary,
                label: 'Доходы',
                value: '$income сом',
                change: '+12.4%',
                isPositive: true,
                sparkData: growthSparkline,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.trending_down_rounded,
                iconColor: const Color(0xFFFF6B6B),
                label: 'Расходы',
                value: '$expense сом',
                change: '+8.1%',
                isPositive: false,
                sparkData: volumeSparkline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BentoTile(
                icon: Icons.show_chart_rounded,
                iconColor: const Color(0xFF7C3AED),
                label: 'P&L день',
                value: '+2.34%',
                change: 'vs вчера',
                isPositive: true,
                sparkData: pnlSparkline,
                changeIsLabel: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.percent_rounded,
                iconColor: const Color(0xFFFFAA00),
                label: 'Кэшбек',
                value: '268 сом',
                change: '+18.2%',
                isPositive: true,
                sparkData: cashbackSparkline,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.change,
    required this.isPositive,
    required this.sparkData,
    this.changeIsLabel = false,
  });
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String change;
  final bool isPositive;
  final List<double> sparkData;
  final bool changeIsLabel;

  @override
  Widget build(BuildContext context) {
    final positiveColor = const Color(0xFF4CAF50);
    final negativeColor = const Color(0xFFFF6B6B);
    final changeColor = changeIsLabel ? AppColors.textTertiary : (isPositive ? positiveColor : negativeColor);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, color: iconColor, size: 15),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: changeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      change,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: changeColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10)),
              const SizedBox(height: 3),
              Text(
                value,
                style: AppTextStyles.headlineSmall.copyWith(fontSize: 15, letterSpacing: -0.3),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              _Sparkline(data: sparkData, color: isPositive ? iconColor : negativeColor),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sparkline ──────────────────────────────────────────────────────────────────

class _Sparkline extends StatelessWidget {
  const _Sparkline({required this.data, required this.color});
  final List<double> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => CustomPaint(
          painter: _SparklinePainter(data: data, progress: v, color: color),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.data, required this.progress, required this.color});
  final List<double> data;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final maxV = data.reduce(max);
    final minV = data.reduce(min);
    final eff = (maxV - minV).abs() < 1e-6 ? 1.0 : (maxV - minV);

    Offset pt(int i, double v) {
      final x = i / (data.length - 1) * size.width;
      final y = size.height - (v - minV) / eff * size.height * 0.85 - size.height * 0.08;
      return Offset(x, y);
    }

    final pts = List.generate(data.length, (i) => pt(i, data[i]));
    final visible = pts.sublist(0, max(2, (pts.length * progress).round()));

    final linePath = Path()..moveTo(visible.first.dx, visible.first.dy);
    for (int i = 0; i < visible.length - 1; i++) {
      final dx = (visible[i + 1].dx - visible[i].dx) * 0.4;
      linePath.cubicTo(
        visible[i].dx + dx, visible[i].dy,
        visible[i + 1].dx - dx, visible[i + 1].dy,
        visible[i + 1].dx, visible[i + 1].dy,
      );
    }

    // Fill
    final fillPath = Path.from(linePath)
      ..lineTo(visible.last.dx, size.height)
      ..lineTo(visible.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.progress != progress;
}

// ── Allocation donut ───────────────────────────────────────────────────────────

class _AllocationDonut extends StatelessWidget {
  const _AllocationDonut({required this.categories});
  final List<_CategoryData> categories;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 88,
          height: 88,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (_, v, child) => CustomPaint(
              painter: _DonutPainter(categories: categories, progress: v),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: categories.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(c.label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                  ),
                  Text(
                    '${(c.percent * 100).toInt()}%',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.categories, required this.progress});
  final List<_CategoryData> categories;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    const strokeWidth = 14.0;
    const startAngle = -pi / 2;

    double sweep = 0;
    for (final c in categories) {
      final arcSweep = 2 * pi * c.percent * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + sweep,
        arcSweep,
        false,
        Paint()
          ..color = c.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
      sweep += arcSweep;
    }

    canvas.drawCircle(
      center,
      radius - strokeWidth / 2 - 1,
      Paint()..color = AppColors.bgSecondary,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.progress != progress;
}

// ── Category bar ───────────────────────────────────────────────────────────────

class _CategoryData {
  const _CategoryData(this.label, this.amount, this.percent, this.color);
  final String label;
  final String amount;
  final double percent;
  final Color color;
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.data});
  final _CategoryData data;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: data.color,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: data.color.withValues(alpha: 0.5), blurRadius: 4)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(data.label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
                ],
              ),
              Text(
                '${data.amount} сом',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Stack(
              children: [
                Container(height: 4, color: AppColors.bgTertiary),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: data.percent),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) => FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: data.color,
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [BoxShadow(color: data.color.withValues(alpha: 0.5), blurRadius: 4)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${(data.percent * 100).toInt()}% от общих расходов',
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// ── Goals CTA ──────────────────────────────────────────────────────────────────

class _GoalsCta extends StatelessWidget {
  const _GoalsCta();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/goals'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.accentMuted,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: AppColors.accentPrimary.withValues(alpha: 0.2), blurRadius: 8)],
                  ),
                  child: const Icon(Icons.flag_outlined, color: AppColors.accentPrimary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Финансовые цели',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Отслеживайте прогресс накоплений',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.accentPrimary, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
