import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../dashboard/admin_dashboard_screen.dart';
import '../halls/admin_halls_screen.dart';
import '../bookings/admin_bookings_screen.dart';
import '../profile/admin_profile_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: SafeArea(
          top: true,
          bottom: false,
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              AdminDashboardScreen(),
              AdminHallsScreen(),
              AdminBookingsScreen(),
              AdminProfileScreen(),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textHint,
            labelStyle: const TextStyle(fontSize: 12),
            tabs: const [
              Tab(icon: Icon(Icons.dashboard_rounded), text: 'Panel'),
              Tab(icon: Icon(Icons.apartment_rounded), text: 'To\'yxonalar'),
              Tab(icon: Icon(Icons.event_note_rounded), text: 'Bronlar'),
              Tab(icon: Icon(Icons.person_rounded), text: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}
