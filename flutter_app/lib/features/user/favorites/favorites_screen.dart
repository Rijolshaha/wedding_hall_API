import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/models.dart';
import '../halls/cubit/halls_cubit.dart';
import '../halls/hall_detail_screen.dart';
import '../bookings/cubit/bookings_cubit.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: BlocBuilder<HallsCubit, HallsState>(
        builder: (ctx, state) {
          if (state is HallsLoading) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 4,
              itemBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child:
                    ShimmerBox(width: double.infinity, height: 100, radius: 16),
              ),
            );
          }

          if (state is HallsLoaded) {
            final favs = state.halls.where((h) => h.isFavorite).toList();

            if (favs.isEmpty) {
              return const EmptyState(
                icon: Icons.favorite_outline_rounded,
                title: "Sevimlilar bo'sh",
                subtitle: "To'yxonalar ro'yxatidan sevimlilaringizni qo'shing",
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favs.length,
              itemBuilder: (_, i) => _FavCard(
                hall: favs[i],
                onTap: () => Navigator.push(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => MultiBlocProvider(
                      providers: [
                        BlocProvider.value(value: ctx.read<HallsCubit>()),
                        BlocProvider.value(value: ctx.read<BookingsCubit>()),
                      ],
                      child: HallDetailScreen(hallId: favs[i].id),
                    ),
                  ),
                ),
                onRemove: () => ctx.read<HallsCubit>().toggleFavorite(favs[i].id),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final HallModel hall;
  final VoidCallback onTap, onRemove;
  const _FavCard(
      {required this.hall, required this.onTap, required this.onRemove});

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
          // Image
          HallImage(
            imageUrl: hall.mainPhotoUrl.isNotEmpty ? hall.mainPhotoUrl : null,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(16)),
          ),
          // Info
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
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          size: 12, color: AppColors.gold),
                      const SizedBox(width: 4),
                      Text(hall.avgRating.toStringAsFixed(1),
                          style: AppTextStyles.caption),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          _fmt(hall.priceInt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: AppTextStyles.price.copyWith(fontSize: 11),
                        ),
                      ),
                    ]),
                  ]),
            ),
          ),
          // Remove button
          IconButton(
            icon: const Icon(Icons.favorite_rounded,
                color: AppColors.error, size: 20),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: onRemove,
          ),
        ]),
      ),
    );
  }

  String _fmt(int v) {
    final buf = StringBuffer();
    final s = v.toString();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return "$buf so'm";
  }
}
