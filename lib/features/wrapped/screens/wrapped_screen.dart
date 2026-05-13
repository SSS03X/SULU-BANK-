import 'dart:math' show sin, cos, pi;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class WrappedScreen extends StatefulWidget {
  const WrappedScreen({super.key});

  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends State<WrappedScreen> with TickerProviderStateMixin {
  int _page = 0;
  static const int _kTotal = 4;
  static const Duration _kSlideDuration = Duration(seconds: 7);

  late AnimationController _progressCtrl;
  late AnimationController _contentCtrl;
  late AnimationController _bgCtrl;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 10))..repeat();
    _progressCtrl = AnimationController(vsync: this, duration: _kSlideDuration);
    _progressCtrl.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_paused && mounted) _goNext();
    });
    _contentCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _progressCtrl.forward();
    _contentCtrl.forward();
  }

  @override
  void dispose() {
    _progressCtrl.dispose();
    _contentCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  void _goNext() {
    if (!mounted) return;
    if (_page < _kTotal - 1) {
      setState(() => _page++);
      _reset();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _goPrev() {
    if (_page > 0) {
      setState(() => _page--);
      _reset();
    }
  }

  void _reset() {
    _progressCtrl
      ..reset()
      ..forward();
    _contentCtrl
      ..reset()
      ..forward();
  }

  void _pause() {
    setState(() => _paused = true);
    _progressCtrl.stop();
  }

  void _resume() {
    setState(() => _paused = false);
    _progressCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Animated background blobs
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bgCtrl,
                builder: (_, _) => CustomPaint(
                  painter: _BlobPainter(t: _bgCtrl.value, page: _page),
                ),
              ),
            ),
            // Tap zones: left 1/3 → prev, right 2/3 → next
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _goPrev,
                    onLongPressStart: (_) => _pause(),
                    onLongPressEnd: (_) => _resume(),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _goNext,
                    onLongPressStart: (_) => _pause(),
                    onLongPressEnd: (_) => _resume(),
                  ),
                ),
              ],
            ),
            // UI overlay
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StoryProgressBar(current: _page, total: _kTotal, ctrl: _progressCtrl),
                        const SizedBox(height: 16),
                        _StoryHeader(onClose: () => Navigator.of(context).pop()),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      transitionBuilder: (child, anim) {
                        final scale = Tween<double>(begin: 1.06, end: 1.0).animate(
                          CurvedAnimation(parent: anim, curve: const Cubic(0.16, 1.0, 0.3, 1.0)),
                        );
                        return AnimatedBuilder(
                          animation: anim,
                          builder: (_, c) {
                            final sigma = (1.0 - anim.value).clamp(0.0, 1.0) * 9.0;
                            final inner = ScaleTransition(
                              scale: scale,
                              child: FadeTransition(opacity: anim, child: c),
                            );
                            return sigma > 0.5
                                ? ImageFiltered(
                                    imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                                    child: inner,
                                  )
                                : inner;
                          },
                          child: child,
                        );
                      },
                      child: _buildSlide(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide() {
    return switch (_page) {
      0 => _SlideIntro(key: const ValueKey(0), ctrl: _contentCtrl),
      1 => _SlideSpending(key: const ValueKey(1), ctrl: _contentCtrl),
      2 => _SlideAi(key: const ValueKey(2), ctrl: _contentCtrl),
      3 => _SlideProfile(key: const ValueKey(3), ctrl: _contentCtrl),
      _ => const SizedBox.shrink(),
    };
  }
}

// ── Story progress bar ─────────────────────────────────────────────────────────

class _StoryProgressBar extends StatelessWidget {
  const _StoryProgressBar({required this.current, required this.total, required this.ctrl});
  final int current;
  final int total;
  final AnimationController ctrl;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        return Expanded(
          child: Container(
            height: 2.5,
            margin: EdgeInsets.only(right: i < total - 1 ? 4 : 0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(2),
            ),
            clipBehavior: Clip.hardEdge,
            child: Align(
              alignment: Alignment.centerLeft,
              child: i < current
                  ? Container(color: AppColors.accentPrimary, width: double.infinity)
                  : i == current
                      ? AnimatedBuilder(
                          animation: ctrl,
                          builder: (_, _) => FractionallySizedBox(
                            widthFactor: ctrl.value,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.accentPrimary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          ),
        );
      }),
    );
  }
}

