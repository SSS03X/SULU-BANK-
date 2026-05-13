import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _searchCtrl = TextEditingController();
  final Set<int> _expanded = {};

  static const _faqs = [
    _FaqItem(
      'Как восстановить доступ к аккаунту?',
      'Нажмите «Забыли PIN?» на экране входа. Мы отправим код на ваш номер телефона для сброса.',
    ),
    _FaqItem(
      'Как заморозить карту?',
      'Перейдите в раздел «Карты» и нажмите переключатель «Заморозить». Карта будет заблокирована мгновенно.',
    ),
    _FaqItem(
      'Сколько времени занимает перевод?',
      'Переводы внутри Sulu Bank — мгновенно. На другие банки КР — до 1 рабочего дня.',
    ),
    _FaqItem(
      'Как подключить Passkeys?',
      'Перейдите в Безопасность → Passkeys (FIDO2) и включите переключатель. Потребуется биометрия.',
    ),
    _FaqItem(
      'Что такое кэшбек и как его получить?',
      'Кэшбек начисляется на все транзакции по тарифу вашего плана. Базовый план даёт 1.5%.',
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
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
              _SupportHeader(onBack: () => Navigator.pop(context)),
              const SizedBox(height: 24),
              Text('Центр помощи', style: AppTextStyles.displayMedium),
              const SizedBox(height: 6),
              Text('Мы всегда рядом', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 20),
              _SupportSearchBar(controller: _searchCtrl),
              const SizedBox(height: 24),
              // Bento grid
              _AiTile(onTap: () => Navigator.pushNamed(context, '/ai_chat')),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ContactTile(
                      icon: Icons.phone_rounded,
                      label: 'Позвонить',
                      subtitle: '0312 000 000',
                      color: const Color(0xFF3D9BFF),
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ContactTile(
                      icon: Icons.menu_book_outlined,
                      label: 'FAQ',
                      subtitle: '24 статьи',
                      color: const Color(0xFF7C3AED),
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ContactTile(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Telegram',
                      subtitle: '@sulubank',
                      color: const Color(0xFF00D4AA),
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ContactTile(
                      icon: Icons.mail_outline_rounded,
                      label: 'Email',
                      subtitle: 'support@sulu.kg',
                      color: const Color(0xFFFFAA00),
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text('Частые вопросы', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 12),
              for (int i = 0; i < _faqs.length; i++) ...[
                _FaqTile(
                  item: _faqs[i],
                  expanded: _expanded.contains(i),
                  onTap: () => setState(() {
                    if (_expanded.contains(i)) {
                      _expanded.remove(i);
                    } else {
                      _expanded.add(i);
                    }
                  }),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _SupportHeader extends StatelessWidget {
  const _SupportHeader({required this.onBack});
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
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: const Icon(Icons.headset_mic_outlined, color: AppColors.textSecondary, size: 18),
        ),
      ],
    );
  }
}

// ── Search bar ────────────────────────────────────────────────────────────────

class _SupportSearchBar extends StatelessWidget {
  const _SupportSearchBar({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              const Icon(Icons.search_rounded, color: AppColors.textTertiary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Как мы можем помочь?',
                    hintStyle: AppTextStyles.bodyLarge.copyWith(color: AppColors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ── AI tile (large) ───────────────────────────────────────────────────────────

class _AiTile extends StatefulWidget {
  const _AiTile({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_AiTile> createState() => _AiTileState();
}

class _AiTileState extends State<_AiTile> with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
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
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, child) => Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentMuted,
                    border: Border.all(
                      color: AppColors.accentPrimary
                          .withValues(alpha: 0.3 + _pulseCtrl.value * 0.5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentPrimary
                            .withValues(alpha: 0.08 + _pulseCtrl.value * 0.15),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.accentPrimary,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Чат с AI советником', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 4),
                    Text('Мгновенные ответы на\nфинансовые вопросы', style: AppTextStyles.bodyMedium),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.accentPrimary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Contact tile ──────────────────────────────────────────────────────────────

class _ContactTile extends StatefulWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_ContactTile> createState() => _ContactTileState();
}

class _ContactTileState extends State<_ContactTile> {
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
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(widget.icon, color: widget.color, size: 22),
              ),
              const SizedBox(height: 14),
              Text(
                widget.label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── FAQ tile ──────────────────────────────────────────────────────────────────

class _FaqItem {
  const _FaqItem(this.question, this.answer);
  final String question;
  final String answer;
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.item, required this.expanded, required this.onTap});
  final _FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.question,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedRotation(
                  turns: expanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.textTertiary,
                    size: 14,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(item.answer, style: AppTextStyles.bodyMedium),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
