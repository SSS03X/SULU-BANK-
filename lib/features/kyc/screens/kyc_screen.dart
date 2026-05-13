import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _step = 0;

  static const _steps = ['Лицевая сторона', 'Обратная сторона', 'Селфи'];
  static const _icons = [
    Icons.credit_card_outlined,
    Icons.credit_card_outlined,
    Icons.face_retouching_natural_outlined,
  ];
  static const _hints = [
    'Поместите лицевую сторону\nпаспорта в рамку',
    'Переверните паспорт\nи поместите в рамку',
    'Смотрите прямо в камеру\nи уберите очки',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
    } else {
      Navigator.pushReplacementNamed(context, '/kyc_loading');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            children: [
              _KycHeader(step: _step, onBack: () => Navigator.pop(context)),
              const SizedBox(height: 32),
              Text(
                'Верификация личности',
                style: AppTextStyles.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Шаг ${_step + 1} из 3 — ${_steps[_step]}',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              _Viewfinder(
                ctrl: _ctrl,
                icon: _icons[_step],
                isSelfie: _step == 2,
              ),
              const Spacer(),
              Text(
                _hints[_step],
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _KycButton(
                label: _step < 2 ? 'Сфотографировать' : 'Завершить верификацию',
                onTap: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _KycHeader extends StatelessWidget {
  const _KycHeader({required this.step, required this.onBack});
  final int step;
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
            child: Text(
              'Назад',
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ),
        Row(
          children: List.generate(3, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(left: 6),
            width: i == step ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= step ? AppColors.accentPrimary : AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(100),
            ),
          )),
        ),
      ],
    );
  }
}

// ── Viewfinder ────────────────────────────────────────────────────────────────

class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.ctrl, required this.icon, required this.isSelfie});
  final AnimationController ctrl;
  final IconData icon;
  final bool isSelfie;

  @override
  Widget build(BuildContext context) {
    final w = isSelfie ? 240.0 : 280.0;
    final h = isSelfie ? 240.0 : 190.0;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgSecondary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(isSelfie ? 120 : 16),
              border: Border.all(color: AppColors.borderSubtle),
            ),
          ),
          Center(child: Icon(icon, color: AppColors.bgTertiary, size: 64)),
          if (!isSelfie) ...[
            const Positioned(top: 0, left: 0, child: _Corner()),
            const Positioned(top: 0, right: 0, child: _Corner(flipH: true)),
            const Positioned(bottom: 0, left: 0, child: _Corner(flipV: true)),
            const Positioned(bottom: 0, right: 0, child: _Corner(flipH: true, flipV: true)),
            AnimatedBuilder(
              animation: ctrl,
              builder: (_, child) => Positioned(
                top: 8 + ctrl.value * (h - 16),
                left: 16,
                right: 16,
                child: const _ScanLine(),
              ),
            ),
          ],
          if (isSelfie)
            AnimatedBuilder(
              animation: ctrl,
              builder: (_, child) => Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentPrimary.withValues(alpha: 0.3 + ctrl.value * 0.7),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentPrimary.withValues(alpha: 0.15 + ctrl.value * 0.25),
                      blurRadius: 20,
                      spreadRadius: 4,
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

class _Corner extends StatelessWidget {
  const _Corner({this.flipH = false, this.flipV = false});
  final bool flipH;
  final bool flipV;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flipH ? -1 : 1,
      scaleY: flipV ? -1 : 1,
      child: SizedBox(
        width: 28,
        height: 28,
        child: Stack(
          children: [
            Container(
              width: 28,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.accentPrimary,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.7),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            Container(
              width: 3,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.accentPrimary,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.7),
                    blurRadius: 6,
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

class _ScanLine extends StatelessWidget {
  const _ScanLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accentPrimary.withValues(alpha: 0),
            AppColors.accentPrimary,
            AppColors.accentPrimary.withValues(alpha: 0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPrimary.withValues(alpha: 0.7),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

// ── Button ────────────────────────────────────────────────────────────────────

class _KycButton extends StatefulWidget {
  const _KycButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_KycButton> createState() => _KycButtonState();
}

class _KycButtonState extends State<_KycButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.accentPrimary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            widget.label,
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.bgPrimary,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
