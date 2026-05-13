import 'dart:math' show pi, sin;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> with TickerProviderStateMixin {
  int _step = 0;
  int? _transferType; // 0=Внутри Sulu, 1=Другой банк, 2=По номеру
  int? _selectedContact;
  String _amount = '';
  late AnimationController _successCtrl;

  static const _contacts = [
    _Contact('Aibek M.', 'AM', Color(0xFF3D9BFF)),
    _Contact('Zalina K.', 'ZK', Color(0xFF7C3AED)),
    _Contact('Nursultan T.', 'NT', Color(0xFF00D4AA)),
    _Contact('Aigul B.', 'AB', Color(0xFFFFAA00)),
    _Contact('Marat S.', 'MS', Color(0xFFFF3D3D)),
    _Contact('Dinara E.', 'DE', Color(0xFFD1FF00)),
  ];

  @override
  void initState() {
    super.initState();
    _successCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    super.dispose();
  }

  void _onNumpad(String key) {
    setState(() {
      if (key == '<') {
        if (_amount.isNotEmpty) _amount = _amount.substring(0, _amount.length - 1);
      } else if (key == '.' && _amount.contains('.')) {
        return;
      } else if (_amount.isEmpty && key == '.') {
        _amount = '0.';
      } else if (_amount.split('.').first.length >= 6 && !_amount.contains('.')) {
        return;
      } else if (_amount.contains('.') && _amount.split('.')[1].length >= 2) {
        return;
      } else {
        _amount += key;
      }
    });
  }

  void _addQuickAmount(double add) {
    final current = double.tryParse(_amount) ?? 0;
    setState(() => _amount = (current + add).toStringAsFixed(0));
  }

  void _nextStep() {
    if (_step == 0 && _transferType == null) return;
    if (_step == 1 && _selectedContact == null) return;
    if (_step == 2) {
      if (_amount.isEmpty || (double.tryParse(_amount) ?? 0) <= 0) return;
      _showPasskeySheet();
      return;
    }
    setState(() => _step++);
  }

  void _showPasskeySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PasskeySheet(
        contact: _contacts[_selectedContact!],
        amount: _amount,
        onConfirm: () {
          Navigator.pop(context);
          setState(() => _step = 3);
          _successCtrl.forward();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOut),
              ),
              child: child,
            ),
          ),
          child: switch (_step) {
            0 => _TypeStep(
                key: const ValueKey(0),
                selected: _transferType,
                onSelect: (i) => setState(() => _transferType = i),
                onNext: _nextStep,
                onBack: () => Navigator.pop(context),
              ),
            1 => _RecipientStep(
                key: const ValueKey(1),
                contacts: _contacts,
                selected: _selectedContact,
                onSelect: (i) => setState(() => _selectedContact = i),
                onNext: _nextStep,
                onBack: () => setState(() => _step--),
              ),
            2 => _AmountStep(
                key: const ValueKey(2),
                contact: _contacts[_selectedContact!],
                amount: _amount,
                onNumpad: _onNumpad,
                onQuick: _addQuickAmount,
                onNext: _nextStep,
                onBack: () => setState(() => _step--),
              ),
            _ => _SuccessStep(
                key: const ValueKey(3),
                contact: _contacts[_selectedContact!],
                amount: _amount,
                controller: _successCtrl,
                onDone: () => Navigator.popUntil(context, ModalRoute.withName('/home')),
              ),
          },
        ),
      ),
    );
  }
}

// ── Models ─────────────────────────────────────────────────────────────────────

class _Contact {
  const _Contact(this.name, this.initials, this.color);
  final String name;
  final String initials;
  final Color color;
}

// ── Step 0: Transfer type ──────────────────────────────────────────────────────

class _TypeStep extends StatelessWidget {
  const _TypeStep({super.key, required this.selected, required this.onSelect, required this.onNext, required this.onBack});
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;
  final VoidCallback onBack;

