import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _isTyping = false;
  bool _showActions = true;

  final _messages = <_Message>[
    _Message(
      text: 'Привет, Элхан! Я Sulu AI — ваш персональный финансовый советник.\n\nМогу проанализировать расходы, составить план накоплений и дать рекомендации по инвестициям. Чем помогу?',
      isAi: true,
      time: '09:00',
    ),
  ];

  static const _quickActions = [
    _QuickAction(
      icon: Icons.directions_car_outlined,
      label: 'Накопить на авто',
      color: Color(0xFF3D9BFF),
      response: 'Элхан, отличная цель! Проанализировав ваши доходы и расходы, я подготовил план.\n\n'
          '• Откладывайте 15 000 сом/мес (≈18% дохода) — и за 20 месяцев накопите на авто класса B.\n'
          '• Открыв накопительный вклад под 12.5% в Sulu Bank, сэкономите 2 месяца и получите +31 000 сом процентов.\n'
          '• Автоматический перевод кэшбека в копилку даст ещё +1 800 сом/мес без усилий.\n\n'
          'Итого: цель достижима за 18 месяцев при грамотной стратегии.',
    ),
    _QuickAction(
      icon: Icons.bar_chart_rounded,
      label: 'Траты за неделю',
      color: Color(0xFFD1FF00),
      response: 'Элхан, вот ваша финансовая картина за 7 дней.\n\n'
          '💸 Всего потрачено: 8 420 сом (+12% к прошлой неделе)\n\n'
          '• Рестораны — 2 850 сом (34%) · ⚠️ выше нормы на 22%\n'
          '• Продукты — 3 100 сом (37%) · ✅ в рамках бюджета\n'
          '• Транспорт — 1 200 сом (14%) · ✅ оптимально\n'
          '• Развлечения — 1 270 сом (15%) · обычный уровень\n\n'
          'Совет: замените 3 ресторана на готовку дома — сэкономите 900–1 200 сом в неделю.',
    ),
    _QuickAction(
      icon: Icons.security_rounded,
      label: 'Безопасность',
      color: Color(0xFF4CAF50),
      response: 'Элхан, ваш аккаунт защищён на высшем уровне — рейтинг 94 / 100.\n\n'
          '🔐 Активно:\n'
          '• Passkeys (FIDO2) — максимальная защита\n'
          '• Биометрия (Face ID / Touch ID) — включена\n'
          '• Двухфакторная аутентификация — активна\n\n'
          'Последний вход: iPhone 15 Pro Max, Алматы — всё в норме. Незнакомых устройств нет.\n\n'
          'Рекомендация: включите уведомления от 1 000 сом — это поднимет рейтинг до 98/100.',
    ),
    _QuickAction(
      icon: Icons.currency_bitcoin_rounded,
      label: 'Крипто-прогноз',
      color: Color(0xFFFFAA00),
      response: 'Элхан, текущая картина крипторынка.\n\n'
          '📈 За последние 24 часа:\n'
          '• Bitcoin +2.4% → 65 200 \$\n'
          '• Ethereum +1.8% → 3 120 \$\n'
          '• BNB +0.9% → 412 \$\n\n'
          'Мой алгоритм оценивает вероятность продолжения роста BTC в 68% на 72 часа — технический паттерн «Bullish Continuation».\n\n'
          'Важно: не вкладывайте более 5–10% портфеля. Оптимальный вход при коррекции к 62 000\$, стоп-лосс на 59 500\$.',
    ),
    _QuickAction(
      icon: Icons.credit_card_outlined,
      label: 'Лимиты карты',
      color: Color(0xFF7C3AED),
      response: 'Элхан, вот текущие лимиты карты *3749.\n\n'
          '💳 Актуальные лимиты:\n'
          '• Переводы — 50 000 сом/день\n'
          '• Безналичная оплата — 200 000 сом/день\n'
          '• Снятие наличных — 30 000 сом/день\n\n'
          'После KYC-верификации все лимиты вырастут в 10 раз автоматически.\n\n'
          'Лайфхак: временное повышение лимита на 24 часа доступно прямо в приложении — без звонков, за 30 секунд.',
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _sendQuickAction(_QuickAction action) {
    if (_isTyping) return;
    setState(() {
      _showActions = false;
      _messages.add(_Message(text: action.label, isAi: false, time: _timeNow()));
      _isTyping = true;
    });
    _scrollToBottom();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(_Message(text: action.response, isAi: true, time: _timeNow()));
      });
      _scrollToBottom();
    });
  }

  void _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _isTyping) return;
    _ctrl.clear();
    setState(() {
      _showActions = false;
      _messages.add(_Message(text: text, isAi: false, time: _timeNow()));
      _isTyping = true;
    });
    _scrollToBottom();
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() {
      _isTyping = false;
      _messages.add(_Message(
        text: 'Элхан, я проанализировал ваш запрос. Судя по вашей финансовой истории, рекомендую сфокусироваться на оптимизации расходов в категории «Рестораны» — потенциальная экономия до 2 000 сом/месяц. Используйте функцию бюджетов в разделе «Аналитика» для контроля трат.',
        isAi: true,
        time: _timeNow(),
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _timeNow() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _AiChatHeader(onBack: () => Navigator.pop(context)),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (_, i) {
                  if (_isTyping && i == _messages.length) return const _TypingBubble();
                  return _ChatBubble(message: _messages[i]);
                },
              ),
            ),
            if (_showActions) ...[
              const SizedBox(height: 4),
              _QuickActionsGrid(actions: _quickActions, onTap: _sendQuickAction),
              const SizedBox(height: 8),
            ] else ...[
              _PromptChips(actions: _quickActions, onTap: _sendQuickAction),
              const SizedBox(height: 6),
            ],
            _ChatInput(controller: _ctrl, onSend: _send),
          ],
        ),
      ),
    );
  }
}

