import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../bookings/cubit/bookings_cubit.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/models.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  String? _selectedStatus;

  void _loadBookings() {
    context.read<BookingsCubit>().loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingsCubit, BookingsState>(
      builder: (ctx, state) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => _loadBookings(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(ctx, state)),
              SliverToBoxAdapter(child: _buildFilterChips(ctx)),
              if (state is BookingsLoading)
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: ShimmerBox(
                          width: double.infinity,
                          height: 180,
                          radius: 16,
                        ),
                      ),
                      childCount: 3,
                    ),
                  ),
                )
              else if (state is BookingsLoaded) ...[
                if (state.bookings.isEmpty)
                  SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Bronlar yo\'q',
                      subtitle: _selectedStatus == null
                          ? 'Hali hech qanday bron qilmadingiz'
                          : 'Bu statusda bronlar yo\'q',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => _buildBookingCard(ctx, state.bookings[i])
                            .animate(delay: (i * 50).ms)
                            .fade(duration: 300.ms)
                            .slideY(begin: 0.1, duration: 300.ms),
                        childCount: state.bookings.length,
                      ),
                    ),
                  ),
              ] else if (state is BookingsError)
                SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Ulanish xatosi',
                    subtitle: state.message,
                    buttonText: 'Qayta yuklash',
                    onButton: _loadBookings,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ── Header banner ────────────────────────────
  Widget _buildHeader(BuildContext ctx, BookingsState state) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Xayrli tong'
        : now.hour < 17
            ? 'Xayrli kun'
            : 'Xayrli kech';
    final count = state is BookingsLoaded ? state.bookings.length : 0;
    final pendingCount = state is BookingsLoaded
        ? state.bookings.where((b) => b.isPending).length
        : 0;

    return Container(
      margin: const EdgeInsets.all(20),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(greeting,
            style: AppTextStyles.body3.copyWith(color: Colors.white70)),
        const SizedBox(height: 4),
        Text('Mening Bronlarim', style: AppTextStyles.headlineWhite),
        const SizedBox(height: 16),
        Row(children: [
          _HeaderStat(value: count.toString(), label: 'Jami bron'),
          const SizedBox(width: 24),
          _HeaderStat(value: pendingCount.toString(), label: 'Kutilmoqda'),
        ]),
      ]),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, duration: 400.ms);
  }

  // ── Filter chips ─────────────────────────────
  Widget _buildFilterChips(BuildContext ctx) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(
              label: 'Barchasi',
              isSelected: _selectedStatus == null,
              onTap: () {
                setState(() => _selectedStatus = null);
                ctx.read<BookingsCubit>().filterByStatus(null);
              },
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Kutilmoqda',
              isSelected: _selectedStatus == 'pending',
              color: Colors.orange,
              onTap: () {
                setState(() => _selectedStatus = 'pending');
                ctx.read<BookingsCubit>().filterByStatus(BookingStatus.pending);
              },
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Tasdiqlangan',
              isSelected: _selectedStatus == 'confirmed',
              color: AppColors.success,
              onTap: () {
                setState(() => _selectedStatus = 'confirmed');
                ctx
                    .read<BookingsCubit>()
                    .filterByStatus(BookingStatus.confirmed);
              },
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Bekor qilingan',
              isSelected: _selectedStatus == 'cancelled',
              color: AppColors.error,
              onTap: () {
                setState(() => _selectedStatus = 'cancelled');
                ctx
                    .read<BookingsCubit>()
                    .filterByStatus(BookingStatus.cancelled);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final chipColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? chipColor : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isSelected ? AppColors.shadow2 : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // ── Booking card ─────────────────────────────
  Widget _buildBookingCard(BuildContext ctx, Booking booking) {
    final statusColor = booking.statusColor;
    final statusText = booking.statusText;
    final isPending = booking.isPending;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadow2,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Navigate to booking detail
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Hall name and status
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        booking.displayHallName,
                        style: AppTextStyles.headline4,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Event date
                _InfoRow(
                  icon: Icons.calendar_today_rounded,
                  text: DateFormat('d MMMM yyyy, EEEE', 'uz')
                      .format(booking.eventDate),
                ),
                const SizedBox(height: 10),

                // Guest count
                _InfoRow(
                  icon: Icons.people_rounded,
                  text: '${booking.guestCount} mehmon',
                ),
                const SizedBox(height: 10),

                // Total price
                _InfoRow(
                  icon: Icons.payments_rounded,
                  text: booking.formattedTotalPrice,
                  textStyle: AppTextStyles.price,
                ),

                // Notes (if any)
                if (booking.notes != null && booking.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryTint2.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.note_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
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

                // Cancel button (only for pending bookings)
                if (isPending) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showCancelDialog(ctx, booking),
                      icon: const Icon(Icons.cancel_outlined, size: 20),
                      label: const Text('Bekor qilish'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, Booking booking) {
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
              child: Text(
                'Bronni bekor qilish',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          '${booking.displayHallName} uchun ${DateFormat('d MMMM', 'uz').format(booking.eventDate)} sanasidagi bronni bekor qilmoqchimisiz?',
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
              context.read<BookingsCubit>().cancelBooking(booking.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('✅ Bron bekor qilindi'),
                  backgroundColor: AppColors.success,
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
            child: const Text('Ha, bekor qilish'),
          ),
        ],
      ),
    );
  }
}

// ── Header stat ───────────────────────────────
class _HeaderStat extends StatelessWidget {
  final String value, label;
  const _HeaderStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: AppTextStyles.headline3.copyWith(color: Colors.white)),
      Text(label, style: AppTextStyles.caption.copyWith(color: Colors.white70)),
    ]);
  }
}

// ── Info row ──────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle? textStyle;

  const _InfoRow({
    required this.icon,
    required this.text,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: textStyle ?? AppTextStyles.body2,
          ),
        ),
      ],
    );
  }
}
