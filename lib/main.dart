import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/auth/screens/phone_entry_screen.dart';
import 'features/auth/screens/otp_screen.dart';
import 'features/auth/screens/biometrics_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/payments/screens/payments_screen.dart';
import 'features/cashback/screens/cashback_screen.dart';
import 'features/kyc/screens/kyc_screen.dart';
import 'features/qr/screens/qr_screen.dart';
import 'features/services/screens/services_screen.dart';
import 'features/security/screens/security_screen.dart';
import 'features/notifications/screens/notifications_screen.dart';
import 'features/support/screens/support_screen.dart';
import 'features/kyc/screens/kyc_welcome_screen.dart';
import 'features/kyc/screens/kyc_loading_screen.dart';
import 'features/kyc/screens/kyc_success_screen.dart';
import 'features/transfer/screens/transfer_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/ai/screens/ai_chat_screen.dart';
import 'features/goals/screens/goals_screen.dart';
import 'features/wrapped/screens/wrapped_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  final auth = AuthProvider();
  await auth.init();

  runApp(
    ChangeNotifierProvider.value(
      value: auth,
      child: const SuluBankApp(),
    ),
  );
}

class SuluBankApp extends StatelessWidget {
  const SuluBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sulu Bank',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/phone': (_) => const PhoneEntryScreen(),
        '/otp': (_) => const OtpScreen(),
        '/biometrics': (_) => const BiometricsScreen(),
        '/home': (_) => const HomeScreen(),
        '/payments': (_) => const PaymentsScreen(),
        '/cashback': (_) => const CashbackScreen(),
        '/kyc': (_) => const KycScreen(),
        '/qr': (_) => const QrScreen(),
        '/services': (_) => const ServicesScreen(),
        '/security': (_) => const SecurityScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/support': (_) => const SupportScreen(),
        '/kyc_welcome': (_) => const KycWelcomeScreen(),
        '/kyc_loading': (_) => const KycLoadingScreen(),
        '/kyc_success': (_) => const KycSuccessScreen(),
        '/transfer': (_) => const TransferScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/ai_chat': (_) => const AiChatScreen(),
        '/goals': (_) => const GoalsScreen(),
        '/wrapped': (_) => const WrappedScreen(),
      },
    );
  }
}
