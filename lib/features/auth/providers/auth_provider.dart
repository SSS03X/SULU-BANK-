import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus { onboarding, unauthenticated, verifying, authenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.onboarding;
  String _phone = '';
  bool _biometricsEnabled = false;
  bool _biometricsPromptShown = false;
  bool _isLoading = false;
  String? _error;
  bool _kycCompleted = false;

  AuthStatus get status => _status;
  String get phone => _phone;
  bool get biometricsEnabled => _biometricsEnabled;
  bool get biometricsPromptShown => _biometricsPromptShown;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get kycCompleted => _kycCompleted;

  String get maskedPhone {
    if (_phone.length < 4) return _phone;
    return '•••• ${_phone.substring(_phone.length - 4)}';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool('onboarding_complete') ?? false;
    _biometricsEnabled = prefs.getBool('biometrics_enabled') ?? false;
    _biometricsPromptShown = prefs.getBool('biometrics_prompt_shown') ?? false;
    _kycCompleted = prefs.getBool('kyc_completed') ?? false;
    _status = onboardingDone ? AuthStatus.unauthenticated : AuthStatus.onboarding;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> sendOtp(String phone) async {
    _phone = phone;
    _isLoading = true;
    _error = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 1200));
    _isLoading = false;
    _status = AuthStatus.verifying;
    notifyListeners();
  }

  Future<bool> verifyOtp(String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 900));
    _isLoading = false;
    // Mock: any 6-digit code succeeds
    if (otp.length == 6) {
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }
    _error = 'Incorrect code. Please try again.';
    notifyListeners();
    return false;
  }

  Future<void> setBiometrics({required bool enabled}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometrics_enabled', enabled);
    await prefs.setBool('biometrics_prompt_shown', true);
    _biometricsEnabled = enabled;
    _biometricsPromptShown = true;
    notifyListeners();
  }

  Future<bool> authenticateWithBiometrics() async {
    _isLoading = true;
    notifyListeners();
    // Mock biometric authentication delay
    await Future.delayed(const Duration(milliseconds: 1000));
    _isLoading = false;
    _status = AuthStatus.authenticated;
    notifyListeners();
    return true;
  }

  Future<void> completeKyc() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kyc_completed', true);
    _kycCompleted = true;
    notifyListeners();
  }

  void signOut() {
    _status = AuthStatus.unauthenticated;
    _phone = '';
    notifyListeners();
  }
}
