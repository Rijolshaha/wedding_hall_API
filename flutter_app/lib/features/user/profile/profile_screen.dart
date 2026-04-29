import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/constants/api_constants.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Foydalanuvchi';
  String _username = '';
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString(ApiConstants.userFullNameKey) ?? 'Foydalanuvchi';
      _username = prefs.getString(ApiConstants.usernameKey) ?? '';
    });
  }

  Future<void> _logout() async {
    // Use AuthBloc to logout
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(0),
      children: [
        // Header card
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.shadow3,
          ),
          child: Row(children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              child: Text(
                _initials(_name),
                style: AppTextStyles.headline4.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_name,
                    style: AppTextStyles.headlineWhite.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text('@$_username',
                    style:
                        AppTextStyles.caption.copyWith(color: Colors.white70)),
              ],
            )),
          ]),
        ),

        const SizedBox(height: 8),

        // Settings
        _Section(title: 'Sozlamalar', children: [
          SwitchListTile(
            value: _darkMode,
            onChanged: (v) => setState(() => _darkMode = v),
            title: Text('Qorong\'u rejim', style: AppTextStyles.body2),
            secondary:
                const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
            activeThumbColor: AppColors.primary,
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined,
                color: AppColors.primary),
            title: Text('Bildirishnomalar', style: AppTextStyles.body2),
            trailing: const Icon(Icons.chevron_right_rounded,
                color: AppColors.textHint),
            onTap: () {},
          ),
          ListTile(
            leading:
                const Icon(Icons.language_rounded, color: AppColors.primary),
            title: Text('Til', style: AppTextStyles.body2),
            trailing: Text("O'zbek", style: AppTextStyles.body3),
            onTap: () {},
          ),
        ]),

        const SizedBox(height: 12),

        _Section(title: 'Ilova haqida', children: [
          ListTile(
            leading: const Icon(Icons.info_outline_rounded,
                color: AppColors.primary),
            title: Text('Versiya', style: AppTextStyles.body2),
            trailing: Text('v1.0.0', style: AppTextStyles.body3),
          ),
        ]),

        const SizedBox(height: 24),

        // Logout
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppButton(
            text: 'Chiqish',
            onTap: _logout,
            color: AppColors.error,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Text(title,
            style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.shadow1,
        ),
        child: Column(children: children),
      ),
    ]);
  }
}
