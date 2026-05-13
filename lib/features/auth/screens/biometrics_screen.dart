import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sulu_button.dart';

class BiometricsScreen extends StatefulWidget {
  const BiometricsScreen({super.key});

  @override
  State<BiometricsScreen> createState() => _BiometricsScreenState();
}

class _BiometricsScreenState extends State<BiometricsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _enable() async {
    await context.read<AuthProvider>().setBiometrics(enabled: true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }

  Future<void> _skip() async {
    await context.read<AuthProvider>().setBiometrics(enabled: false);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            children: [
              // Top spacer
              const Spacer(),
              // Illustration
              _BiometricIllustration(pulse: _pulse),
              const SizedBox(height: 48),
              // Text
              Text(
                'Secure your\naccount',
                style: AppTextStyles.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Enable biometrics for quick, secure access every time you open Sulu Bank.',
                style: AppTextStyles.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Feature chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: const [
                  _FeatureChip(label: 'Face ID'),
                  _FeatureChip(label: 'Touch ID'),
                  _FeatureChip(label: 'Instant access'),
                ],
              ),
              const Spacer(),
              // Actions
              SuluButton(
                label: 'Enable Biometrics',
                icon: Icons.fingerprint_rounded,
                onPressed: auth.isLoading ? null : _enable,
                isLoading: auth.isLoading,
                width: double.infinity,
              ),
              const SizedBox(height: 12),
              SuluButton(
                label: 'Skip for now',
                variant: SuluButtonVariant.ghost,
                onPressed: auth.isLoading ? null : _skip,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Biometric illustration ────────────────────────────────────────────────────

class _BiometricIllustration extends StatelessWidget {
  const _BiometricIllustration({required this.pulse});
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing outer ring
          AnimatedBuilder(
            animation: pulse,
            builder: (_, child) => Transform.scale(
              scale: pulse.value,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accentPrimary.withValues(alpha: 0.12),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
          // Inner glow ring
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentMuted,
              border: Border.all(
                color: AppColors.accentPrimary.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          // Icon circle
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentPrimary,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentPrimary.withValues(alpha: 0.4),
                  blurRadius: 36,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: const Icon(
              Icons.fingerprint_rounded,
              size: 52,
              color: AppColors.bgPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Feature chip ──────────────────────────────────────────────────────────────

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentPrimary,
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}