  static const _types = [
    (Icons.bolt_rounded, 'Внутри Sulu', 'Мгновенно · Без комиссии', Color(0xFFD1FF00)),
    (Icons.account_balance_outlined, 'На другой банк', 'До 1 рабочего дня', Color(0xFF3D9BFF)),
    (Icons.phone_outlined, 'По номеру телефона', 'Любой банк КР', Color(0xFF7C3AED)),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(title: 'Перевод', onBack: onBack),
          const SizedBox(height: 8),
          _StepIndicator(current: 0, total: 3),
          const SizedBox(height: 28),
          Text('Тип перевода', style: AppTextStyles.displayMedium),
          const SizedBox(height: 6),
          Text('Выберите, куда отправить', style: AppTextStyles.bodyMedium),
          const SizedBox(height: 28),
          for (int i = 0; i < _types.length; i++) ...[
            _TypeTile(
              icon: _types[i].$1,
              title: _types[i].$2,
              subtitle: _types[i].$3,
              color: _types[i].$4,
              selected: selected == i,
              onTap: () => onSelect(i),
            ),
            if (i < _types.length - 1) const SizedBox(height: 12),
          ],
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: _PrimaryButton(label: 'Продолжить', enabled: selected != null, onTap: onNext),
          ),
        ],
      ),
    );
  }
}

class _TypeTile extends StatefulWidget {
  const _TypeTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.selected, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TypeTile> createState() => _TypeTileState();
}

class _TypeTileState extends State<_TypeTile> {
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.selected ? widget.color.withValues(alpha: 0.08) : AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.selected ? widget.color.withValues(alpha: 0.6) : AppColors.borderSubtle,
              width: widget.selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, color: widget.color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.subtitle,
                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.selected ? widget.color : Colors.transparent,
                  border: Border.all(
                    color: widget.selected ? widget.color : AppColors.borderSubtle,
                    width: 2,
                  ),
                ),
                child: widget.selected
                    ? const Icon(Icons.check_rounded, color: Colors.black, size: 13)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 1: Recipient ──────────────────────────────────────────────────────────

class _RecipientStep extends StatelessWidget {
  const _RecipientStep({super.key, required this.contacts, required this.selected, required this.onSelect, required this.onNext, required this.onBack});
  final List<_Contact> contacts;
  final int? selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepHeader(title: 'Получатель', onBack: onBack),
          const SizedBox(height: 8),
          _StepIndicator(current: 1, total: 3),
          const SizedBox(height: 24),
          Text('Кому отправить?', style: AppTextStyles.displayMedium),
          const SizedBox(height: 6),
          Text('Выберите из последних контактов', style: AppTextStyles.bodyMedium),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: contacts.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected == i ? contacts[i].color.withValues(alpha: 0.08) : AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected == i ? contacts[i].color.withValues(alpha: 0.6) : AppColors.borderSubtle,
                      width: selected == i ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: contacts[i].color.withValues(alpha: 0.15),
                          border: selected == i ? Border.all(color: contacts[i].color, width: 2) : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          contacts[i].initials,
                          style: AppTextStyles.labelMedium.copyWith(color: contacts[i].color, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        contacts[i].name,
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textPrimary),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: _PrimaryButton(label: 'Продолжить', enabled: selected != null, onTap: onNext),
          ),
        ],
      ),
    );
  }
}

// ── Step 2: Amount ─────────────────────────────────────────────────────────────