// ── Story header ───────────────────────────────────────────────────────────────

class _StoryHeader extends StatelessWidget {
  const _StoryHeader({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.accentPrimary,
          ),
          child: Center(
            child: Text(
              'S',
              style: AppTextStyles.labelMedium.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Sulu Bank',
          style: AppTextStyles.labelMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.accentPrimary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.4)),
          ),
          child: Text(
            'Wrapped',
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary),
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onClose,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
            ),
            child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }
}

// ── Animated blob background ───────────────────────────────────────────────────

class _BlobPainter extends CustomPainter {
  final double t;
  final int page;

  _BlobPainter({required this.t, required this.page});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);

    final colors = const [
      Color(0xFFD1FF00),
      Color(0xFFFF8C00),
      Color(0xFF00E5FF),
      Color(0xFF9C27B0),
    ];
    final col = colors[page % colors.length];

    _blob(canvas, size,
      Offset(size.width * (0.15 + 0.28 * sin(t * pi * 2)), size.height * (0.18 + 0.14 * cos(t * pi * 2.3))),
      size.width * 0.55, col, 0.2,
    );
    _blob(canvas, size,
      Offset(size.width * (0.78 + 0.18 * cos(t * pi * 1.8)), size.height * (0.68 + 0.22 * sin(t * pi * 2.1))),
      size.width * 0.44, col, 0.12,
    );
    _blob(canvas, size,
      Offset(size.width * (0.5 + 0.3 * sin(t * pi * 3.1 + 1.0)), size.height * (0.44 + 0.2 * cos(t * pi * 2.7 + 0.5))),
      size.width * 0.28, col, 0.07,
    );
  }

  void _blob(Canvas canvas, Size size, Offset center, double radius, Color color, double alpha) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), Colors.transparent],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_BlobPainter old) => old.t != t || old.page != page;
}

// ── Stagger-animated item ──────────────────────────────────────────────────────

// cubic-bezier(0.16, 1, 0.3, 1) — snappy spring used throughout
const _kSpring = Cubic(0.16, 1.0, 0.3, 1.0);

class _Anim extends StatelessWidget {
  const _Anim({required this.ctrl, required this.delay, required this.child});
  final AnimationController ctrl;
  final double delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final end = (delay + 0.42).clamp(0.0, 1.0);
    final fade = CurvedAnimation(
      parent: ctrl,
      curve: Interval(delay, end, curve: Curves.easeOut),
    );
    final slide = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
      CurvedAnimation(parent: ctrl, curve: Interval(delay, end, curve: _kSpring)),
    );
    return FadeTransition(opacity: fade, child: SlideTransition(position: slide, child: child));
  }
}

// ── Glassmorphism container ────────────────────────────────────────────────────

