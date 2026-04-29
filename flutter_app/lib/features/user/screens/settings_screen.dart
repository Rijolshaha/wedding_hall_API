import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = false;
  bool _pushNotifications = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Sozlamalar'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings_rounded,
                      size: 60,
                      color: Colors.white,
                    ),
                  ).animate().scale(duration: 400.ms),
                  const SizedBox(height: 16),
                  Text(
                    'Ilova sozlamalari',
                    style: AppTextStyles.headlineWhite,
                  ).animate(delay: 100.ms).fade(duration: 300.ms),
                ],
              ),
            ),

            // Settings sections
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Notifications section
                  Text('Bildirishnomalar', style: AppTextStyles.headline4)
                      .animate(delay: 150.ms)
                      .fade(duration: 300.ms),
                  const SizedBox(height: 16),

                  _buildSwitchTile(
                    icon: Icons.notifications_rounded,
                    title: 'Bildirishnomalar',
                    subtitle: 'Barcha bildirishnomalarni yoqish/o\'chirish',
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                    },
                    color: Colors.orange,
                  )
                      .animate(delay: 200.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildSwitchTile(
                    icon: Icons.email_rounded,
                    title: 'Email bildirishnomalar',
                    subtitle: 'Email orqali xabar olish',
                    value: _emailNotifications,
                    onChanged: _notificationsEnabled
                        ? (value) {
                            setState(() => _emailNotifications = value);
                          }
                        : null,
                    color: Colors.blue,
                  )
                      .animate(delay: 250.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildSwitchTile(
                    icon: Icons.phone_android_rounded,
                    title: 'Push bildirishnomalar',
                    subtitle: 'Telefonga xabar olish',
                    value: _pushNotifications,
                    onChanged: _notificationsEnabled
                        ? (value) {
                            setState(() => _pushNotifications = value);
                          }
                        : null,
                    color: Colors.green,
                  )
                      .animate(delay: 300.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 32),

                  // Appearance section
                  Text('Ko\'rinish', style: AppTextStyles.headline4)
                      .animate(delay: 350.ms)
                      .fade(duration: 300.ms),
                  const SizedBox(height: 16),

                  _buildSwitchTile(
                    icon: Icons.dark_mode_rounded,
                    title: 'Tungi rejim',
                    subtitle: 'Qorong\'i mavzu',
                    value: _darkMode,
                    onChanged: (value) {
                      setState(() => _darkMode = value);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                              const Text('Tungi rejim tez orada qo\'shiladi'),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    color: Colors.purple,
                  )
                      .animate(delay: 400.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 32),

                  // Privacy section
                  Text('Maxfiylik', style: AppTextStyles.headline4)
                      .animate(delay: 450.ms)
                      .fade(duration: 300.ms),
                  const SizedBox(height: 16),

                  _buildActionTile(
                    icon: Icons.lock_rounded,
                    title: 'Parolni o\'zgartirish',
                    subtitle: 'Yangi parol o\'rnatish',
                    color: AppColors.primary,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'Parol o\'zgartirish tez orada qo\'shiladi'),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  )
                      .animate(delay: 500.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildActionTile(
                    icon: Icons.privacy_tip_rounded,
                    title: 'Maxfiylik siyosati',
                    subtitle: 'Shaxsiy ma\'lumotlar himoyasi',
                    color: Colors.blue,
                    onTap: () {
                      _showPrivacyDialog();
                    },
                  )
                      .animate(delay: 550.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                  const SizedBox(height: 12),

                  _buildActionTile(
                    icon: Icons.delete_rounded,
                    title: 'Hisobni o\'chirish',
                    subtitle: 'Barcha ma\'lumotlarni o\'chirish',
                    color: AppColors.error,
                    onTap: () {
                      _showDeleteAccountDialog();
                    },
                  )
                      .animate(delay: 600.ms)
                      .fade(duration: 300.ms)
                      .slideX(begin: -0.1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        secondary: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: AppTextStyles.body2),
        subtitle: Text(subtitle, style: AppTextStyles.caption),
        activeTrackColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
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
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.body2),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTextStyles.caption),
                    ],
                  ),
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

  void _showPrivacyDialog() {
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
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.privacy_tip_rounded,
                color: Colors.blue,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Maxfiylik siyosati', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Biz sizning shaxsiy ma\'lumotlaringizni himoya qilamiz va ularni uchinchi shaxslarga bermayamiz.',
                style: AppTextStyles.body3,
              ),
              const SizedBox(height: 12),
              Text(
                'To\'plangan ma\'lumotlar:',
                style: AppTextStyles.body2,
              ),
              const SizedBox(height: 8),
              Text(
                '• Ism va email\n• Telefon raqam\n• Bron qilish tarixi\n• Sevimli to\'yxonalar',
                style: AppTextStyles.body3,
              ),
            ],
          ),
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

  void _showDeleteAccountDialog() {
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
                Icons.warning_rounded,
                color: AppColors.error,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Hisobni o\'chirish', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Text(
          'Haqiqatan ham hisobingizni o\'chirmoqchimisiz? Bu amalni qaytarib bo\'lmaydi va barcha ma\'lumotlaringiz o\'chiriladi.',
          style: AppTextStyles.body2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      const Text('Hisobni o\'chirish tez orada qo\'shiladi'),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('O\'chirish'),
          ),
        ],
      ),
    );
  }
}
