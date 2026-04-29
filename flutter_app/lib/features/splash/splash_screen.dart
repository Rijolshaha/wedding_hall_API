import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/constants/api_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(ApiConstants.isLoggedInKey) ?? false;
    final role = prefs.getString(ApiConstants.userRoleKey);
    if (!mounted) return;
    if (loggedIn) {
      context.go(role == 'admin' || role == 'owner' ? '/admin' : '/user');
    } else {
      context.go('/role');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        // Decorative top-right arc
        Positioned(
          top: -60,
          right: -60,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.06),
            ),
          ),
        ),
        Positioned(
          top: -20,
          right: -20,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.04),
            ),
          ),
        ),
        // Decorative bottom-left arc
        Positioned(
          bottom: -60,
          left: -60,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold.withValues(alpha: 0.08),
            ),
          ),
        ),
        // Main content
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: AppColors.shadowPrimary,
                  ),
                  child: Stack(alignment: Alignment.center, children: [
                    const Icon(Icons.celebration_rounded,
                        size: 48, color: Colors.white),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ]),
                ).animate().fade(duration: 600.ms).scale(
                      begin: const Offset(0.6, 0.6),
                      curve: Curves.elasticOut,
                      duration: 800.ms,
                    ),

                const SizedBox(height: 28),

                // App name
                Text(
                  "Farg'ona To'yxonalar",
                  style: AppTextStyles.headline2,
                  textAlign: TextAlign.center,
                ).animate(delay: 400.ms).fade(duration: 500.ms).slideY(
                    begin: 0.3, duration: 500.ms, curve: Curves.easeOut),

                const SizedBox(height: 12),

                // Tagline
                Text(
                  "Eng go'zal to'y kunini rejalashtiramiz",
                  style: AppTextStyles.body3,
                  textAlign: TextAlign.center,
                ).animate(delay: 700.ms).fade(duration: 400.ms),

                const SizedBox(height: 24),

                // Gold divider
                const GoldDivider()
                    .animate(delay: 900.ms)
                    .fade(duration: 300.ms),

                const SizedBox(height: 24),

                // Progress
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const SizedBox(
                    width: 120,
                    height: 2,
                    child: LinearProgressIndicator(
                      backgroundColor: AppColors.border,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                ).animate(delay: 900.ms).fade(duration: 300.ms),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
