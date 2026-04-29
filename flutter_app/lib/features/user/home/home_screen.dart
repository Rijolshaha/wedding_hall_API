import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/models.dart';
import '../halls/cubit/halls_cubit.dart';
import '../halls/hall_detail_screen.dart';
import '../bookings/cubit/bookings_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HallsCubit, HallsState>(
      builder: (ctx, state) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ctx.read<HallsCubit>().loadHalls(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(ctx, state)),
              if (state is HallsLoading)
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: ShimmerBox(
                            width: double.infinity, height: 120, radius: 16),
                      ),
                      childCount: 5,
                    ),
                  ),
                )
              else if (state is HallsLoaded) ...[
                SliverToBoxAdapter(child: _buildTopRated(ctx, state.halls)),
                SliverToBoxAdapter(child: _buildAll(ctx, state.halls)),
              ] else if (state is HallsError)
                SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.wifi_off_rounded,
                    title: 'Ulanish xatosi',
                    subtitle: state.message,
                    buttonText: 'Qayta yuklash',
                    onButton: () => ctx.read<HallsCubit>().loadHalls(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ── Header banner ────────────────────────────
  Widget _buildHeader(BuildContext ctx, HallsState state) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Xayrli tong'
        : now.hour < 17
            ? 'Xayrli kun'
            : 'Xayrli kech';
    final count = state is HallsLoaded ? state.halls.length : 0;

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
        Text("Farg'ona To'yxonalar", style: AppTextStyles.headlineWhite),
        const SizedBox(height: 16),
        Row(children: [
          _HeaderStat(value: count.toString(), label: "To'yxona"),
          const SizedBox(width: 24),
          _HeaderStat(
              value: DateFormat('d MMM', 'uz').format(now), label: 'Bugun'),
        ]),
      ]),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, duration: 400.ms);
  }

  // ── Top rated horizontal list ────────────────
  Widget _buildTopRated(BuildContext ctx, List<HallModel> halls) {
    final top = [...halls]..sort((a, b) => b.avgRating.compareTo(a.avgRating));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Text('Top reytingli', style: AppTextStyles.headline4),
      ),
      SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: top.take(8).length,
          itemBuilder: (_, i) => _HallCardH(
            hall: top[i],
            onTap: () => _openDetail(ctx, top[i]),
          ),
        ),
      ),
    ]);
  }

  // ── All halls vertical list ──────────────────
  Widget _buildAll(BuildContext ctx, List<HallModel> halls) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Text("Barcha to'yxonalar", style: AppTextStyles.headline4),
      ),
      ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: halls.length,
        itemBuilder: (_, i) => _HallCardV(
          hall: halls[i],
          onTap: () => _openDetail(ctx, halls[i]),
          onFav: () => ctx.read<HallsCubit>().toggleFavorite(halls[i].id),
        ),
      ),
      const SizedBox(height: 20),
    ]);
  }

  // ── Navigate to detail with BLoC providers ───
  void _openDetail(BuildContext ctx, HallModel hall) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: ctx.read<HallsCubit>()),
            BlocProvider.value(value: ctx.read<BookingsCubit>()),
          ],
          child: HallDetailScreen(hallId: hall.id),
        ),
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

// ── Horizontal card ───────────────────────────
class _HallCardH extends StatelessWidget {
  final HallModel hall;
  final VoidCallback onTap;
  const _HallCardH({required this.hall, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.shadow2,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: HallImage(
              imageUrl: hall.mainPhotoUrl.isNotEmpty ? hall.mainPhotoUrl : null,
              height: 110,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(hall.name,
                  style: AppTextStyles.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.star_rounded, size: 12, color: AppColors.gold),
                const SizedBox(width: 4),
                Text(hall.avgRating.toStringAsFixed(1),
                    style: AppTextStyles.caption),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(hall.categoryName,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── Vertical card ─────────────────────────────
class _HallCardV extends StatelessWidget {
  final HallModel hall;
  final VoidCallback onTap, onFav;
  const _HallCardV(
      {required this.hall, required this.onTap, required this.onFav});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.shadow1,
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(16)),
            child: HallImage(
              imageUrl: hall.mainPhotoUrl.isNotEmpty ? hall.mainPhotoUrl : null,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hall.name,
                        style: AppTextStyles.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(hall.address,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          size: 12, color: AppColors.gold),
                      const SizedBox(width: 4),
                      Text(hall.avgRating.toStringAsFixed(1),
                          style: AppTextStyles.caption),
                      const Spacer(),
                      Text(_fmt(hall.priceInt),
                          style: AppTextStyles.price.copyWith(fontSize: 12)),
                    ]),
                  ]),
            ),
          ),
          IconButton(
            icon: Icon(
              hall.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_outline_rounded,
              color: hall.isFavorite ? AppColors.error : AppColors.textHint,
              size: 20,
            ),
            onPressed: onFav,
          ),
        ]),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────
String _fmt(int v) {
  final f = NumberFormat('#,###', 'uz_UZ');
  return "${f.format(v).replaceAll(',', ' ')} so'm";
}
