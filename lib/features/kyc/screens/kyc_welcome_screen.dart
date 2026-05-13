import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class KycWelcomeScreen extends StatefulWidget {
  const KycWelcomeScreen({super.key});

  @override
  State<KycWelcomeScreen> createState() => _KycWelcomeScreenState();
}

class _KycWelcomeScreenState extends State<KycWelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static const _benefits = [
    (Icons.account_balance_wallet_outlined, 'Снятие лимитов', 'Переводы до 500 000 сом в день'),
    (Icons.lock_open_outlined, 'Полный доступ', 'Все функции банка без ограничений'),
    (Icons.shield_outlined, 'Защита аккаунта', 'Дополнительный уровень безопасности'),
    (Icons.speed_rounded, 'Быстрая верификация', 'Займёт не более 3 минут'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideUp,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        'Вернуться',
                        style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.accentMuted,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.4), width: 1.5),
                    ),
                    child: const Icon(Icons.verified_user_outlined, color: AppColors.accentPrimary, size: 34),
                  ),
                  const SizedBox(height: 20),
                  Text('Верификация\nаккаунта', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 10),
                  Text(
                    'Подтвердите личность, чтобы\nразблокировать все возможности',
                    style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 28),
                  ...(_benefits.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      borderRadius: BorderRadius.circular(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.accentMuted,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(b.$1, color: AppColors.accentPrimary, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.$2,
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  b.$3,
                                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ))),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(context, '/kyc'),
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.accentPrimary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Начать верификацию',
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
        ),
      ),
    );
  }
}
