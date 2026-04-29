import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/booking.dart';
import '../cubit/owner_bookings_cubit.dart';
import '../cubit/owner_bookings_state.dart';

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key});

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  @override
  void initState() {
    super.initState();
    debugPrint('🚀 Owner Bookings Screen initState - loading bookings...');
    context.read<OwnerBookingsCubit>().loadOwnerBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<OwnerBookingsCubit, OwnerBookingsState>(
        listener: (context, state) {
          if (state is OwnerBookingOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✅ ${state.message}'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          } else if (state is OwnerBookingOperationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('❌ ${state.message}'),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () =>
                context.read<OwnerBookingsCubit>().loadOwnerBookings(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: _buildFilters()),
                if (state is OwnerBookingsLoading)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: List.generate(
                          3,
                          (_) => const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: ShimmerBox(
                              width: double.infinity,
                              height: 150,
                              radius: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                else if (state is OwnerBookingsError)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: EmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'Xatolik',
                        subtitle: state.message,
                      ),
                    ),
                  )
                else if (state is OwnerBookingsLoaded)
                  state.filteredBookings.isEmpty
                      ? const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: EmptyState(
                              icon: Icons.event_busy_rounded,
                              title: 'Bronlar yo\'q',
                              subtitle: 'Hali hech qanday bron yo\'q',
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.all(20),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final booking = state.filteredBookings[index];
                                return _buildBookingCard(booking)
                                    .animate(delay: (50 * index).ms)
                                    .fade(duration: 300.ms)
                                    .slideX(begin: -0.1);
                              },
                              childCount: state.filteredBookings.length,
                            ),
                          ),
                        ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  Icons.event_note_rounded,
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
                      'Bronlar',
                      style:
                          AppTextStyles.headline3.copyWith(color: Colors.white),
                    ).animate(delay: 100.ms).fade(duration: 300.ms),
                    const SizedBox(height: 4),
                    Text(
                      'To\'yxonalaringizga qilingan bronlar',
                      style:
                          AppTextStyles.body3.copyWith(color: Colors.white70),
                    ).animate(delay: 150.ms).fade(duration: 300.ms),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, duration: 400.ms);
  }

  Widget _buildFilters() {
    return BlocBuilder<OwnerBookingsCubit, OwnerBookingsState>(
      builder: (context, state) {
        if (state is! OwnerBookingsLoaded) return const SizedBox.shrink();

        final currentFilter = state.filter;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'Hammasi',
                  isSelected: currentFilter == null,
                  onTap: () =>
                      context.read<OwnerBookingsCubit>().filterByStatus(null),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Kutilmoqda',
                  isSelected: currentFilter == 'pending',
                  onTap: () => context
                      .read<OwnerBookingsCubit>()
                      .filterByStatus('pending'),
                  color: Colors.orange,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Tasdiqlangan',
                  isSelected: currentFilter == 'confirmed',
                  onTap: () => context
                      .read<OwnerBookingsCubit>()
                      .filterByStatus('confirmed'),
                  color: AppColors.success,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Bekor qilingan',
                  isSelected: currentFilter == 'cancelled',
                  onTap: () => context
                      .read<OwnerBookingsCubit>()
                      .filterByStatus('cancelled'),
                  color: AppColors.error,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? (color ?? AppColors.primary) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? (color ?? AppColors.primary) : AppColors.border,
          ),
          boxShadow: isSelected ? AppColors.shadow2 : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.body3.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    final dateFormat = DateFormat('dd MMM yyyy', 'uz');
    final statusColor = booking.status == 'pending'
        ? Colors.orange
        : booking.status == 'confirmed'
            ? AppColors.success
            : AppColors.error;

    final statusText = booking.status == 'pending'
        ? 'Kutilmoqda'
        : booking.status == 'confirmed'
            ? 'Tasdiqlangan'
            : 'Bekor qilingan';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.displayHallName,
                        style: AppTextStyles.headline4,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bron #${booking.id}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  text: statusText,
                  color: statusColor,
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User info
                Row(
                  children: [
                    const Icon(Icons.person_rounded,
                        size: 16, color: AppColors.textHint),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.user?.fullName ?? 'Foydalanuvchi',
                        style: AppTextStyles.body2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Event date
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 16, color: AppColors.textHint),
                    const SizedBox(width: 8),
                    Text(
                      dateFormat.format(booking.eventDate),
                      style: AppTextStyles.body2,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Guest count
                Row(
                  children: [
                    const Icon(Icons.people_rounded,
                        size: 16, color: AppColors.textHint),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.guestCount} kishi',
                      style: AppTextStyles.body2,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Total price
                Row(
                  children: [
                    const Icon(Icons.attach_money_rounded,
                        size: 16, color: AppColors.textHint),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.totalPrice.toStringAsFixed(0)} so\'m',
                      style: AppTextStyles.body2.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),

                // Notes if available
                if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.note_rounded,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            booking.notes!,
                            style: AppTextStyles.body3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Action buttons for pending bookings
                if (booking.status == 'pending') ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showApproveDialog(booking),
                          icon:
                              const Icon(Icons.check_circle_rounded, size: 18),
                          label: const Text('Qabul qilish'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showCancelDialog(booking),
                          icon: const Icon(Icons.cancel_rounded, size: 18),
                          label: const Text('Rad etish'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.error),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showApproveDialog(Booking booking) {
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
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Bronni tasdiqlash', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Text(
          'Haqiqatan ham bu bronni tasdiqlamoqchimisiz?',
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
              context.read<OwnerBookingsCubit>().approveBooking(booking.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Tasdiqlash'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(Booking booking) {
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
              child: Text('Bronni rad etish', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Text(
          '${booking.displayHallName} uchun bu bronni rad etmoqchimisiz?',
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
              context.read<OwnerBookingsCubit>().cancelBooking(booking.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Rad etish'),
          ),
        ],
      ),
    );
  }
}
