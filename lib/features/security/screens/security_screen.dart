import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  bool _passkeys = true;
  bool _biometrics = true;
  bool _twoFactor = false;
  bool _transactionAlerts = true;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SecurityHeader(onBack: () => Navigator.pop(context)),
              const SizedBox(height: 24),
              _SecurityBanner(pulseCtrl: _pulseCtrl),
              const SizedBox(height: 24),
              Text('Аутентификация', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingRow(
                      icon: Icons.fingerprint_rounded,
                      iconColor: AppColors.accentPrimary,
                      title: 'Passkeys (FIDO2)',
                      subtitle: 'Вход без пароля',
                      value: _passkeys,
                      onChanged: (v) => setState(() => _passkeys = v),
                      isFirst: true,
                    ),
                    _SettingRow(
                      icon: Icons.face_retouching_natural_outlined,
                      iconColor: const Color(0xFF3D9BFF),
                      title: 'Биометрия',
                      subtitle: 'Face ID / Touch ID',
                      value: _biometrics,
                      onChanged: (v) => setState(() => _biometrics = v),
                    ),
                    _SettingRow(
                      icon: Icons.security_rounded,
                      iconColor: const Color(0xFF7C3AED),
                      title: 'Двухфакторная аутентификация',
                      subtitle: 'SMS или email подтверждение',
                      value: _twoFactor,
                      onChanged: (v) => setState(() => _twoFactor = v),
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Уведомления', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                child: _SettingRow(
                  icon: Icons.notifications_outlined,
                  iconColor: const Color(0xFFFFAA00),
                  title: 'Уведомления о транзакциях',
                  subtitle: 'Push-уведомления о каждой операции',
                  value: _transactionAlerts,
                  onChanged: (v) => setState(() => _transactionAlerts = v),
                  isFirst: true,
                  isLast: true,
                ),
              ),
              const SizedBox(height: 20),
              Text('Устройства и доступ', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              _DeviceTile(
                name: 'iPhone 15 Pro Max',
                detail: 'Текущее устройство • Алматы',
                isCurrent: true,
              ),
              const SizedBox(height: 10),
              _DeviceTile(
                name: 'MacBook M3 Pro',
                detail: '2 дня назад • Бишкек',
                isCurrent: false,
              ),
              const SizedBox(height: 20),
              _DangerZone(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _SecurityHeader extends StatelessWidget {
  const _SecurityHeader({required this.onBack});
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
              'Вернуться',
              style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ),
        Text('Безопасность', style: AppTextStyles.headlineLarge),
        const SizedBox(width: 80),
      ],
    );
  }
}

// ── Security banner ───────────────────────────────────────────────────────────

class _SecurityBanner extends StatelessWidget {
  const _SecurityBanner({required this.pulseCtrl});
  final AnimationController pulseCtrl;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: pulseCtrl,
            builder: (_, child) => Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMuted,
                border: Border.all(
                  color: AppColors.accentPrimary.withValues(alpha: 0.3 + pulseCtrl.value * 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.1 + pulseCtrl.value * 0.2),
                    blurRadius: 20 + pulseCtrl.value * 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.shield_outlined,
                color: AppColors.accentPrimary,
                size: 30,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Биометрия активна', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Passkeys защищены • FIDO2',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.accentPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Уровень защиты: Высокий', style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Setting row ───────────────────────────────────────────────────────────────

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.isFirst = false,
    this.isLast = false,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
              _Toggle(value: value, onChanged: onChanged),
            ],
          ),
        ),
        if (!isLast)
          Container(height: 1, color: AppColors.borderSubtle, margin: const EdgeInsets.only(left: 70)),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 48,
        height: 28,
        decoration: BoxDecoration(
          color: value ? AppColors.accentMuted : AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: value ? AppColors.accentPrimary.withValues(alpha: 0.5) : AppColors.borderSubtle,
          ),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              top: 4,
              left: value ? 24 : 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: value ? AppColors.accentPrimary : AppColors.textTertiary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Device tile ───────────────────────────────────────────────────────────────

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.name, required this.detail, required this.isCurrent});
  final String name;
  final String detail;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.devices_rounded, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(detail,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          if (isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentMuted,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text('Текущее',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary)),
            )
          else
            const Icon(Icons.close_rounded, color: AppColors.textTertiary, size: 18),
        ],
      ),
    );
  }
}

// ── Danger zone ───────────────────────────────────────────────────────────────

class _DangerZone extends StatelessWidget {
  const _DangerZone();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      borderColor: const Color(0xFFFF3D3D).withValues(alpha: 0.3),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFF3D3D).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.logout_rounded, color: Color(0xFFFF3D3D), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Завершить все сеансы',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: const Color(0xFFFF3D3D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text('Выйти на всех устройствах',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFF3D3D), size: 14),
        ],
      ),
    );
  }
}
