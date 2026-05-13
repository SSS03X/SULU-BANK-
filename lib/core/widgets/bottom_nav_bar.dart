
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(icon: Icons.home_rounded),
    _NavItem(icon: Icons.trending_up_rounded),
    _NavItem(icon: Icons.credit_card_rounded),
    _NavItem(icon: Icons.auto_awesome_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(24, 12, 24, bottomPad + 12),
          decoration: const BoxDecoration(
            color: Color(0x0AFFFFFF), // ~4% white
            border: Border(top: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              _items.length,
              (i) => _NavTile(
                icon: _items[i].icon,
                active: i == currentIndex,
                onTap: () => onTap(i),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: active ? 24 : 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.accentPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Icon(
          icon,
          size: 22,
          color: active ? AppColors.bgPrimary : AppColors.textTertiary,
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon});
  final IconData icon;
}
