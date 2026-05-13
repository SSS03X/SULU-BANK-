import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/providers/auth_provider.dart';

class KycSuccessScreen extends StatefulWidget {
  const KycSuccessScreen({super.key});

  @override
  State<KycSuccessScreen> createState() => _KycSuccessScreenState();
}

class _KycSuccessScreenState extends State<KycSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkCtrl;
  late AnimationController _contentCtrl;
  late Animation<double> _checkScale;
  late Animation<double> _checkOpacity;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();

    _checkCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();
    _contentCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

    _checkScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _checkCtrl, curve: Curves.easeOut));

    _checkOpacity = CurvedAnimation(parent: _checkCtrl, curve: Curves.easeIn);

    _contentFade = CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut);
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOutCubic));

    _checkCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _contentCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            children: [
              const Spacer(),
              ScaleTransition(
                scale: _checkScale,
                child: FadeTransition(
                  opacity: _checkOpacity,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accentMuted,
                      border: Border.all(color: AppColors.accentPrimary, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentPrimary.withValues(alpha: 0.3),
                          blurRadius: 32,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.check_rounded, color: AppColors.accentPrimary, size: 52),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _contentFade,
                child: SlideTransition(
                  position: _contentSlide,
                  child: Column(
                    children: [
                      Text('Верификация\nпройдена!', style: AppTextStyles.displayMedium, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      Text(
                        'Ваш аккаунт подтверждён.\nВсе ограничения сняты.',
                        style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      GlassCard(
                        padding: const EdgeInsets.all(20),
                        borderRadius: BorderRadius.circular(20),
                        child: Column(
                          children: [
                            _BenefitRow(
                              icon: Icons.account_balance_wallet_outlined,
                              label: 'Лимит переводов',
                              value: '500 000 сом/день',
                              valueColor: AppColors.accentPrimary,
                            ),
                            const SizedBox(height: 14),
                            _BenefitRow(
                              icon: Icons.credit_card_outlined,
                              label: 'Статус аккаунта',
                              value: 'Верифицирован',
                              valueColor: const Color(0xFF4CAF50),
                            ),
                            const SizedBox(height: 14),
                            _BenefitRow(
                              icon: Icons.percent_rounded,
                              label: 'Кэшбек',
                              value: '3.0% повышен',
                              valueColor: AppColors.accentPrimary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _contentFade,
                child: GestureDetector(
                  onTap: () async {
                    await context.read<AuthProvider>().completeKyc();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.accentPrimary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Перейти в приложение',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.bgPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.label, required this.value, required this.valueColor});
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textTertiary, size: 18),
        const SizedBox(width: 10),
        Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.labelMedium.copyWith(color: valueColor, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
