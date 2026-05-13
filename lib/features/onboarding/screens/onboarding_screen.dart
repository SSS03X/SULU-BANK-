import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sulu_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _OnboardingSlide(
      badge: 'ACCOUNTS',
      title: 'Banking built\nfor the bold',
      subtitle:
          'Smart money management designed around your lifestyle, not the other way around.',
      icon: Icons.credit_card_rounded,
      accent: Color(0xFFD1FF00),
    ),
    _OnboardingSlide(
      badge: 'TRANSFERS',
      title: 'Send money\nin seconds',
      subtitle:
          'Instant transfers to anyone, anywhere. Zero hidden fees, zero waiting around.',
      icon: Icons.bolt_rounded,
      accent: Color(0xFFD1FF00),
    ),
    _OnboardingSlide(
      badge: 'SECURITY',
      title: 'Protected at\nevery step',
      subtitle:
          'Biometric login, bank-grade encryption, and real-time fraud alerts keep you safe.',
      icon: Icons.fingerprint_rounded,
      accent: Color(0xFFD1FF00),
    ),
  ];

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _getStarted();
    }
  }

  void _getStarted() async {
    await context.read<AuthProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/phone');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Slide area
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (ctx, i) => _OnboardingPage(slide: _slides[i]),
              ),
            ),
            // Bottom controls
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  _DotsIndicator(
                    count: _slides.length,
                    current: _currentPage,
                  ),
                  const SizedBox(height: 28),
                  SuluButton(
                    label: _currentPage < _slides.length - 1
                        ? 'Continue'
                        : 'Get Started',
                    onPressed: _next,
                    width: double.infinity,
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

// ── Slide page ────────────────────────────────────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.slide});
  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Illustration
          Expanded(
            flex: 5,
            child: Center(child: _Illustration(slide: slide)),
          ),
          // Text content
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Badge(label: slide.badge),
                const SizedBox(height: 16),
                Text(slide.title, style: AppTextStyles.displayMedium),
                const SizedBox(height: 12),
                Text(slide.subtitle, style: AppTextStyles.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Illustration ──────────────────────────────────────────────────────────────

class _Illustration extends StatelessWidget {
  const _Illustration({required this.slide});
  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.accentPrimary.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
        ),
        // Middle ring
        Container(
          width: 170,
          height: 170,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.accentMuted,
            border: Border.all(
              color: AppColors.accentPrimary.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
        ),
        // Icon circle
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.accentPrimary,
            boxShadow: [
              BoxShadow(
                color: AppColors.accentPrimary.withValues(alpha: 0.35),
                blurRadius: 40,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Icon(
            slide.icon,
            size: 52,
            color: AppColors.bgPrimary,
          ),
        ),
        // Decorative dots
        Positioned(
          top: 30,
          right: 55,
          child: _Dot(size: 8, opacity: 0.5),
        ),
        Positioned(
          bottom: 42,
          left: 48,
          child: _Dot(size: 6, opacity: 0.35),
        ),
        Positioned(
          top: 60,
          left: 38,
          child: _Dot(size: 5, opacity: 0.25),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.accentPrimary.withValues(alpha: opacity),
      ),
    );
  }
}

// ── Badge chip ────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  const _Badge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accentMuted,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: AppColors.accentPrimary.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.accentPrimary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ── Dots indicator ────────────────────────────────────────────────────────────

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active
                ? AppColors.accentPrimary
                : AppColors.borderSubtle,
            borderRadius: BorderRadius.circular(100),
          ),
        );
      }),
    );
  }
}

// ── Data class ────────────────────────────────────────────────────────────────

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String badge;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
}
