import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'owner_dashboard_screen.dart';
import 'owner_halls_screen.dart';
import 'owner_bookings_screen.dart';
import 'owner_profile_screen.dart';

/// Owner Main Screen with Bottom Navigation
class OwnerMainScreen extends StatefulWidget {
  const OwnerMainScreen({super.key});

  @override
  State<OwnerMainScreen> createState() => _OwnerMainScreenState();
}

class _OwnerMainScreenState extends State<OwnerMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    OwnerDashboardScreen(),
    OwnerHallsScreen(),
    OwnerBookingsScreen(),
    OwnerProfileScreen(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Panel'),
    _NavItem(icon: Icons.apartment_rounded, label: 'To\'yxonalar'),
    _NavItem(icon: Icons.book_online_rounded, label: 'Bronlar'),
    _NavItem(icon: Icons.person_rounded, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: true,
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(_navItems.length, (i) {
            final item = _navItems[i];
            final selected = _currentIndex == i;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _currentIndex = i),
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
                    const SizedBox(height: 6),
                    AnimatedScale(
                      scale: selected ? 1.1 : 1.0,
                      duration: 200.ms,
                      curve: Curves.easeOut,
                      child: Icon(
                        item.icon,
                        size: 24,
                        color:
                            selected ? AppColors.primary : AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: selected
                          ? AppTextStyles.navLabelActive
                          : AppTextStyles.navLabel,
                    ),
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
