import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class CardsTab extends StatefulWidget {
  const CardsTab({super.key});

  @override
  State<CardsTab> createState() => _CardsTabState();
}

class _CardsTabState extends State<CardsTab> {
  bool _frozen = false;
  bool _cvvVisible = false;
  double _limit = 0.6;

  static const _transactions = [
    _TxData('Spotify', '-\$9.99', '12 мая', Icons.music_note_rounded, false),
    _TxData('Netflix', '-\$15.49', '10 мая', Icons.play_circle_outline_rounded, false),
    _TxData('Amazon', '-\$34.20', '8 мая', Icons.shopping_bag_outlined, false),
    _TxData('Пополнение', '+\$200.00', '5 мая', Icons.add_circle_outline_rounded, true),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardsHeader(onAdd: () {}),
          const SizedBox(height: 24),
          _VirtualCard(frozen: _frozen),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _FreezeCard(
                  frozen: _frozen,
                  onToggle: () => setState(() => _frozen = !_frozen),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CvvCard(
                  visible: _cvvVisible,
                  onTap: () => setState(() => _cvvVisible = !_cvvVisible),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _LimitCard(
            limit: _limit,
            onChanged: (v) => setState(() => _limit = v),
          ),
          const SizedBox(height: 24),
          Text('Последние операции', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 12),
          for (final t in _transactions) ...[
            _TransactionTile(data: t),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _CardsHeader extends StatelessWidget {
  const _CardsHeader({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Мои карты', style: AppTextStyles.headlineLarge),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.accentMuted,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, color: AppColors.accentPrimary, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Добавить',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.accentPrimary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Virtual card ──────────────────────────────────────────────────────────────

class _VirtualCard extends StatelessWidget {
  const _VirtualCard({required this.frozen});
  final bool frozen;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: frozen ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1C1C2E), Color(0xFF16213E), Color(0xFF0F3460)],
          ),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              right: 50,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.02),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SULU BANK',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white70,
                          letterSpacing: 2.0,
                        ),
                      ),
                      if (frozen)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            'Заморожена',
                            style: AppTextStyles.labelSmall.copyWith(color: Colors.blueAccent),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '**** **** **** 3749',
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Держатель',
                              style: AppTextStyles.labelSmall.copyWith(color: Colors.white38)),
                          const SizedBox(height: 2),
                          Text('IVAN IVANOV',
                              style: AppTextStyles.labelMedium.copyWith(color: Colors.white70)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Действует до',
                              style: AppTextStyles.labelSmall.copyWith(color: Colors.white38)),
                          const SizedBox(height: 2),
                          Text('12/28',
                              style: AppTextStyles.labelMedium.copyWith(color: Colors.white70)),
                        ],
                      ),
                      const Icon(Icons.credit_card_rounded, color: Colors.white24, size: 36),
                    ],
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

// ── Bento actions ─────────────────────────────────────────────────────────────

class _FreezeCard extends StatelessWidget {
  const _FreezeCard({required this.frozen, required this.onToggle});
  final bool frozen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                frozen ? Icons.ac_unit_rounded : Icons.ac_unit_outlined,
                color: frozen ? Colors.blueAccent : AppColors.textSecondary,
                size: 22,
              ),
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 44,
                  height: 26,
                  padding: EdgeInsets.only(left: frozen ? 20 : 2, top: 2, bottom: 2),
                  decoration: BoxDecoration(
                    color: frozen ? Colors.blueAccent : AppColors.bgTertiary,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: frozen ? Colors.blueAccent : AppColors.borderSubtle,
                    ),
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            frozen ? 'Заморожена' : 'Заморозить',
            style: AppTextStyles.labelMedium.copyWith(
              color: frozen ? Colors.blueAccent : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text('Карта', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}

class _CvvCard extends StatelessWidget {
  const _CvvCard({required this.visible, required this.onTap});
  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              visible ? Icons.visibility_rounded : Icons.visibility_off_outlined,
              color: visible ? AppColors.accentPrimary : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                visible ? '342' : '•••',
                key: ValueKey(visible),
                style: AppTextStyles.headlineMedium.copyWith(
                  color: visible ? AppColors.accentPrimary : AppColors.textPrimary,
                  letterSpacing: 3,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text('CVV', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _LimitCard extends StatelessWidget {
  const _LimitCard({required this.limit, required this.onChanged});
  final double limit;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final limitAmount = (limit * 5000).round();
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Лимит расходов',
                style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary),
              ),
              Text(
                '\$$limitAmount',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.accentPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.accentPrimary,
              inactiveTrackColor: AppColors.bgTertiary,
              thumbColor: AppColors.accentPrimary,
              overlayColor: AppColors.accentMuted,
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(value: limit, onChanged: onChanged),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('\$0',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
                Text('\$5,000',
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Transactions ──────────────────────────────────────────────────────────────

class _TxData {
  const _TxData(this.name, this.amount, this.date, this.icon, this.isPositive);
  final String name;
  final String amount;
  final String date;
  final IconData icon;
  final bool isPositive;
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.data});
  final _TxData data;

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
            child: Icon(data.icon, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.name,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(data.date,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Text(
            data.amount,
            style: AppTextStyles.labelMedium.copyWith(
              color: data.isPositive ? AppColors.accentPrimary : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
