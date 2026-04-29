import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (ctx, state) {
        if (state is! AuthAuthenticated) {
          return const Center(child: CircularProgressIndicator());
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(ctx, state)),
            SliverToBoxAdapter(child: _buildProfileInfo(ctx, state)),
            SliverToBoxAdapter(child: _buildActions(ctx)),
            SliverToBoxAdapter(child: _buildLogoutSection(ctx)),
          ],
        );
      },
    );
  }

  // ── Header with avatar ───────────────────────
  Widget _buildHeader(BuildContext ctx, AuthAuthenticated state) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Xayrli tong'
        : now.hour < 17
            ? 'Xayrli kun'
            : 'Xayrli kech';

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadow3,
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: Text(
                state.user.username[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ).animate().scale(duration: 400.ms, curve: Curves.easeOut),
          const SizedBox(height: 16),

          // Name
          Text(
            state.user.fullName,
            style: AppTextStyles.headlineWhite,
            textAlign: TextAlign.center,
          ).animate(delay: 100.ms).fade(duration: 300.ms),
          const SizedBox(height: 4),

          // Username
          Text(
            '@${state.user.username}',
            style: AppTextStyles.body3.copyWith(color: Colors.white70),
          ).animate(delay: 150.ms).fade(duration: 300.ms),
          const SizedBox(height: 16),

          // Greeting
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$greeting, ${state.user.fullName.split(' ')[0]}!',
              style: AppTextStyles.body3.copyWith(color: Colors.white),
            ),
          )
              .animate(delay: 200.ms)
              .fade(duration: 300.ms)
              .scale(begin: const Offset(0.8, 0.8)),
        ],
      ),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, duration: 400.ms);
  }

  // ── Profile info cards ───────────────────────
  Widget _buildProfileInfo(BuildContext ctx, AuthAuthenticated state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shaxsiy ma\'lumotlar', style: AppTextStyles.headline4)
              .animate(delay: 250.ms)
              .fade(duration: 300.ms),
          const SizedBox(height: 16),
          _buildInfoCard(
            icon: Icons.email_rounded,
            title: 'Email',
            value: state.user.email ?? 'Kiritilmagan',
            color: Colors.blue,
          ).animate(delay: 300.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.badge_rounded,
            title: 'Rol',
            value: _getRoleText(state.user.role),
            color: AppColors.primary,
          ).animate(delay: 350.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.calendar_today_rounded,
            title: 'Ro\'yxatdan o\'tgan',
            value: DateFormat('d MMMM yyyy', 'uz').format(DateTime.now()),
            color: AppColors.gold,
          ).animate(delay: 400.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.body2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Action buttons ───────────────────────────
  Widget _buildActions(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sozlamalar', style: AppTextStyles.headline4)
              .animate(delay: 450.ms)
              .fade(duration: 300.ms),
          const SizedBox(height: 16),
          _buildActionButton(
            icon: Icons.edit_rounded,
            label: 'Profilni tahrirlash',
            color: AppColors.primary,
            onTap: () {
              Navigator.of(ctx).push(
                MaterialPageRoute(
                  builder: (context) => const EditProfileScreen(),
                ),
              );
            },
          ).animate(delay: 500.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 12),
          _buildActionButton(
            icon: Icons.settings_rounded,
            label: 'Sozlamalar',
            color: Colors.grey.shade700,
            onTap: () {
              Navigator.of(ctx).push(
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ).animate(delay: 550.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 12),
          _buildActionButton(
            icon: Icons.notifications_rounded,
            label: 'Bildirishnomalar',
            color: Colors.orange,
            onTap: () {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: const Text('Bildirishnomalar tez orada qo\'shiladi'),
                  backgroundColor: Colors.orange,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
          ).animate(delay: 600.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 12),
          _buildActionButton(
            icon: Icons.help_outline_rounded,
            label: 'Yordam va qo\'llab-quvvatlash',
            color: Colors.green,
            onTap: () {
              Navigator.of(ctx).push(
                MaterialPageRoute(
                  builder: (context) => const HelpScreen(),
                ),
              );
            },
          ).animate(delay: 650.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 12),
          _buildActionButton(
            icon: Icons.info_outline_rounded,
            label: 'Ilova haqida',
            color: Colors.purple,
            onTap: () {
              _showAboutDialog(ctx);
            },
          ).animate(delay: 700.ms).fade(duration: 300.ms).slideX(begin: -0.1),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(label, style: AppTextStyles.body2),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textHint,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Logout section ───────────────────────────
  Widget _buildLogoutSection(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(ctx),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text('Chiqish'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
                shadowColor: AppColors.error.withValues(alpha: 0.3),
              ),
            ),
          )
              .animate(delay: 750.ms)
              .fade(duration: 300.ms)
              .scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 16),
          Text(
            'Versiya 1.0.0',
            style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
          ).animate(delay: 800.ms).fade(duration: 300.ms),
          const SizedBox(height: 8),
          Text(
            'Farg\'ona To\'yxonalar © 2024',
            style: AppTextStyles.caption.copyWith(color: AppColors.textHint),
          ).animate(delay: 850.ms).fade(duration: 300.ms),
        ],
      ),
    );
  }

  String _getRoleText(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrator';
      case 'owner':
        return 'To\'yxona egasi';
      case 'user':
        return 'Foydalanuvchi';
      default:
        return role;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Chiqish', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Text(
          'Haqiqatan ham tizimdan chiqmoqchimisiz?',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Yo\'q'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Ha, chiqish'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.info_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Ilova haqida', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Farg\'ona To\'yxonalar',
              style: AppTextStyles.headline4,
            ),
            const SizedBox(height: 8),
            Text(
              'Versiya 1.0.0',
              style: AppTextStyles.body3,
            ),
            const SizedBox(height: 16),
            Text(
              'Farg\'ona viloyatidagi eng yaxshi to\'yxonalarni topish va bron qilish uchun ilova.',
              style: AppTextStyles.body3,
            ),
            const SizedBox(height: 16),
            Text(
              '© 2024 Farg\'ona To\'yxonalar',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Yopish'),
          ),
        ],
      ),
    );
  }
}