class _GlassBox extends StatelessWidget {
  const _GlassBox({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// СЛАЙД 1 — ИНТРО
// ══════════════════════════════════════════════════════════════════════════════

class _SlideIntro extends StatelessWidget {
  const _SlideIntro({super.key, required this.ctrl});
  final AnimationController ctrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 2),
          _Anim(
            ctrl: ctrl, delay: 0.0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.45)),
              ),
              child: Text(
                '✦   МАЙ 2025',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.accentPrimary,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _Anim(
            ctrl: ctrl, delay: 0.1,
            child: Text(
              'КАДЫРБЕКОВ\nЭЛХАН,',
              style: AppTextStyles.displayLarge.copyWith(fontSize: 42, height: 1.05, color: Colors.white),
            ),
          ),
          const SizedBox(height: 2),
          _Anim(
            ctrl: ctrl, delay: 0.2,
            child: Text(
              'ТВОЙ МАЙ\nВ ЦИФРАХ',
              style: AppTextStyles.displayLarge.copyWith(
                fontSize: 42,
                height: 1.05,
                color: AppColors.accentPrimary,
              ),
            ),
          ),
          const Spacer(flex: 1),
          _Anim(
            ctrl: ctrl, delay: 0.35,
            child: _GlassBox(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accentPrimary.withValues(alpha: 0.12),
                      border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.calendar_month_rounded, color: AppColors.accentPrimary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Период анализа',
                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.45)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '1 — 31 мая 2025',
                          style: AppTextStyles.labelMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '31 день',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(flex: 2),
          _Anim(
            ctrl: ctrl, delay: 0.5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app_rounded, color: Colors.white30, size: 15),
                const SizedBox(width: 6),
                Text(
                  'Нажмите, чтобы продолжить',
                  style: AppTextStyles.labelSmall.copyWith(color: Colors.white30),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// СЛАЙД 2 — ТРАТЫ
// ══════════════════════════════════════════════════════════════════════════════

class _SlideSpending extends StatelessWidget {
  const _SlideSpending({super.key, required this.ctrl});
  final AnimationController ctrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Anim(
            ctrl: ctrl, delay: 0.0,
            child: Text(
              'ТЫ — ЧЕМПИОН ПО\nПОКУПКАМ В КАТЕГОРИИ',
              style: AppTextStyles.labelMedium.copyWith(
                color: Colors.white.withValues(alpha: 0.55),
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _Anim(
            ctrl: ctrl, delay: 0.1,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    'ТЕХНИКА',
                    style: AppTextStyles.displayLarge.copyWith(
                      fontSize: 44,
                      color: AppColors.accentPrimary,
                      height: 1.0,
                    ),
                  ),
                ),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1200),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(color: AppColors.accentPrimary.withValues(alpha: 0.12), blurRadius: 20),
                    ],
                  ),
                  child: const Icon(Icons.laptop_mac_rounded, color: AppColors.accentPrimary, size: 28),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _Anim(
            ctrl: ctrl, delay: 0.18,
            child: Text(
              'Топ-трата: Apple Store',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.45)),
            ),
          ),
          const SizedBox(height: 18),
          _Anim(
            ctrl: ctrl, delay: 0.28,
            child: Row(
              children: [
                Expanded(
                  child: _GlassBox(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Потрачено',
                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.45)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '47 800',
                          style: AppTextStyles.headlineLarge.copyWith(color: Colors.white, fontSize: 24),
                        ),
                        Text(
                          'сом',
                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.45)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GlassBox(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'vs апрель',
                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.45)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+15%',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: const Color(0xFF4CAF50),
                            fontSize: 24,
                          ),
                        ),
                        Text(
                          'эффективнее',
                          style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.45)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _Anim(
            ctrl: ctrl, delay: 0.4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'СТРУКТУРА ТРАТ ПО МЕСЯЦАМ',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.35),
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 72,
                  width: double.infinity,
                  child: CustomPaint(painter: _MiniBarsPainter()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBarsPainter extends CustomPainter {
  static const _vals = [0.38, 0.52, 0.33, 0.67, 0.44, 0.78, 0.58, 0.82, 0.49, 0.62, 0.76, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final count = _vals.length;
    final gap = 3.0;
    final barW = (size.width - gap * (count - 1)) / count;
    for (int i = 0; i < count; i++) {
      final x = i * (barW + gap);
      final h = size.height * _vals[i];
      final y = size.height - h;
      final isActive = i == count - 1;
      final color = isActive
          ? AppColors.accentPrimary
          : Colors.white.withValues(alpha: 0.18 + _vals[i] * 0.14);
      if (isActive) {
        final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, barW, h), const Radius.circular(3));
        canvas.drawRRect(rect, Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.accentPrimary, AppColors.accentPrimary.withValues(alpha: 0.6)],
          ).createShader(Rect.fromLTWH(x, y, barW, h)));
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, barW, h), const Radius.circular(3)),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MiniBarsPainter old) => false;
}

// ══════════════════════════════════════════════════════════════════════════════
// СЛАЙД 3 — AI АНАЛИЗ
// ══════════════════════════════════════════════════════════════════════════════

