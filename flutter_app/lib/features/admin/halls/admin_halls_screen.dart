import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import 'cubit/admin_halls_cubit.dart';
import 'cubit/admin_halls_state.dart';
import 'admin_hall_detail_screen.dart';
import '../../../data/models/wedding_hall.dart';

class AdminHallsScreen extends StatefulWidget {
  const AdminHallsScreen({super.key});
  @override
  State<AdminHallsScreen> createState() => _AdminHallsScreenState();
}

class _AdminHallsScreenState extends State<AdminHallsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    debugPrint('🚀 Admin Halls Screen initState - loading halls...');
    context.read<AdminHallsCubit>().loadAllHalls();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<AdminHallsCubit, AdminHallsState>(
        listener: (context, state) {
          if (state is AdminHallOperationSuccess) {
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
          } else if (state is AdminHallOperationError) {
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
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildSearchBar()),
              if (state is AdminHallsLoading)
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
                            height: 120,
                            radius: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else if (state is AdminHallsError)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: EmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Xatolik',
                      subtitle: state.message,
                      buttonText: 'Qayta',
                      onButton: () =>
                          context.read<AdminHallsCubit>().loadAllHalls(),
                    ),
                  ),
                )
              else if (state is AdminHallsLoaded)
                state.halls.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: EmptyState(
                            icon: Icons.apartment_outlined,
                            title: 'To\'yxonalar yo\'q',
                            subtitle:
                                'Hali hech qanday to\'yxona qo\'shilmagan',
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.all(20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final hall = state.halls[index];
                              return _buildHallCard(hall)
                                  .animate(delay: (50 * index).ms)
                                  .fade(duration: 300.ms)
                                  .slideX(begin: -0.1);
                            },
                            childCount: state.halls.length,
                          ),
                        ),
                      ),
            ],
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
                  Icons.apartment_rounded,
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
                      'Barcha to\'yxonalar',
                      style:
                          AppTextStyles.headline3.copyWith(color: Colors.white),
                    ).animate(delay: 100.ms).fade(duration: 300.ms),
                    const SizedBox(height: 4),
                    Text(
                      'Tizimda mavjud barcha to\'yxonalar',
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

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow1,
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => context.read<AdminHallsCubit>().search(v),
        style: AppTextStyles.body2,
        decoration: InputDecoration(
          hintText: "To'yxona qidiring...",
          hintStyle: AppTextStyles.hintStyle,
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.primary, size: 20),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    context.read<AdminHallsCubit>().search('');
                  })
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildHallCard(WeddingHall hall) {
    void openDetail() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AdminHallDetailScreen(hall: hall),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow2,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: openDetail,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HallImage(
                imageUrl: hall.mainPhotoUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            hall.name,
                            style: AppTextStyles.headline4,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        StatusBadge(
                          text: hall.status == 'active'
                              ? 'Faol'
                              : hall.status == 'inactive'
                                  ? 'Nofaol'
                                  : 'Kutilmoqda',
                          color: hall.status == 'active'
                              ? AppColors.success
                              : hall.status == 'inactive'
                                  ? AppColors.error
                                  : Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 16, color: AppColors.textHint),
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
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildInfoChip(
                          icon: Icons.people_rounded,
                          label: '${hall.capacity} kishi',
                        ),
                        const SizedBox(width: 8),
                        _buildInfoChip(
                          icon: Icons.attach_money_rounded,
                          label: '${hall.pricePerSeat.toStringAsFixed(0)} so\'m',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: openDetail,
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Batafsil ko\'rish'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
