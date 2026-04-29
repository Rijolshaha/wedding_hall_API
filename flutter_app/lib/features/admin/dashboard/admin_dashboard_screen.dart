import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../halls/cubit/admin_halls_cubit.dart';
import '../halls/cubit/admin_halls_state.dart';
import '../bookings/cubit/admin_bookings_state.dart';
import '../bookings/cubit/admin_bookings_cubit.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    debugPrint('🚀 Admin Dashboard initState - loading data...');
    context.read<AdminHallsCubit>().loadAllHalls();
    context.read<AdminBookingsCubit>().loadAllBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<AdminHallsCubit>().loadAllHalls(),
            context.read<AdminBookingsCubit>().loadAllBookings(),
          ]);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildStats()),
            SliverToBoxAdapter(child: _buildQuickActions()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return BlocBuilder<AdminHallsCubit, AdminHallsState>(
      builder: (context, hallsState) {
        return BlocBuilder<AdminBookingsCubit, AdminBookingsState>(
          builder: (context, bookingsState) {
            final hallCount =
                hallsState is AdminHallsLoaded ? hallsState.halls.length : 0;
            final activeCount = hallsState is AdminHallsLoaded
                ? hallsState.halls.where((h) => h.status == 'active').length
                : 0;
            final pendingBookings = bookingsState is AdminBookingsLoaded
                ? bookingsState.bookings
                    .where((b) => b.status == 'pending')
                    .length
                : 0;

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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ).animate().scale(duration: 400.ms),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Administrator paneli',
                              style: AppTextStyles.headline3
                                  .copyWith(color: Colors.white),
                            ).animate(delay: 100.ms).fade(duration: 300.ms),
                            const SizedBox(height: 4),
                            Text(
                              'Tizimni boshqarish',
                              style: AppTextStyles.body3
                                  .copyWith(color: Colors.white70),
                            ).animate(delay: 150.ms).fade(duration: 300.ms),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const GoldDivider(),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat('$hallCount', 'To\'yxonalar')
                          .animate(delay: 200.ms)
                          .fade(duration: 300.ms)
                          .slideY(begin: 0.2),
                      _buildStat('$activeCount', 'Faol')
                          .animate(delay: 250.ms)
                          .fade(duration: 300.ms)
                          .slideY(begin: 0.2),
                      _buildStat('$pendingBookings', 'So\'rovlar')
                          .animate(delay: 300.ms)
                          .fade(duration: 300.ms)
                          .slideY(begin: 0.2),
                    ],
                  ),
                ],
              ),
            )
                .animate()
                .fade(duration: 400.ms)
                .slideY(begin: 0.1, duration: 400.ms);
          },
        );
      },
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.headline3.copyWith(color: Colors.white)),
        const SizedBox(height: 4),
        Text(label,
            style: AppTextStyles.caption.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _buildStats() {
    return BlocBuilder<AdminHallsCubit, AdminHallsState>(
      builder: (context, hallsState) {
        return BlocBuilder<AdminBookingsCubit, AdminBookingsState>(
          builder: (context, bookingsState) {
            if (hallsState is AdminHallsLoading ||
                bookingsState is AdminBookingsLoading) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: List.generate(
                    3,
                    (_) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 100,
                        radius: 16,
                      ),
                    ),
                  ),
                ),
              );
            }

            if (hallsState is AdminHallsError) {
              return _buildErrorCard(
                'To\'yxonalar yuklanmadi',
                hallsState.message,
                () {
                  context.read<AdminHallsCubit>().loadAllHalls();
                },
              );
            }

            if (bookingsState is AdminBookingsError) {
              return _buildErrorCard(
                'Bronlar yuklanmadi',
                bookingsState.message,
                () {
                  context.read<AdminBookingsCubit>().loadAllBookings();
                },
              );
            }

            if (hallsState is AdminHallsLoaded &&
                bookingsState is AdminBookingsLoaded) {
              final revenue = _calculateRevenue(bookingsState.bookings);
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistika',
                      style: AppTextStyles.headline4,
                    ).animate().fade(duration: 300.ms),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.apartment_rounded,
                            title: 'Jami to\'yxonalar',
                            value: '${hallsState.halls.length}',
                            color: AppColors.primary,
                          ).animate(delay: 100.ms).fade(duration: 300.ms),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.check_circle_rounded,
                            title: 'Faol',
                            value:
                                '${hallsState.halls.where((h) => h.status == 'active').length}',
                            color: AppColors.success,
                          ).animate(delay: 150.ms).fade(duration: 300.ms),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.event_note_rounded,
                            title: 'Jami bronlar',
                            value: '${bookingsState.bookings.length}',
                            color: AppColors.primary,
                          ).animate(delay: 200.ms).fade(duration: 300.ms),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            icon: Icons.pending_actions_rounded,
                            title: 'Kutilmoqda',
                            value:
                                '${bookingsState.bookings.where((b) => b.status == 'pending').length}',
                            color: Colors.orange,
                          ).animate(delay: 250.ms).fade(duration: 300.ms),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.payments_rounded,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Tushum (tasdiqlangan bronlar)',
                                style: AppTextStyles.label,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_formatMoney(revenue.total)} so\'m',
                            style: AppTextStyles.headline4,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _miniRevenue(
                                  'Bu oy',
                                  '${_formatMoney(revenue.thisMonth)} so\'m',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _miniRevenue(
                                  'O\'tgan oy',
                                  '${_formatMoney(revenue.lastMonth)} so\'m',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate(delay: 300.ms).fade(duration: 300.ms),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildStatCard({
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
        boxShadow: AppColors.shadow2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: AppTextStyles.headline3.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String title, String message, VoidCallback onRetry) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.error),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: AppColors.error),
                const SizedBox(width: 8),
                Text(title,
                    style: AppTextStyles.headline4
                        .copyWith(color: AppColors.error)),
              ],
            ),
            const SizedBox(height: 12),
            Text(message, style: AppTextStyles.body2),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Qayta urinish'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tezkor harakatlar',
            style: AppTextStyles.headline4,
          ).animate().fade(duration: 300.ms),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  icon: Icons.apartment_rounded,
                  title: 'To\'yxonalar',
                  subtitle: 'Barchasi',
                  color: AppColors.primary,
                  onTap: () {
                    // Navigate to halls tab (index 1)
                    DefaultTabController.of(context).animateTo(1);
                  },
                ).animate(delay: 100.ms).fade(duration: 300.ms),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionCard(
                  icon: Icons.event_note_rounded,
                  title: 'Bronlar',
                  subtitle: 'Barchasi',
                  color: AppColors.primary,
                  onTap: () {
                    // Navigate to bookings tab (index 2)
                    DefaultTabController.of(context).animateTo(2);
                  },
                ).animate(delay: 150.ms).fade(duration: 300.ms),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.shadow2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.label,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniRevenue(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.body2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  _RevenueSummary _calculateRevenue(List<dynamic> bookings) {
    final now = DateTime.now();
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final nextMonthStart = DateTime(now.year, now.month + 1, 1);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);

    double total = 0;
    double thisMonth = 0;
    double lastMonth = 0;

    for (final booking in bookings.where((b) => b.status == 'confirmed')) {
      final amount = booking.totalPrice as double;
      total += amount;
      final date = booking.eventDate as DateTime;

      if (date.isAfter(thisMonthStart.subtract(const Duration(microseconds: 1))) &&
          date.isBefore(nextMonthStart)) {
        thisMonth += amount;
      } else if (date.isAfter(lastMonthStart.subtract(const Duration(microseconds: 1))) &&
          date.isBefore(thisMonthStart)) {
        lastMonth += amount;
      }
    }

    return _RevenueSummary(total: total, thisMonth: thisMonth, lastMonth: lastMonth);
  }

  String _formatMoney(double value) {
    final text = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    return buffer.toString();
  }
}

class _RevenueSummary {
  final double total;
  final double thisMonth;
  final double lastMonth;

  const _RevenueSummary({
    required this.total,
    required this.thisMonth,
    required this.lastMonth,
  });
}
