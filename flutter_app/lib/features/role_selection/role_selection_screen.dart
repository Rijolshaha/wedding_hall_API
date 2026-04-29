import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        Positioned(
          top: -40, right: -40,
          child: Container(
            width: 160, height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.04),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // Header
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Xush kelibsiz! 👋',
                      style: AppTextStyles.headline1),
                  const SizedBox(height: 8),
                  Text(
                    'Davom etish uchun rolingizni tanlang',
                    style: AppTextStyles.body2Secondary,
                  ),
                ])
                    .animate()
                    .fade(duration: 500.ms)
                    .slideY(begin: -0.2, duration: 500.ms),

                const SizedBox(height: 40),

                // User card
                _RoleCard(
                  icon: Icons.person_rounded,
                  title: 'Foydalanuvchi',
                  description: "To'yxonalarni ko'rish, solishtirish va bron qilish",
                  onTap: () => context.go('/auth/user'),
                )
                    .animate(delay: 150.ms)
                    .fade(duration: 400.ms)
                    .slideX(begin: -0.3, duration: 400.ms),

                const SizedBox(height: 16),

                // Admin card
                _RoleCard(
                  icon: Icons.admin_panel_settings_rounded,
                  title: 'Administrator',
                  description: "To'yxonalarni boshqarish, tahlil va monitoring",
                  onTap: () => context.go('/auth/admin'),
                )
                    .animate(delay: 300.ms)
                    .fade(duration: 400.ms)
                    .slideX(begin: 0.3, duration: 400.ms),

                const Spacer(),

                Center(
                  child: Text(
                    "v1.0.0 · Farg'ona, O'zbekiston",
                    style: AppTextStyles.caption,
                  ),
                )
                    .animate(delay: 500.ms)
                    .fade(duration: 300.ms),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });
  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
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
        duration: 150.ms,
        child: AnimatedContainer(
          duration: 150.ms,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _pressed ? AppColors.surfaceAlt : AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.shadow2,
          ),
          child: Row(children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(widget.icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title,
                      style: AppTextStyles.body1.copyWith(
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(widget.description, style: AppTextStyles.body3),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 18),
            ),
          ]),
        ),
      ),
    );
  }
}