class _SlideAi extends StatelessWidget {
  const _SlideAi({super.key, required this.ctrl});
  final AnimationController ctrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Anim(
            ctrl: ctrl, delay: 0.0,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.12),
                    border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.4)),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF00E5FF).withValues(alpha: 0.28), blurRadius: 14),
                    ],
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF00E5FF), size: 17),
                ),
                const SizedBox(width: 10),
                Text(
                  'SULU AI ЗАМЕТИЛ',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: const Color(0xFF00E5FF),
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Anim(
            ctrl: ctrl, delay: 0.1,
            child: Text(
              'ЭЛХАН, ТЫ\nОТЛОЖИЛ\nВ КОПИЛКУ',
              style: AppTextStyles.displayLarge.copyWith(fontSize: 36, height: 1.1, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          _Anim(
            ctrl: ctrl, delay: 0.22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '12 000',
                  style: AppTextStyles.displayLarge.copyWith(
                    fontSize: 58,
                    color: AppColors.accentPrimary,
                    height: 1.0,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 7, left: 8),
                  child: Text(
                    'сом',
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: AppColors.accentPrimary.withValues(alpha: 0.55),
                      fontSize: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Anim(
            ctrl: ctrl, delay: 0.3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.35)),
              ),
              child: Text(
                '✓   На 3 000 сом больше твоей цели!',
                style: AppTextStyles.labelSmall.copyWith(
                  color: const Color(0xFF4CAF50),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _Anim(
            ctrl: ctrl, delay: 0.38,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Прогресс цели',
                      style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.45)),
                    ),
                    Text(
                      '133%',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.accentPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      Container(height: 8, color: Colors.white.withValues(alpha: 0.08)),
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.accentPrimary, AppColors.accentPrimary.withValues(alpha: 0.65)],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Цель: 9 000 сом',
                      style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.38)),
                    ),
                    Text(
                      'Факт: 12 000 сом',
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          _Anim(
            ctrl: ctrl, delay: 0.5,
            child: _GlassBox(
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_rounded, color: Color(0xFF00E5FF), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Продолжай откладывать 12 000 сом ежемесячно — до Lamborghini осталось 23 месяца.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// СЛАЙД 4 — ФИНАНСОВЫЙ ПРОФИЛЬ
// ══════════════════════════════════════════════════════════════════════════════

class _SlideProfile extends StatefulWidget {
  const _SlideProfile({super.key, required this.ctrl});
  final AnimationController ctrl;

  @override
  State<_SlideProfile> createState() => _SlideProfileState();
}

class _SlideProfileState extends State<_SlideProfile> with SingleTickerProviderStateMixin {
  late AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Anim(
            ctrl: widget.ctrl, delay: 0.0,
            child: Text(
              'ТВОЙ ФИНАНСОВЫЙ\nПРОФИЛЬ',
              style: AppTextStyles.labelMedium.copyWith(
                color: Colors.white.withValues(alpha: 0.5),
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 18),
          _Anim(
            ctrl: widget.ctrl, delay: 0.1,
            child: AnimatedBuilder(
              animation: _glowCtrl,
              builder: (_, _) => Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentPrimary.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppColors.accentPrimary.withValues(alpha: 0.45 + _glowCtrl.value * 0.35),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentPrimary.withValues(alpha: 0.14 + _glowCtrl.value * 0.22),
                      blurRadius: 20 + _glowCtrl.value * 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.psychology_rounded, color: AppColors.accentPrimary, size: 38),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _Anim(
            ctrl: widget.ctrl, delay: 0.18,
            child: Text(
              'СТРАТЕГ',
              style: AppTextStyles.displayLarge.copyWith(
                fontSize: 52,
                color: AppColors.accentPrimary,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _Anim(
            ctrl: widget.ctrl, delay: 0.26,
            child: Text(
              'Ты входишь в топ 12% пользователей Sulu',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.5)),
            ),
          ),
          const SizedBox(height: 18),
          _Anim(
            ctrl: widget.ctrl, delay: 0.34,
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.3,
              children: const [
                _MiniStat(label: 'Сэкономлено', value: '+20%', color: Color(0xFF4CAF50)),
                _MiniStat(label: 'Цели', value: '4 / 4', color: AppColors.accentPrimary),
                _MiniStat(label: 'Переводов', value: '23', color: Colors.white),
                _MiniStat(label: 'Кэшбек', value: '680 сом', color: AppColors.accentPrimary),
              ],
            ),
          ),
          const Spacer(),
          _Anim(
            ctrl: widget.ctrl, delay: 0.5,
            child: const _ShareButton(),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.42)),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.labelMedium.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareButton extends StatefulWidget {
  const _ShareButton();

  @override
  State<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<_ShareButton> {
  bool _pressed = false;
  bool _shared = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) async {
        setState(() { _pressed = false; _shared = true; });
        HapticFeedback.mediumImpact();
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) setState(() => _shared = false);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          height: 58,
          decoration: BoxDecoration(
            color: _shared ? const Color(0xFF4CAF50) : AppColors.accentPrimary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentPrimary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _shared ? Icons.check_rounded : Icons.ios_share_rounded,
                color: Colors.black,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                _shared ? 'Скопировано!' : 'ПОДЕЛИТЬСЯ',
                style: AppTextStyles.labelMedium.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
