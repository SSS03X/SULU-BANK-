import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../wrapped/screens/wrapped_screen.dart';
import '../../../core/widgets/mesh_gradient_bg.dart';
import '../../../core/widgets/pressable.dart';
import '../../analytics/screens/analytics_tab.dart';
import '../../cards/screens/cards_tab.dart';
import '../../ai/screens/ai_tab.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  static const _tabs = [
    _HomeDashboard(),
    AnalyticsTab(),
    CardsTab(),
    AiTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: MeshGradientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: _tabIndex,
                  children: _tabs,
                ),
              ),
              BottomNavBar(
                currentIndex: _tabIndex,
                onTap: (i) => setState(() => _tabIndex = i),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Home dashboard ────────────────────────────────────────────────────────────

class _HomeDashboard extends StatefulWidget {
  const _HomeDashboard();

  @override
  State<_HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<_HomeDashboard>
    with SingleTickerProviderStateMixin {
  int _segment = 0;
  late AnimationController _loadCtrl;

  // cubic-bezier(0.16, 1, 0.3, 1) — the snappy spring
  static const _kSpring = Cubic(0.16, 1.0, 0.3, 1.0);

  @override
  void initState() {
    super.initState();
    _loadCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _loadCtrl.dispose();
    super.dispose();
  }

  Widget _stagger(Widget child, double start) {
    final end = (start + 0.40).clamp(0.0, 1.0);
    final fade = CurvedAnimation(
      parent: _loadCtrl,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _loadCtrl, curve: Interval(start, end, curve: _kSpring)),
    );
    return FadeTransition(opacity: fade, child: SlideTransition(position: slide, child: child));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        children: [
          _stagger(_TopBar(phone: auth.maskedPhone), 0.00),
          const SizedBox(height: 20),
          if (!auth.kycCompleted) ...[
            _stagger(const _KycBanner(), 0.06),
            const SizedBox(height: 14),
          ],
          _stagger(const _BalanceCard(), 0.12),
          const SizedBox(height: 14),
          _stagger(const _WrappedBanner(), 0.18),
          const SizedBox(height: 14),
          _stagger(
            _ToggleRow(segment: _segment, onChanged: (i) => setState(() => _segment = i)),
            0.24,
          ),
          const SizedBox(height: 20),
          _stagger(const _QuickActions(), 0.30),
          const SizedBox(height: 14),
          _stagger(const _TransactionsArea(), 0.37),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ── Top bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({required this.phone});
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/profile'),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgTertiary,
              border: Border.all(color: AppColors.accentPrimary, width: 2),
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.textSecondary, size: 22),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Добро пожаловать,',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                'Элхан Кадырбеков',
                style: AppTextStyles.headlineSmall.copyWith(color: AppColors.accentPrimary),
              ),
            ],
          ),
        ),
        _TopBarButton(
          icon: Icons.notifications_outlined,
          onTap: () => Navigator.pushNamed(context, '/notifications'),
        ),
        const SizedBox(width: 8),
        _TopBarButton(
          icon: Icons.shield_outlined,
          onTap: () => Navigator.pushNamed(context, '/security'),
        ),
      ],
    );
  }
}

class _TopBarButton extends StatelessWidget {
  const _TopBarButton({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 18),
      ),
    );
  }
}

// ── KYC banner ────────────────────────────────────────────────────────────────

class _KycBanner extends StatefulWidget {
  const _KycBanner();

  @override
  State<_KycBanner> createState() => _KycBannerState();
}

