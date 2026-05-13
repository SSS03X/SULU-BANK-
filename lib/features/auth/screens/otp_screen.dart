import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/sulu_button.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  String _otp = '';
  int _resendSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSeconds <= 0) {
        t.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  Future<void> _resend() async {
    final auth = context.read<AuthProvider>();
    await auth.sendOtp(auth.phone);
    if (!mounted) return;
    _otpController.clear();
    setState(() => _otp = '');
    _startTimer();
  }

  Future<void> _verify() async {
    if (_otp.length != 6) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyOtp(_otp);
    if (!mounted) return;
    if (ok) {
      if (!auth.biometricsPromptShown) {
        Navigator.pushReplacementNamed(context, '/biometrics');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    }
  }

  void _onOtpChanged(String val) {
    setState(() => _otp = val);
    if (val.length == 6) _verify();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _focusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Back button
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Text(
                'Verification\ncode',
                style: AppTextStyles.displayMedium,
              ),
              const SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  style: AppTextStyles.bodyLarge,
                  children: [
                    const TextSpan(text: 'Enter the 6-digit code sent to '),
                    TextSpan(
                      text: auth.maskedPhone,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // OTP boxes + hidden input
              _OtpInput(
                otp: _otp,
                onTap: () => _focusNode.requestFocus(),
                hasError: auth.error != null,
              ),
              // Hidden text field
              SizedBox(
                width: 0,
                height: 0,
                child: TextField(
                  controller: _otpController,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: const InputDecoration.collapsed(hintText: ''),
                  onChanged: _onOtpChanged,
                ),
              ),
              if (auth.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  auth.error!,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: Colors.redAccent,
                  ),
                ),
              ],
              const SizedBox(height: 28),
              // Resend
              _ResendRow(
                seconds: _resendSeconds,
                onResend: _resendSeconds == 0 ? _resend : null,
              ),
              const Spacer(),
              SuluButton(
                label: 'Verify',
                onPressed: _otp.length == 6 && !auth.isLoading ? _verify : null,
                isLoading: auth.isLoading,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── OTP visual boxes ──────────────────────────────────────────────────────────

class _OtpInput extends StatelessWidget {
  const _OtpInput({
    required this.otp,
    required this.onTap,
    required this.hasError,
  });

  final String otp;
  final VoidCallback onTap;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          6,
          (i) => _OtpBox(
            digit: i < otp.length ? otp[i] : '',
            isActive: i == otp.length,
            hasError: hasError && otp.length == 6,
          ),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.digit,
    required this.isActive,
    required this.hasError,
  });

  final String digit;
  final bool isActive;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final filled = digit.isNotEmpty;

    Color borderColor;
    if (hasError) {
      borderColor = Colors.redAccent;
    } else if (isActive) {
      borderColor = AppColors.accentPrimary;
    } else if (filled) {
      borderColor = AppColors.accentPrimary.withValues(alpha: 0.4);
    } else {
      borderColor = AppColors.borderSubtle;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 46,
      height: 56,
      decoration: BoxDecoration(
        color: filled ? AppColors.accentMuted : AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isActive ? 1.5 : 1),
      ),
      alignment: Alignment.center,
      child: digit.isEmpty
          ? isActive
              ? Container(
                  width: 2,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.accentPrimary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
              : const SizedBox.shrink()
          : Text(
              digit,
              style: AppTextStyles.headlineLarge.copyWith(
                color: AppColors.accentPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

// ── Resend row ────────────────────────────────────────────────────────────────

class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.seconds, this.onResend});
  final int seconds;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final canResend = seconds == 0;
    return Row(
      children: [
        Text(
          "Didn't receive the code? ",
          style: AppTextStyles.bodyMedium,
        ),
        GestureDetector(
          onTap: onResend,
          child: Text(
            canResend ? 'Resend' : 'Resend in ${seconds}s',
            style: AppTextStyles.bodyMedium.copyWith(
              color: canResend
                  ? AppColors.accentPrimary
                  : AppColors.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
