import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _categories = [
    _ServiceCategory(Icons.bolt_rounded, 'Комму-\nнальные', Color(0xFFFFAA00)),
    _ServiceCategory(Icons.phone_android_outlined, 'Мобильный', Color(0xFF3D9BFF)),
    _ServiceCategory(Icons.wifi_rounded, 'Интернет', Color(0xFFD1FF00)),
    _ServiceCategory(Icons.account_balance_outlined, 'Налоги', Color(0xFFFF3D3D)),
    _ServiceCategory(Icons.school_outlined, 'Образо-\nвание', Color(0xFF7C3AED)),
    _ServiceCategory(Icons.local_hospital_outlined, 'Медицина', Color(0xFF00D4AA)),
    _ServiceCategory(Icons.directions_bus_outlined, 'Транспорт', Color(0xFFFF6B35)),
    _ServiceCategory(Icons.more_horiz_rounded, 'Другое', Color(0xFF52525B)),
  ];

  static const _recent = [
    _RecentItem('Beeline KG', 'Мобильный', '-\$15.00', Icons.phone_android_outlined, Color(0xFF3D9BFF)),
    _RecentItem('КБД', 'Коммунальные', '-\$42.80', Icons.bolt_rounded, Color(0xFFFFAA00)),
    _RecentItem('Aknet', 'Интернет', '-\$12.00', Icons.wifi_rounded, Color(0xFFD1FF00)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ServicesHeader(onBack: () => Navigator.pop(context)),
                    const SizedBox(height: 24),
                    Text('Оплата услуг', style: AppTextStyles.displayMedium),
                    const SizedBox(height: 20),
                    _ServicesSearchBar(controller: _searchCtrl),
                    const SizedBox(height: 24),
                    Text('Категории', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.82,
                      ),
                      itemCount: _categories.length,
                      itemBuilder: (_, i) => _CategoryTile(item: _categories[i]),
                    ),
                    const SizedBox(height: 24),
                    Text('Недавние платежи', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: 12),
                    for (final r in _recent) ...[
                      _RecentTile(item: r),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 24),
                    _FeaturedBanner(),
                    const SizedBox(height: 32),
                  ],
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

class _ServicesHeader extends StatelessWidget {
  const _ServicesHeader({required this.onBack});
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accentMuted,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
          ),
          child: Row(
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
                'Все провайдеры онлайн',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Search bar ────────────────────────────────────────────────────────────────

class _ServicesSearchBar extends StatefulWidget {
  const _ServicesSearchBar({required this.controller});
  final TextEditingController controller;

  @override
  State<_ServicesSearchBar> createState() => _ServicesSearchBarState();
}

class _ServicesSearchBarState extends State<_ServicesSearchBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() => setState(() {}));
  }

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
                  controller: widget.controller,
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Поиск услуг',
                    hintStyle: AppTextStyles.bodyLarge.copyWith(color: AppColors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              if (widget.controller.text.isNotEmpty)
                GestureDetector(
                  onTap: widget.controller.clear,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: const Icon(Icons.close_rounded, color: AppColors.textTertiary, size: 18),
                  ),
                )
              else
                const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Category tile ─────────────────────────────────────────────────────────────

class _ServiceCategory {
  const _ServiceCategory(this.icon, this.label, this.color);
  final IconData icon;
  final String label;
  final Color color;
}

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({required this.item});
  final _ServiceCategory item;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              decoration: BoxDecoration(
                color: _pressed
                    ? widget.item.color.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _pressed
                      ? widget.item.color.withValues(alpha: 0.4)
                      : AppColors.borderSubtle,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: widget.item.color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.item.icon, size: 18, color: widget.item.color),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.item.label,
                    style: AppTextStyles.labelSmall.copyWith(fontSize: 10),
                    textAlign: TextAlign.center,
                    maxLines: 2,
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

// ── Recent tile ───────────────────────────────────────────────────────────────

class _RecentItem {
  const _RecentItem(this.name, this.category, this.amount, this.icon, this.color);
  final String name;
  final String category;
  final String amount;
  final IconData icon;
  final Color color;
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.item});
  final _RecentItem item;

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
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(item.category,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.amount,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text('Повторить',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Featured banner ───────────────────────────────────────────────────────────

class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.accentMuted,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.qr_code_scanner_rounded,
                color: AppColors.accentPrimary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Оплата по QR', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 4),
                Text('Сканируйте QR любого провайдера',
                    style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/qr'),
            child: const Icon(Icons.arrow_forward_ios_rounded,
                color: AppColors.accentPrimary, size: 16),
          ),
        ],
      ),
    );
  }
}
