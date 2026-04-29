import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/wedding_hall.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../cubit/owner_halls_cubit.dart';
import '../cubit/owner_halls_state.dart';
import '../cubit/owner_bookings_cubit.dart';
import '../cubit/owner_bookings_state.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    debugPrint('🚀 Owner Dashboard initState - loading data...');
    context.read<OwnerHallsCubit>().loadOwnerHalls();
    context.read<OwnerBookingsCubit>().loadOwnerBookings();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnerHallsCubit, OwnerHallsState>(
      builder: (context, hallsState) {
        return BlocBuilder<OwnerBookingsCubit, OwnerBookingsState>(
          builder: (context, bookingsState) {
            final halls =
                hallsState is OwnerHallsLoaded ? hallsState.halls : <WeddingHall>[];
            final bookings = bookingsState is OwnerBookingsLoaded
                ? bookingsState.bookings
                : <Booking>[];

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildHeader(halls: halls, bookings: bookings),
                ),
                SliverToBoxAdapter(
                  child: _buildBody(
                    context,
                    hallsState: hallsState,
                    bookingsState: bookingsState,
                    halls: halls,
                    bookings: bookings,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildHeader({
    required List<WeddingHall> halls,
    required List<Booking> bookings,
  }) {
    final hallCount = halls.length;
    final activeCount = halls.where((h) => h.status == 'active').length;
    final pendingBookings = bookings.where((b) => b.status == 'pending').length;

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
          Text(
            'Boshqaruv paneli',
            style: AppTextStyles.headlineWhite,
          ),
          const SizedBox(height: 20),
          const GoldDivider(),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat('$hallCount', 'To\'yxonalar'),
              _buildStat('$activeCount', 'Faol'),
              _buildStat('$pendingBookings', 'So\'rovlar'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: AppTextStyles.headline3.copyWith(color: Colors.white)),
        Text(label,
            style: AppTextStyles.caption.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required OwnerHallsState hallsState,
    required OwnerBookingsState bookingsState,
    required List<WeddingHall> halls,
    required List<Booking> bookings,
  }) {
    final isLoading = hallsState is OwnerHallsLoading ||
        bookingsState is OwnerBookingsLoading;
    final error = hallsState is OwnerHallsError
        ? hallsState.message
        : bookingsState is OwnerBookingsError
            ? bookingsState.message
            : null;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Ma\'lumot yuklanmadi',
          subtitle: error,
          buttonText: 'Qayta yuklash',
          onButton: () {
            context.read<OwnerHallsCubit>().loadOwnerHalls();
            context.read<OwnerBookingsCubit>().loadOwnerBookings();
          },
        ),
      );
    }

    final inactiveCount = halls.where((h) => h.status == 'inactive').length;
    final pendingHallCount = halls.where((h) => h.status == 'pending').length;
    final confirmedBookings = bookings.where((b) => b.status == 'confirmed').length;
    final revenue = _calculateRevenue(bookings);
    final recentHalls = halls.take(3).toList();
    final recentBookings = [...bookings]
      ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('To\'yxona holatlari'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _smallMetric('Faol', active: true, value: halls.where((h) => h.status == 'active').length.toString())),
              const SizedBox(width: 10),
              Expanded(child: _smallMetric('Nofaol', value: '$inactiveCount')),
              const SizedBox(width: 10),
              Expanded(child: _smallMetric('Kutilmoqda', value: '$pendingHallCount')),
            ],
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Bronlar holati'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _smallMetric('So\'rovlar', value: '${bookings.where((b) => b.status == 'pending').length}', active: true)),
              const SizedBox(width: 10),
              Expanded(child: _smallMetric('Tasdiqlangan', value: '$confirmedBookings')),
              const SizedBox(width: 10),
              Expanded(child: _smallMetric('Jami', value: '${bookings.length}')),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.payments_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jami tushum (tasdiqlangan)', style: AppTextStyles.caption),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatMoney(revenue.total)} so\'m',
                        style: AppTextStyles.headline4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _smallMetric(
                  'Bu oy',
                  value: '${_formatMoney(revenue.thisMonth)} so\'m',
                  active: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _smallMetric(
                  'O\'tgan oy',
                  value: '${_formatMoney(revenue.lastMonth)} so\'m',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('So\'nggi to\'yxonalar'),
          const SizedBox(height: 10),
          if (recentHalls.isEmpty)
            const EmptyState(
              icon: Icons.apartment_outlined,
              title: 'To\'yxona yo\'q',
              subtitle: 'Yangi to\'yxona qo\'shsangiz shu yerda ko\'rinadi',
            )
          else
            ...recentHalls.map(_hallTile),
          const SizedBox(height: 20),
          _buildSectionTitle('So\'nggi bronlar'),
          const SizedBox(height: 10),
          if (recentBookings.isEmpty)
            const EmptyState(
              icon: Icons.event_note_rounded,
              title: 'Bronlar yo\'q',
              subtitle: 'Yangi bronlar tushganda bu yerda chiqadi',
            )
          else
            ...recentBookings.take(4).map(_bookingTile),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.headline4);
  }

  Widget _smallMetric(String label, {required String value, bool active = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: active ? AppColors.primaryTint : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.headline4),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _hallTile(WeddingHall hall) {
    final badgeColor = hall.status == 'active'
        ? AppColors.success
        : hall.status == 'inactive'
            ? AppColors.error
            : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          HallImage(
            imageUrl: hall.mainPhotoUrl,
            width: 52,
            height: 52,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hall.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.body2),
                Text('${hall.capacity} kishi', style: AppTextStyles.caption),
              ],
            ),
          ),
          StatusBadge(text: hall.status, color: badgeColor),
        ],
      ),
    );
  }

  Widget _bookingTile(Booking booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_note_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.displayHallName, style: AppTextStyles.body2),
                Text(
                  '${booking.formattedEventDate} • ${booking.guestCount} kishi',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          StatusBadge(text: booking.statusText, color: booking.statusColor),
        ],
      ),
    );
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

  _RevenueSummary _calculateRevenue(List<Booking> bookings) {
    final now = DateTime.now();
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final nextMonthStart = DateTime(now.year, now.month + 1, 1);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);

    double total = 0;
    double thisMonth = 0;
    double lastMonth = 0;

    for (final booking in bookings.where((b) => b.status == 'confirmed')) {
      final amount = booking.totalPrice;
      total += amount;

      final date = booking.eventDate;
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
