import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/models/booking.dart';
import 'cubit/bookings_cubit.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingsCubit, BookingsState>(
      builder: (ctx, state) {
        if (state is BookingsLoading) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 5,
            itemBuilder: (_, __) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child:
                  ShimmerBox(width: double.infinity, height: 100, radius: 16),
            ),
          );
        }
        if (state is BookingsError) {
          return EmptyState(
            icon: Icons.calendar_month_outlined,
            title: 'Yuklanmadi',
            subtitle: state.message,
            buttonText: 'Qayta',
            onButton: () => ctx.read<BookingsCubit>().loadBookings(),
          );
        }
        if (state is BookingsLoaded) {
          return Column(children: [
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [
                _FilterChip('Barchasi', state.filter == null,
                    () => ctx.read<BookingsCubit>().filterByStatus(null)),
                _FilterChip(
                    'Pending',
                    state.filter == BookingStatus.pending,
                    () => ctx
                        .read<BookingsCubit>()
                        .filterByStatus(BookingStatus.pending)),
                _FilterChip(
                    'Tasdiqlangan',
                    state.filter == BookingStatus.confirmed,
                    () => ctx
                        .read<BookingsCubit>()
                        .filterByStatus(BookingStatus.confirmed)),
                _FilterChip(
                    'Bekor',
                    state.filter == BookingStatus.cancelled,
                    () => ctx
                        .read<BookingsCubit>()
                        .filterByStatus(BookingStatus.cancelled)),
              ]),
            ),
            Expanded(
              child: state.filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.calendar_today_outlined,
                      title: 'Bron yo\'q',
                      subtitle: "Hali bron qilmagansiz",
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => ctx.read<BookingsCubit>().loadBookings(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: state.filtered.length,
                        itemBuilder: (_, i) => _BookingCard(
                          booking: state.filtered[i],
                          onCancel: state.filtered[i].status == 'pending'
                              ? () => ctx
                                  .read<BookingsCubit>()
                                  .cancelBooking(state.filtered[i].id)
                              : null,
                        ),
                      ),
                    ),
            ),
          ]);
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
          boxShadow: selected ? AppColors.shadow1 : null,
        ),
        child: Text(label,
            style: AppTextStyles.chip.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            )),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onCancel;
  const _BookingCard({required this.booking, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(booking.status);
    final statusLabel = _statusLabel(booking.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(booking.hall?.name ?? 'To\'yxona',
                  style: AppTextStyles.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis)),
          StatusBadge(text: statusLabel, color: statusColor),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.calendar_today_outlined,
              size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(DateFormat('d MMMM, yyyy', 'uz').format(booking.eventDate),
              style: AppTextStyles.body3),
          const SizedBox(width: 16),
          const Icon(Icons.people_outline_rounded,
              size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text('${booking.guestCount} mehmon', style: AppTextStyles.body3),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Text('Jami: ', style: AppTextStyles.caption),
          Text(booking.formattedTotalPrice,
              style: AppTextStyles.price.copyWith(fontSize: 13)),
          const Spacer(),
          if (onCancel != null)
            GestureDetector(
              onTap: onCancel,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: Text('Bekor qilish',
                    style: AppTextStyles.caption.copyWith(
                        color: AppColors.error, fontWeight: FontWeight.w600)),
              ),
            ),
        ]),
      ]),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'pending':
        return 'Kutilmoqda';
      case 'confirmed':
        return 'Tasdiqlangan';
      case 'cancelled':
        return 'Bekor';
      default:
        return s;
    }
  }
}
