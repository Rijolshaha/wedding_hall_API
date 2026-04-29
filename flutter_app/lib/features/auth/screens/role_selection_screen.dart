import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selectedRole;

  void _navigateToAuth(BuildContext context, bool isLogin) {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Iltimos, rolni tanlang',
            style: AppTextStyles.body2.copyWith(color: Colors.white),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (isLogin) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RegisterScreen(preSelectedRole: _selectedRole!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background gradient top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 320,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                    AppColors.primaryLight
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // Decorative circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: 40,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            top: 100,
            left: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                    child: Column(
                      children: [
                        // Logo icon
                        Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.5),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.celebration_rounded,
                            size: 44,
                            color: Colors.white,
                          ),
                        )
                            .animate()
                            .scale(duration: 500.ms, curve: Curves.elasticOut),

                        const SizedBox(height: 20),

                        Text(
                          "Farg'ona To'yxonalar",
                          style: AppTextStyles.headline2.copyWith(
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        )
                            .animate(delay: 100.ms)
                            .fade(duration: 400.ms)
                            .slideY(begin: 0.2),

                        const SizedBox(height: 8),

                        // Gold divider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 1,
                              color: AppColors.gold.withValues(alpha: 0.6),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 1,
                              color: AppColors.gold.withValues(alpha: 0.6),
                            ),
                          ],
                        ).animate(delay: 200.ms).fade(duration: 400.ms),

                        const SizedBox(height: 12),

                        Text(
                          'Davom etish uchun rolni tanlang',
                          style: AppTextStyles.body2.copyWith(
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ).animate(delay: 250.ms).fade(duration: 400.ms),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Cards section
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: AppColors.shadow3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Rolni tanlang',
                          style: AppTextStyles.headline4,
                          textAlign: TextAlign.center,
                        ).animate(delay: 300.ms).fade(duration: 300.ms),

                        const SizedBox(height: 20),

                        // User role card
                        _RoleCard(
                          icon: Icons.person_rounded,
                          title: "Foydalanuvchi",
                          description: "To'yxonalarni ko'rish va bron qilish",
                          value: 'user',
                          selectedValue: _selectedRole,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4A90D9), Color(0xFF357ABD)],
                          ),
                          onTap: () => setState(() => _selectedRole = 'user'),
                        )
                            .animate(delay: 350.ms)
                            .fade(duration: 300.ms)
                            .slideX(begin: -0.1),

                        const SizedBox(height: 12),

                        // Owner role card
                        _RoleCard(
                          icon: Icons.business_rounded,
                          title: "To'yxona Egasi",
                          description:
                              "To'yxonalarni boshqarish va bronlarni ko'rish",
                          value: 'owner',
                          selectedValue: _selectedRole,
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryLight],
                          ),
                          onTap: () => setState(() => _selectedRole = 'owner'),
                        )
                            .animate(delay: 400.ms)
                            .fade(duration: 300.ms)
                            .slideX(begin: -0.1),

                        const SizedBox(height: 12),

                        // Admin role card
                        _RoleCard(
                          icon: Icons.admin_panel_settings_rounded,
                          title: 'Administrator',
                          description: "Tizimni to'liq boshqarish",
                          value: 'admin',
                          selectedValue: _selectedRole,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2E7D52), Color(0xFF43A573)],
                          ),
                          onTap: () => setState(() => _selectedRole = 'admin'),
                        )
                            .animate(delay: 450.ms)
                            .fade(duration: 300.ms)
                            .slideX(begin: -0.1),

                        const SizedBox(height: 28),

                        // Login button
                        ElevatedButton(
                          onPressed: () => _navigateToAuth(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                          child: Text('Kirish', style: AppTextStyles.button),
                        )
                            .animate(delay: 500.ms)
                            .fade(duration: 300.ms)
                            .slideY(begin: 0.2),

                        const SizedBox(height: 12),

                        // Register button
                        OutlinedButton(
                          onPressed: () => _navigateToAuth(context, false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            "Ro'yxatdan o'tish",
                            style: AppTextStyles.button
                                .copyWith(color: AppColors.primary),
                          ),
                        )
                            .animate(delay: 550.ms)
                            .fade(duration: 300.ms)
                            .slideY(begin: 0.2),
                      ],
                    ),
                  )
                      .animate(delay: 300.ms)
                      .fade(duration: 400.ms)
                      .slideY(begin: 0.15),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String value;
  final String? selectedValue;
  final Gradient gradient;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.selectedValue,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selectedValue;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTint : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppColors.shadow2 : AppColors.shadow1,
        ),
        child: Row(
          children: [
            // Icon container with gradient
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: isSelected ? gradient : null,
                color: isSelected ? null : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 26,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),

            const SizedBox(width: 14),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 15,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),

            // Check indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
