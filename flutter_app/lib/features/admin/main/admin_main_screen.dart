import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../dashboard/admin_dashboard_screen.dart';
import '../halls/admin_halls_screen.dart';
import '../bookings/admin_bookings_screen.dart';
import '../profile/admin_profile_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});
  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _index = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.space_dashboard_rounded, label: 'Panel'),
    _NavItem(icon: Icons.apartment_rounded,       label: "To'yxonalar"),
    _NavItem(icon: Icons.book_online_rounded,     label: 'Bronlar'),
    _NavItem(icon: Icons.person_rounded,          label: 'Profil'),
  ];

  final List<Widget> _screens = const [
    AdminDashboardScreen(),
    AdminHallsScreen(),
    AdminBookingsScreen(),
    AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final titles = ['Admin panel', "To'yxonalar", 'Bronlar', 'Profil'];
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Container(
        color: AppColors.surface,
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shield_rounded,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(titles[_index],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'serif',
                  )),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(_navItems.length, (i) {
            final item = _navItems[i];
            final selected = _index == i;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _index = i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: 200.ms,
                      width: selected ? 40 : 0,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedScale(
                      scale: selected ? 1.15 : 1.0,
                      duration: 200.ms,
                      curve: Curves.elasticOut,
                      child: Icon(item.icon,
                        size: selected ? 24 : 22,
                        color: selected ? AppColors.primary : AppColors.textHint),
                    ),
                    const SizedBox(height: 2),
                    Text(item.label,
                      style: selected
                          ? AppTextStyles.navLabelActive
                          : AppTextStyles.navLabel),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
