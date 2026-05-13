import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _notifications = [
    _NotifData(
      icon: Icons.arrow_downward_rounded,
      color: Color(0xFFD1FF00),
      title: 'Получен перевод',
      body: 'Aibek Mambetov отправил вам \$150.00',
      time: '2 мин назад',
      isRead: false,
    ),
    _NotifData(
      icon: Icons.security_rounded,
      color: Color(0xFFFF3D3D),
      title: 'Уведомление безопасности',
      body: 'Обнаружен вход с нового устройства iPhone 14',
      time: '1 ч назад',
      isRead: false,
    ),
    _NotifData(
      icon: Icons.percent_rounded,
      color: Color(0xFF7C3AED),
      title: 'Кэшбек начислен',
      body: 'За апрель начислено \$12.40 кэшбека на счёт',
      time: '3 ч назад',
      isRead: true,
    ),
    _NotifData(
      icon: Icons.swap_horiz_rounded,
      color: Color(0xFF3D9BFF),
      title: 'Перевод выполнен',
      body: 'Перевод \$300.00 в Bakai Bank успешно выполнен',
      time: 'Вчера',
      isRead: true,
    ),
    _NotifData(
      icon: Icons.credit_card_outlined,
      color: Color(0xFFFFAA00),
      title: 'Карта активирована',
      body: 'Ваша карта SULU BANK *3749 успешно активирована',
      time: 'Вчера',
      isRead: true,
    ),
    _NotifData(
      icon: Icons.campaign_outlined,
      color: Color(0xFFD1FF00),
      title: 'Акция до конца месяца',
      body: 'Получите 3% кэшбека в ресторанах до 31 мая',
      time: '2 дня назад',
      isRead: true,
    ),
    _NotifData(
      icon: Icons.bolt_rounded,
      color: Color(0xFF00D4AA),
      title: 'Коммунальный платёж',
      body: 'Оплата КБД \$42.80 прошла успешно',
      time: '3 дня назад',
      isRead: true,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = _NotifData(
          icon: _notifications[i].icon,
          color: _notifications[i].color,
          title: _notifications[i].title,
          body: _notifications[i].body,
          time: _notifications[i].time,
          isRead: true,
        );
      }
    });
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: _NotifHeader(
                unread: _unreadCount,
                onBack: () => Navigator.pop(context),
                onMarkAll: _markAllRead,
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                itemCount: _notifications.length,
                separatorBuilder: (_, i) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _NotifCard(
                  data: _notifications[i],
                  onTap: () => setState(() {
                    _notifications[i] = _NotifData(
                      icon: _notifications[i].icon,
                      color: _notifications[i].color,
                      title: _notifications[i].title,
                      body: _notifications[i].body,
                      time: _notifications[i].time,
                      isRead: true,
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _NotifHeader extends StatelessWidget {
  const _NotifHeader({
    required this.unread,
    required this.onBack,
    required this.onMarkAll,
  });
  final int unread;
  final VoidCallback onBack;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    return Row(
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
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            children: [
              Text('Уведомления', style: AppTextStyles.headlineSmall),
              if (unread > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentPrimary,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '$unread',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.bgPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (unread > 0)
          GestureDetector(
            onTap: onMarkAll,
            child: Text(
              'Прочитать все',
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary),
            ),
          ),
      ],
    );
  }
}

// ── Notification card ─────────────────────────────────────────────────────────

class _NotifData {
  const _NotifData({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String time;
  final bool isRead;
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.data, required this.onTap});
  final _NotifData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(18),
        borderColor: data.isRead ? AppColors.borderSubtle : data.color.withValues(alpha: 0.35),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(data.icon, color: data.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data.title,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: data.isRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        data.time,
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.body,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: data.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (!data.isRead) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: data.color,
                    boxShadow: [
                      BoxShadow(
                        color: data.color.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