// ── Models ─────────────────────────────────────────────────────────────────────

class _Message {
  const _Message({required this.text, required this.isAi, required this.time});
  final String text;
  final bool isAi;
  final String time;
}

class _QuickAction {
  const _QuickAction({required this.icon, required this.label, required this.color, required this.response});
  final IconData icon;
  final String label;
  final Color color;
  final String response;
}

// ── Header ─────────────────────────────────────────────────────────────────────

class _AiChatHeader extends StatelessWidget {
  const _AiChatHeader({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.bgPrimary.withValues(alpha: 0.8),
            border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Text('Назад', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accentMuted,
                  border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.5), width: 1.5),
                  boxShadow: [
                    BoxShadow(color: AppColors.accentPrimary.withValues(alpha: 0.2), blurRadius: 12),
                  ],
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accentPrimary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sulu AI',
                      style: AppTextStyles.headlineSmall.copyWith(fontSize: 15),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF4CAF50),
                            boxShadow: [BoxShadow(color: const Color(0xFF4CAF50).withValues(alpha: 0.6), blurRadius: 4)],
                          ),
                        ),
                        Text(
                          'Онлайн · Финансовый советник',
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Chat bubble ────────────────────────────────────────────────────────────────

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});
  final _Message message;

  @override
  Widget build(BuildContext context) {
    final isAi = message.isAi;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: isAi ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isAi) ...[
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentMuted,
                border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.4)),
                boxShadow: [BoxShadow(color: AppColors.accentPrimary.withValues(alpha: 0.15), blurRadius: 8)],
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accentPrimary, size: 15),
            ),
          ],
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(isAi ? 4 : 18),
                bottomRight: Radius.circular(isAi ? 18 : 4),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: isAi ? 12 : 0, sigmaY: isAi ? 12 : 0),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: BoxDecoration(
                    color: isAi
                        ? Colors.white.withValues(alpha: 0.05)
                        : AppColors.accentPrimary.withValues(alpha: 0.15),
                    border: Border.all(
                      color: isAi
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.accentPrimary.withValues(alpha: 0.35),
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isAi ? 4 : 18),
                      bottomRight: Radius.circular(isAi ? 18 : 4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.text,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isAi ? AppColors.textPrimary : AppColors.accentPrimary,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        message.time,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isAi ? AppColors.textTertiary : AppColors.accentPrimary.withValues(alpha: 0.5),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Typing indicator ───────────────────────────────────────────────────────────

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentMuted,
              border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.4)),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: AppColors.accentPrimary, size: 15),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) => AnimatedBuilder(
                animation: _ctrl,
                builder: (_, child) {
                  final wave = ((_ctrl.value * 3 - i) % 3) / 3;
                  final bounce = wave < 0.5 ? wave * 2 : (1 - wave) * 2;
                  return Container(
                    width: 7,
                    height: 7,
                    margin: EdgeInsets.only(right: i < 2 ? 5 : 0, bottom: bounce * 6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accentPrimary.withValues(alpha: 0.5 + bounce * 0.5),
                    ),
                  );
                },
              )),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Quick actions grid (shown on first load) ───────────────────────────────────

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.actions, required this.onTap});
  final List<_QuickAction> actions;
  final ValueChanged<_QuickAction> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Быстрые вопросы',
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.5,
            ),
            itemBuilder: (_, i) => _QuickActionCard(action: actions[i], onTap: () => onTap(actions[i])),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatefulWidget {
  const _QuickActionCard({required this.action, required this.onTap});
  final _QuickAction action;
  final VoidCallback onTap;

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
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
        duration: const Duration(milliseconds: 100),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: widget.action.color.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: widget.action.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.action.icon, color: widget.action.color, size: 15),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.action.label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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

// ── Compact prompt chips (after first send) ────────────────────────────────────

class _PromptChips extends StatelessWidget {
  const _PromptChips({required this.actions, required this.onTap});
  final List<_QuickAction> actions;
  final ValueChanged<_QuickAction> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, i) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => onTap(actions[i]),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: actions[i].color.withValues(alpha: 0.25)),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(actions[i].icon, color: actions[i].color, size: 13),
                const SizedBox(width: 5),
                Text(
                  actions[i].label,
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Input bar ──────────────────────────────────────────────────────────────────

class _ChatInput extends StatelessWidget {
  const _ChatInput({required this.controller, required this.onSend});
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Задайте финансовый вопрос...',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onSend,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.accentPrimary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.accentPrimary.withValues(alpha: 0.35), blurRadius: 10),
                      ],
                    ),
                    child: const Icon(Icons.arrow_upward_rounded, color: AppColors.bgPrimary, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
