import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/models.dart';
import 'cubit/halls_cubit.dart';
import 'hall_detail_screen.dart';
import '../bookings/cubit/bookings_cubit.dart';

class HallsScreen extends StatefulWidget {
  const HallsScreen({super.key});
  @override
  State<HallsScreen> createState() => _HallsScreenState();
}

class _HallsScreenState extends State<HallsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HallsCubit, HallsState>(
      builder: (ctx, state) {
        return Column(children: [
          // ── Search ──────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            color: AppColors.surface,
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) {
                setState(() {});
                ctx.read<HallsCubit>().search(v);
              },
              style: AppTextStyles.body2,
              decoration: InputDecoration(
                hintText: "To'yxona qidiring...",
                hintStyle: AppTextStyles.hintStyle,
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.primary, size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            size: 18, color: AppColors.textSecondary),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                          ctx.read<HallsCubit>().search('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surfaceAlt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 2),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // ── List ────────────────────────────────
          Expanded(child: _buildBody(ctx, state)),
        ]);
      },
    );
  }

  Widget _buildBody(BuildContext ctx, HallsState state) {
    if (state is HallsLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: ShimmerBox(width: double.infinity, height: 100, radius: 16),
        ),
      );
    }

    if (state is HallsError) {
      return EmptyState(
        icon: Icons.wifi_off_rounded,
        title: 'Yuklanmadi',
        subtitle: state.message,
        buttonText: 'Qayta urinish',
        onButton: () => ctx.read<HallsCubit>().loadHalls(),
      );
    }

    if (state is HallsLoaded) {
      if (state.halls.isEmpty) {
        return const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Topilmadi',
          subtitle: "Boshqa kalit so'z bilan qidiring",
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ctx.read<HallsCubit>().loadHalls(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: state.halls.length,
          itemBuilder: (_, i) {
            final h = state.halls[i];
            return _HallCard(
              hall: h,
              onTap: () => Navigator.push(
                ctx,
                MaterialPageRoute(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider.value(value: ctx.read<HallsCubit>()),
                      BlocProvider.value(value: ctx.read<BookingsCubit>()),
                    ],
                    child: HallDetailScreen(hallId: h.id),
                  ),
                ),
              ),
              onFav: () => ctx.read<HallsCubit>().toggleFavorite(h.id),
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

// ── Hall Card ──────────────────────────────────
class _HallCard extends StatelessWidget {
  final HallModel hall;
  final VoidCallback onTap, onFav;
  const _HallCard(
      {required this.hall, required this.onTap, required this.onFav});

  @override
  Widget build(BuildContext context) {
    final imageUrl = hall.mainPhotoUrl;

    // Debug: log image URL
    debugPrint('🖼️ Hall [${hall.id}] ${hall.name} → imageUrl: "$imageUrl"');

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
          ClipRRect(
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(16)),
            child: HallImage(
              imageUrl: imageUrl.isNotEmpty ? imageUrl : null,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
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
                    Text(hall.categoryName,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.primary)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.star_rounded,
                          size: 12, color: AppColors.gold),
                      const SizedBox(width: 4),
                      Text(hall.avgRating.toStringAsFixed(1),
                          style: AppTextStyles.caption),
                      const Spacer(),
                      Text(
                        _fmt(hall.priceInt),
                        style: AppTextStyles.price.copyWith(fontSize: 11),
                      ),
                    ]),
                  ]),
            ),
          ),
          // Fav button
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
