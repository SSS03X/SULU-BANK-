import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
              _ProfileHeader(onBack: () => Navigator.pop(context)),
              const SizedBox(height: 28),
              _ProfileAvatar(),
              const SizedBox(height: 24),
              _VerifiedBadge(),
              const SizedBox(height: 24),
              Text('Аккаунт', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProfileRow(icon: Icons.person_outline_rounded, iconColor: AppColors.accentPrimary, label: 'Имя', value: 'Кадырбеков Элхан', isFirst: true),
                    _ProfileRow(icon: Icons.phone_outlined, iconColor: const Color(0xFF3D9BFF), label: 'Телефон', value: '+996 700 123 456'),
                    _ProfileRow(icon: Icons.mail_outline_rounded, iconColor: const Color(0xFFFFAA00), label: 'Email', value: 'elkhan@sulu.kg'),
                    _ProfileRow(icon: Icons.cake_outlined, iconColor: const Color(0xFF7C3AED), label: 'Дата рождения', value: '12.06.1998', isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Безопасность', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProfileActionRow(
                      icon: Icons.shield_outlined,
                      iconColor: AppColors.accentPrimary,
                      label: 'Центр безопасности',
                      isFirst: true,
                      onTap: () => Navigator.pushNamed(context, '/security'),
                    ),
                    _ProfileActionRow(
                      icon: Icons.fingerprint_rounded,
                      iconColor: const Color(0xFF3D9BFF),
                      label: 'Passkeys',
                      onTap: () => Navigator.pushNamed(context, '/security'),
                    ),
                    _ProfileActionRow(
                      icon: Icons.devices_rounded,
                      iconColor: const Color(0xFF7C3AED),
                      label: 'Устройства',
                      isLast: true,
                      onTap: () => _showDevicesSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Настройки', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ProfileActionRow(
                      icon: Icons.notifications_outlined,
                      iconColor: const Color(0xFFFFAA00),
                      label: 'Уведомления',
                      isFirst: true,
                      onTap: () => Navigator.pushNamed(context, '/notifications'),
                    ),
                    _ProfileActionRow(
                      icon: Icons.help_outline_rounded,
                      iconColor: const Color(0xFF00D4AA),
                      label: 'Поддержка',
                      isLast: true,
                      onTap: () => Navigator.pushNamed(context, '/support'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GlassCard(
                padding: const EdgeInsets.all(16),
                borderRadius: BorderRadius.circular(16),
                borderColor: const Color(0xFFFF3D3D).withValues(alpha: 0.3),
                child: GestureDetector(
                  onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/phone', (_) => false),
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
                        child: Text(
                          'Выйти из аккаунта',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: const Color(0xFFFF3D3D),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFF3D3D), size: 14),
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

  void _showDevicesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _DevicesSheet(),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.onBack});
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
        Text('Профиль', style: AppTextStyles.headlineLarge),
        const SizedBox(width: 90),
      ],
    );
  }
}

// ── Avatar ─────────────────────────────────────────────────────────────────────

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentMuted,
              border: Border.all(color: AppColors.accentPrimary, width: 2.5),
              boxShadow: [
                BoxShadow(color: AppColors.accentPrimary.withValues(alpha: 0.2), blurRadius: 24, spreadRadius: 2),
              ],
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.accentPrimary, size: 40),
          ),
          const SizedBox(height: 14),
          Text('Кадырбеков Элхан', style: AppTextStyles.headlineLarge),
          const SizedBox(height: 4),
          Text('Клиент с 2024 года', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}

// ── Verified badge ─────────────────────────────────────────────────────────────

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: BorderRadius.circular(14),
      borderColor: AppColors.accentPrimary.withValues(alpha: 0.3),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: AppColors.accentPrimary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Верифицированный аккаунт', style: AppTextStyles.labelMedium.copyWith(color: AppColors.accentPrimary, fontWeight: FontWeight.w600)),
                Text('KYC пройден • Полный доступ', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Row widgets ────────────────────────────────────────────────────────────────

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.isFirst = false,
    this.isLast = false,
  });
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                    const SizedBox(height: 2),
                    Text(value, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Container(height: 1, color: AppColors.borderSubtle, margin: const EdgeInsets.only(left: 68)),
      ],
    );
  }
}

class _ProfileActionRow extends StatelessWidget {
  const _ProfileActionRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500))),
                const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textTertiary, size: 14),
              ],
            ),
          ),
        ),
        if (!isLast)
          Container(height: 1, color: AppColors.borderSubtle, margin: const EdgeInsets.only(left: 68)),
      ],
    );
  }
}

// ── Devices bottom sheet ───────────────────────────────────────────────────────

class _DevicesSheet extends StatelessWidget {
  const _DevicesSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF141414),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.borderSubtle, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Text('Подключённые устройства', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 16),
          _DeviceRow(name: 'iPhone 15 Pro Max', detail: 'Текущее • Алматы', isCurrent: true),
          const SizedBox(height: 10),
          _DeviceRow(name: 'MacBook M3 Pro', detail: '2 дня назад • Бишкек', isCurrent: false),
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.name, required this.detail, required this.isCurrent});
  final String name;
  final String detail;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.bgTertiary, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.devices_rounded, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(detail, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          if (isCurrent)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.accentMuted, borderRadius: BorderRadius.circular(100)),
              child: Text('Текущее', style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary)),
            )
          else
            const Icon(Icons.close_rounded, color: AppColors.textTertiary, size: 18),
        ],
      ),
    );
  }
}
