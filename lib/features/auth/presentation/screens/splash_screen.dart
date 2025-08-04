import 'package:flutter/material.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/auth/presentation/screens/login_screen.dart';
import 'package:exam_guide/features/home/presentation/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // 2 saniye bekleyerek splash ekranını göster
    await Future.delayed(const Duration(seconds: 2));

    // Kullanıcının oturum durumunu kontrol et
    if (SupabaseService.isAuthenticated) {
      // Kullanıcı oturum açmışsa, onboarding tamamlanmış mı kontrol et
      final prefs = await SharedPreferences.getInstance();
      final onboardingCompleted = prefs.getBool(AppConstants.onboardingCompletedKey) ?? false;

      if (onboardingCompleted) {
        // Onboarding tamamlanmışsa ana sayfaya yönlendir
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        // Onboarding tamamlanmamışsa onboarding akışına yönlendir
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          );
        }
      }
    } else {
      // Kullanıcı oturum açmamışsa giriş ekranına yönlendir
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo veya uygulama adı
            Text(
              AppConstants.appName,
              style: const TextStyle(
                color: AppTheme.accentColor,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Yükleniyor göstergesi
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.secondaryColor),
            ),
          ],
        ),
      ),
    );
  }
}

// Onboarding ekranı için geçici bir sınıf (ileride oluşturulacak)
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Bu sınıf geçici olarak oluşturuldu, ileride gerçek onboarding ekranı ile değiştirilecek
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding')),
      body: const Center(child: Text('Onboarding Screen')),
    );
  }
}