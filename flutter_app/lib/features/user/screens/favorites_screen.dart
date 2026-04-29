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

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: true,
      bottom: false,
      child: BlocBuilder<HallsCubit, HallsState>(
        builder: (ctx, state) {
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => ctx.read<HallsCubit>().loadHalls(),
            child: CustomScrollView(
              slivers: [
              SliverToBoxAdapter(child: _buildHeader(ctx, state)),
              if (state is HallsLoading)
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.67,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const ShimmerBox(
                        width: double.infinity,
                        height: double.infinity,
                        radius: 20,
                      ),
                      childCount: 6,
                    ),
                  ),
                )
              else if (state is HallsLoaded) ...[
                Builder(
                  builder: (context) {
                    final favoriteHalls =
                        state.halls.where((h) => h.isFavorite).toList();

                    if (favoriteHalls.isEmpty) {
                      return const SliverFillRemaining(
                        child: EmptyState(
                          icon: Icons.favorite_border_rounded,
                          title: 'Sevimlilar yo\'q',
                          subtitle:
                              'Yoqtirgan to\'yxonalaringizni\nshu yerda ko\'rasiz',
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.67,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => _buildFavoriteCard(ctx, favoriteHalls[i])
                              .animate(delay: (i * 50).ms)
                              .fade(duration: 300.ms)
                              .scale(
                                  begin: const Offset(0.9, 0.9),
                                  duration: 300.ms),
                          childCount: favoriteHalls.length,
                        ),
                      ),
                    );
                  },
                ),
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
      ),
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
    final count = state is HallsLoaded
        ? state.halls.where((h) => h.isFavorite).length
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
        Text('Sevimli To\'yxonalar', style: AppTextStyles.headlineWhite),
        const SizedBox(height: 16),
        Row(children: [
          _HeaderStat(value: count.toString(), label: 'Sevimli'),
          const SizedBox(width: 24),
          _HeaderStat(
              value: DateFormat('d MMM', 'uz').format(now), label: 'Bugun'),
        ]),
      ]),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.1, duration: 400.ms);
  }

  // ── Favorite card ────────────────────────────
  Widget _buildFavoriteCard(BuildContext ctx, HallModel hall) {
    return Container(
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
            Navigator.of(ctx).push(
              MaterialPageRoute(
                builder: (context) => HallDetailScreen(hallId: hall.id),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image with favorite button
              Expanded(
                flex: 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: HallImage(
                        imageUrl:
                            hall.mainPhotoUrl.isNotEmpty ? hall.mainPhotoUrl : null,
                        fit: BoxFit.cover,
                      ),
                    ),

                    // Favorite button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.shadow2,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.favorite_rounded,
                            color: AppColors.error,
                          ),
                          iconSize: 20,
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            ctx.read<HallsCubit>().toggleFavorite(hall.id);
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content:
                                    const Text('❤️ Sevimlilardan o\'chirildi'),
                                backgroundColor: AppColors.error,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      Text(
                        hall.name,
                        style: AppTextStyles.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),

                      // Address
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hall.address,
                              style: AppTextStyles.caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Capacity
                      Row(
                        children: [
                          const Icon(
                            Icons.people_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${hall.capacity} kishi',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      const Spacer(),

                      // Price and Rating
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Price
                          Expanded(
                            child: Text(
                              _formatPrice(hall.priceInt),
                              style: AppTextStyles.price.copyWith(fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          // Rating
                          if (hall.totalRatings > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 12,
                                    color: AppColors.gold,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    hall.avgRating.toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    final f = NumberFormat('#,###', 'uz_UZ');
    return "${f.format(price).replaceAll(',', ' ')} so'm";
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
