import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../bloc/notifications_cubit.dart';
import '../halls/halls_screen.dart';
import '../home/home_screen.dart';
import '../bookings/bookings_screen.dart';
import '../favorites/favorites_screen.dart';
import '../profile/profile_screen.dart';
import '../screens/notifications_screen.dart';

class UserMainScreen extends StatefulWidget {
  const UserMainScreen({super.key});
  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().loadUnreadCount();
  }

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.dashboard_rounded,       label: 'Bosh'),
    _NavItem(icon: Icons.business_rounded,        label: "To'yxonalar"),
    _NavItem(icon: Icons.favorite_rounded,        label: 'Sevimlilar'),
    _NavItem(icon: Icons.calendar_month_rounded,  label: 'Bronlarim'),
    _NavItem(icon: Icons.person_rounded,          label: 'Profil'),
  ];

  final List<Widget> _screens = const [
    HomeScreen(),
    HallsScreen(),
    FavoritesScreen(),
    BookingsScreen(),
    ProfileScreen(),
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
    return PreferredSize(
      preferredSize: const Size.fromHeight(64),
      child: Container(
        color: AppColors.surface,
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              // Logo
              Row(children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.celebration_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text("To'yxonalar",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      fontFamily: 'serif',
                    )),
              ]),
              const Spacer(),
              // Notification bell
              BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) {
                  final unread = state is NotificationsLoaded ? state.unreadCount : 0;
                  return Stack(children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined,
                          color: AppColors.textPrimary, size: 24),
                      onPressed: () async {
                        final notificationsCubit = context.read<NotificationsCubit>();
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const NotificationsScreen(),
                          ),
                        );
                        if (!mounted) return;
                        notificationsCubit.loadUnreadCount();
                      },
                    ),
                    if (unread > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ]);
                },
              ),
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
                        color: selected ? AppColors.primary : AppColors.textHint,
                      ),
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