class _AmountStep extends StatelessWidget {
  const _AmountStep({super.key, required this.contact, required this.amount, required this.onNumpad, required this.onQuick, required this.onNext, required this.onBack});
  final _Contact contact;
  final String amount;
  final ValueChanged<String> onNumpad;
  final ValueChanged<double> onQuick;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final value = double.tryParse(amount) ?? 0;
    final displayAmount = amount.isEmpty ? '0' : amount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        children: [
          _StepHeader(title: 'Сумма', onBack: onBack),
          const SizedBox(height: 8),
          _StepIndicator(current: 2, total: 3),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: contact.color.withValues(alpha: 0.15),
                ),
                alignment: Alignment.center,
                child: Text(
                  contact.initials,
                  style: AppTextStyles.labelSmall.copyWith(color: contact.color, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
              Text(contact.name, style: AppTextStyles.headlineSmall),
            ],
          ),
          const SizedBox(height: 24),
          // Big amount display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('сом', style: AppTextStyles.headlineSmall.copyWith(color: AppColors.textTertiary)),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    displayAmount,
                    style: AppTextStyles.displayLarge.copyWith(
                      color: amount.isEmpty ? AppColors.textTertiary : AppColors.textPrimary,
                      fontSize: 64,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '≈ \$${(value / 89).toStringAsFixed(2)}',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          // Quick amount chips
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _QuickChip(label: '+500', onTap: () => onQuick(500)),
              const SizedBox(width: 8),
              _QuickChip(label: '+1 000', onTap: () => onQuick(1000)),
              const SizedBox(width: 8),
              _QuickChip(label: '+5 000', onTap: () => onQuick(5000)),
              const SizedBox(width: 8),
              _QuickChip(label: 'Всё', onTap: () => onQuick(12480)),
            ],
          ),
          const Spacer(),
          _Numpad(onKey: onNumpad),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: _PrimaryButton(
              label: 'Подтвердить',
              enabled: value > 0,
              onTap: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatefulWidget {
  const _QuickChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_QuickChip> createState() => _QuickChipState();
}

class _QuickChipState extends State<_QuickChip> {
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _pressed ? AppColors.accentMuted : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: _pressed ? AppColors.accentPrimary.withValues(alpha: 0.5) : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          widget.label,
          style: AppTextStyles.labelSmall.copyWith(
            color: _pressed ? AppColors.accentPrimary : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ── Passkey bottom sheet ───────────────────────────────────────────────────────

class _PasskeySheet extends StatefulWidget {
  const _PasskeySheet({required this.contact, required this.amount, required this.onConfirm});
  final _Contact contact;
  final String amount;
  final VoidCallback onConfirm;

  @override
  State<_PasskeySheet> createState() => _PasskeySheetState();
}

class _PasskeySheetState extends State<_PasskeySheet> with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _scanCtrl;
  bool _scanning = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
    _scanCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _scanCtrl.dispose();
    super.dispose();
  }

  void _confirm() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    _scanCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() => _done = true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) widget.onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF141414),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 44),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 28),
              // Face ID illustration
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Animated scan ring
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, child) => Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: (_done
                                ? const Color(0xFF4CAF50)
                                : AppColors.accentPrimary)
                                .withValues(alpha: _done ? 0.8 : 0.3 + _pulseCtrl.value * 0.5),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_done ? const Color(0xFF4CAF50) : AppColors.accentPrimary)
                                  .withValues(alpha: _done ? 0.3 : 0.05 + _pulseCtrl.value * 0.18),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Face outline
                    GestureDetector(
                      onTap: _confirm,
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _done
                              ? const Color(0xFF4CAF50).withValues(alpha: 0.12)
                              : AppColors.bgTertiary,
                          border: Border.all(
                            color: _done ? const Color(0xFF4CAF50) : AppColors.borderSubtle,
                          ),
                        ),
                        child: Icon(
                          _done
                              ? Icons.check_rounded
                              : (_scanning ? Icons.face_retouching_natural_outlined : Icons.face_outlined),
                          color: _done ? const Color(0xFF4CAF50) : AppColors.textSecondary,
                          size: 40,
                        ),
                      ),
                    ),
                    // Scan line
                    if (_scanning && !_done)
                      AnimatedBuilder(
                        animation: _scanCtrl,
                        builder: (_, child) => Positioned(
                          top: 12 + _scanCtrl.value * 96,
                          child: Container(
                            width: 88,
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.accentPrimary.withValues(alpha: 0),
                                  AppColors.accentPrimary.withValues(alpha: 0.8),
                                  AppColors.accentPrimary.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _done ? 'Подтверждено!' : 'Подтвердите через Face ID',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: _done ? const Color(0xFF4CAF50) : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _done
                    ? 'Перевод выполняется...'
                    : 'Перевод ${widget.amount} сом · ${widget.contact.name}',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                _scanning ? '' : 'Нажмите на иконку для подтверждения',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: 28),
              if (!_scanning)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Отмена',
                    style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 3: Success + receipt ──────────────────────────────────────────────────

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({super.key, required this.contact, required this.amount, required this.controller, required this.onDone});
  final _Contact contact;
  final String amount;
  final AnimationController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final checkAnim = CurvedAnimation(parent: controller, curve: const Interval(0, 0.55, curve: Curves.elasticOut));
    final contentAnim = CurvedAnimation(parent: controller, curve: const Interval(0.45, 1.0, curve: Curves.easeOut));
    final now = DateTime.now();
    final dateStr = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final txnId = '#${now.millisecondsSinceEpoch.toString().substring(7)}';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
      child: Column(
        children: [
          ScaleTransition(
            scale: Tween(begin: 0.0, end: 1.0).animate(checkAnim),
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMuted,
                border: Border.all(color: AppColors.accentPrimary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.35),
                    blurRadius: 36,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.accentPrimary, size: 46),
            ),
          ),
          const SizedBox(height: 20),
          FadeTransition(
            opacity: contentAnim,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(contentAnim),
              child: Column(
                children: [
                  Text('Перевод выполнен!', style: AppTextStyles.headlineLarge),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: '$amount сом',
                          style: TextStyle(color: AppColors.accentPrimary, fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: ' отправлено\nдля ${contact.name}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Receipt with torn edges
                  _Receipt(
                    contact: contact,
                    amount: amount,
                    dateStr: dateStr,
                    timeStr: timeStr,
                    txnId: txnId,
                  ),
                  const SizedBox(height: 28),
                  _PrimaryButton(label: 'На главную', enabled: true, onTap: onDone),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Поделиться чеком',
                      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
                    ),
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

// ── Digital receipt ────────────────────────────────────────────────────────────

class _Receipt extends StatelessWidget {
  const _Receipt({required this.contact, required this.amount, required this.dateStr, required this.timeStr, required this.txnId});
  final _Contact contact;
  final String amount;
  final String dateStr;
  final String timeStr;
  final String txnId;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TornEdgePainter(),
      child: Container(
        width: double.infinity,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: contact.color.withValues(alpha: 0.12),
                  border: Border.all(color: contact.color.withValues(alpha: 0.3)),
                ),
                alignment: Alignment.center,
                child: Text(
                  contact.initials,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: contact.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$amount сом',
                style: AppTextStyles.headlineLarge.copyWith(color: Colors.black, fontSize: 28),
              ),
              const SizedBox(height: 2),
              Text(
                contact.name,
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Container(height: 1, color: Colors.grey.withValues(alpha: 0.15)),
              const SizedBox(height: 16),
              _ReceiptRow('Дата', '$dateStr · $timeStr', dark: true),
              const SizedBox(height: 10),
              _ReceiptRow('Номер операции', txnId, dark: true),
              const SizedBox(height: 10),
              _ReceiptRow('Комиссия', '0.00 сом', dark: true),
              const SizedBox(height: 10),
              _ReceiptRow('Статус', 'Выполнен', isStatus: true),
              const SizedBox(height: 20),
              Container(height: 1, color: Colors.grey.withValues(alpha: 0.15)),
              const SizedBox(height: 20),
              // Fake QR code
              CustomPaint(
                size: const Size(100, 100),
                painter: _FakeQrPainter(),
              ),
              const SizedBox(height: 8),
              Text(
                'SULU BANK · ${contact.name.toUpperCase()}',
                style: AppTextStyles.labelSmall.copyWith(color: Colors.black38, letterSpacing: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.label, this.value, {this.dark = false, this.isStatus = false});
  final String label;
  final String value;
  final bool dark;
  final bool isStatus;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(color: Colors.black45, fontSize: 13),
        ),
        if (isStatus)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              value,
              style: AppTextStyles.labelSmall.copyWith(
                color: const Color(0xFF4CAF50),
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          Text(
            value,
            style: AppTextStyles.labelMedium.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
      ],
    );
  }
}

// ── Torn edge painter ──────────────────────────────────────────────────────────

class _TornEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final path = Path();

    // Top torn edge
    path.moveTo(0, 12);
    final topPoints = 18;
    for (int i = 0; i <= topPoints; i++) {
      final x = size.width * i / topPoints;
      final y = 12 + sin(i * pi * 1.3) * 6;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height - 12);

    // Bottom torn edge
    final botPoints = 18;
    for (int i = botPoints; i >= 0; i--) {
      final x = size.width * i / botPoints;
      final y = size.height - 12 + sin(i * pi * 1.3) * 5;
      path.lineTo(x, y);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Fake QR painter ────────────────────────────────────────────────────────────

class _FakeQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final cell = size.width / 10;

    void drawCell(int col, int row) {
      canvas.drawRect(Rect.fromLTWH(col * cell, row * cell, cell - 0.5, cell - 0.5), paint);
    }

    // Corner finders (top-left)
    for (int r = 0; r < 7; r++) {
      for (int c = 0; c < 7; c++) {
        final edge = r == 0 || r == 6 || c == 0 || c == 6 || (r >= 2 && r <= 4 && c >= 2 && c <= 4);
        if (edge) drawCell(c, r);
      }
    }
    // Corner finder (top-right)
    for (int r = 0; r < 7; r++) {
      for (int c = 0; c < 7; c++) {
        final edge = r == 0 || r == 6 || c == 0 || c == 6 || (r >= 2 && r <= 4 && c >= 2 && c <= 4);
        if (edge) drawCell(c + 3, r);
      }
    }
    // Corner finder (bottom-left)
    for (int r = 0; r < 7; r++) {
      for (int c = 0; c < 7; c++) {
        final edge = r == 0 || r == 6 || c == 0 || c == 6 || (r >= 2 && r <= 4 && c >= 2 && c <= 4);
        if (edge) drawCell(c, r + 3);
      }
    }
    // Data cells pattern
    final rng = [1, 3, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0, 1];
    int idx = 0;
    for (int r = 0; r < 10; r++) {
      for (int c = 0; c < 10; c++) {
        if (c < 7 && r < 7) continue;
        if (rng[idx % rng.length] == 1) drawCell(c, r);
        idx++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Shared widgets ─────────────────────────────────────────────────────────────

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;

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
            child: Text('Назад', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
          ),
        ),
        const SizedBox(width: 16),
        Text(title, style: AppTextStyles.headlineSmall),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current, required this.total});
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: List.generate(total, (i) {
          final active = i <= current;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < total - 1 ? 6 : 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 3,
                decoration: BoxDecoration(
                  color: active ? AppColors.accentPrimary : AppColors.bgTertiary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _Numpad extends StatelessWidget {
  const _Numpad({required this.onKey});
  final ValueChanged<String> onKey;

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '<'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _keys.map((row) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((key) => _NumKey(label: key, onTap: () => onKey(key))).toList(),
        ),
      )).toList(),
    );
  }
}

class _NumKey extends StatefulWidget {
  const _NumKey({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_NumKey> createState() => _NumKeyState();
}

class _NumKeyState extends State<_NumKey> {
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: 90,
        height: 54,
        decoration: BoxDecoration(
          color: _pressed ? AppColors.bgTertiary : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: widget.label == '<'
            ? const Icon(Icons.backspace_outlined, color: AppColors.textPrimary, size: 20)
            : Text(widget.label, style: AppTextStyles.headlineSmall),
      ),
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  const _PrimaryButton({required this.label, required this.enabled, required this.onTap});
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap();
            }
          : null,
      onTapCancel: widget.enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: widget.enabled ? AppColors.accentPrimary : AppColors.bgTertiary,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: AppTextStyles.labelMedium.copyWith(
              color: widget.enabled ? AppColors.bgPrimary : AppColors.textTertiary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