class _KycBannerState extends State<_KycBanner> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        Navigator.pushNamed(context, '/kyc_welcome');
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.accentPrimary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, child) => Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.1 + _pulseCtrl.value * 0.07),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08 + _pulseCtrl.value * 0.08),
                        blurRadius: 14,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.verified_user_outlined, color: Colors.black, size: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Пройдите верификацию KYC',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Снимите лимиты · Полный доступ',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.black.withValues(alpha: 0.6),
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_forward_rounded, color: Colors.black, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Balance card ──────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Container(
                width: 240,
                height: 200,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.75,
                    colors: [Color(0xFF0D2B1A), Colors.transparent],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Мой счёт', style: AppTextStyles.labelMedium),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.bgTertiary,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Text('*3749', style: AppTextStyles.labelSmall),
                      ),
                    ],
                  ),
                  const Spacer(),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(text: '12 480', style: AppTextStyles.displayLarge),
                        const WidgetSpan(child: SizedBox(width: 5)),
                        TextSpan(
                          text: 'сом',
                          style: AppTextStyles.headlineLarge.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '≈ \$140.00',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Toggle row ────────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.segment, required this.onChanged});
  final int segment;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _GhostButton(
          label: 'Настроить',
          onTap: () => Navigator.pushNamed(context, '/services'),
        ),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Segment(label: 'Список', active: segment == 0, onTap: () => onChanged(0)),
              _Segment(label: 'График', active: segment == 1, onTap: () => onChanged(1)),
            ],
          ),
        ),
      ],
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Text(label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.accentMuted : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: active ? AppColors.accentPrimary : AppColors.textSecondary,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.add_rounded,
            label: 'Пополнить',
            onTap: () => Navigator.pushNamed(context, '/payments'),
          ),
        ),
        Expanded(
          child: _ActionTile(
            icon: Icons.swap_horiz_rounded,
            label: 'Перевод',
            onTap: () => Navigator.pushNamed(context, '/transfer'),
          ),
        ),
        Expanded(
          child: _ActionTile(
            icon: Icons.list_alt_rounded,
            label: 'Услуги',
            onTap: () => Navigator.pushNamed(context, '/services'),
          ),
        ),
        Expanded(
          child: _ActionTile(
            icon: Icons.qr_code_scanner_rounded,
            label: 'QR Оплата',
            onTap: () => Navigator.pushNamed(context, '/qr'),
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.90,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgSecondary,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Icon(icon, color: AppColors.textPrimary, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Transactions area ─────────────────────────────────────────────────────────

class _TransactionsArea extends StatelessWidget {
  const _TransactionsArea();

  static const _txns = [
    _TxnData('Aibek M.', 'Входящий перевод', '+150.00', true, Color(0xFFD1FF00)),
    _TxnData('КБД', 'Коммунальные услуги', '-42.80', false, Color(0xFFFF3D3D)),
    _TxnData('Супермаркет', 'Покупки', '-28.50', false, Color(0xFFFFAA00)),
    _TxnData('Zalina K.', 'Исходящий перевод', '-75.00', false, Color(0xFF7C3AED)),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Последние операции',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/cashback'),
                  child: Text(
                    'Все',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary),
                  ),
                ),
              ],
            ),
          ),
          for (int i = 0; i < _txns.length; i++) ...[
            _TxnTile(data: _txns[i]),
            if (i < _txns.length - 1)
              Container(height: 1, color: AppColors.borderSubtle, margin: const EdgeInsets.only(left: 68)),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _TxnData {
  const _TxnData(this.title, this.subtitle, this.amount, this.isIncome, this.color);
  final String title;
  final String subtitle;
  final String amount;
  final bool isIncome;
  final Color color;
}

class _TxnTile extends StatelessWidget {
  const _TxnTile({required this.data});
  final _TxnData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: data.color.withValues(alpha: 0.12),
            ),
            child: Icon(
              data.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: data.color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                ),
                Text(data.subtitle, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Text(
            data.amount,
            style: AppTextStyles.labelMedium.copyWith(
              color: data.isIncome ? AppColors.accentPrimary : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Wrapped banner ─────────────────────────────────────────────────────────────

class _WrappedBanner extends StatefulWidget {
  const _WrappedBanner();

  @override
  State<_WrappedBanner> createState() => _WrappedBannerState();
}

class _WrappedBannerState extends State<_WrappedBanner> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, _, _) => const WrappedScreen(),
            transitionsBuilder: (_, anim, _, child) => SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
              child: child,
            ),
            transitionDuration: const Duration(milliseconds: 420),
          ),
        );
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (_, _) => Container(
            width: double.infinity,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  AppColors.accentPrimary.withValues(alpha: 0.28 + _pulseCtrl.value * 0.38),
                  Colors.transparent,
                  AppColors.accentPrimary.withValues(alpha: 0.08 + _pulseCtrl.value * 0.18),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentPrimary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '✦   МАЙ 2025',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.accentPrimary,
                              fontSize: 10,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Посмотри свои\nитоги за май',
                          style: AppTextStyles.headlineSmall.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Открыть',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.accentPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_rounded, color: AppColors.accentPrimary, size: 12),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 80,
                    height: 56,
                    child: CustomPaint(painter: _WrappedMiniBarsPainter(pulse: _pulseCtrl.value)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WrappedMiniBarsPainter extends CustomPainter {
  final double pulse;
  _WrappedMiniBarsPainter({required this.pulse});

  static const _vals = [0.35, 0.55, 0.4, 0.7, 0.5, 0.85, 0.6, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final count = _vals.length;
    const gap = 3.0;
    final barW = (size.width - gap * (count - 1)) / count;
    for (int i = 0; i < count; i++) {
      final x = i * (barW + gap);
      // last bar pulses slightly
      final v = i == count - 1 ? (_vals[i] * (0.88 + pulse * 0.12)) : _vals[i];
      final h = size.height * v;
      final y = size.height - h;
      final isActive = i == count - 1;
      final color = isActive
          ? AppColors.accentPrimary.withValues(alpha: 0.7 + pulse * 0.3)
          : Colors.white.withValues(alpha: 0.15 + _vals[i] * 0.12);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, barW, h), const Radius.circular(2)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_WrappedMiniBarsPainter old) => old.pulse != pulse;
}

