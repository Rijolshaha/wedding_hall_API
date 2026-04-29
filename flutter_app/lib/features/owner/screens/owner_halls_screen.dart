import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/wedding_hall.dart';
import '../cubit/owner_halls_cubit.dart';
import '../cubit/owner_halls_state.dart';
import 'add_edit_hall_screen.dart';
import 'owner_hall_detail_screen.dart';

class OwnerHallsScreen extends StatefulWidget {
  const OwnerHallsScreen({super.key});

  @override
  State<OwnerHallsScreen> createState() => _OwnerHallsScreenState();
}

class _OwnerHallsScreenState extends State<OwnerHallsScreen> {
  @override
  void initState() {
    super.initState();
    debugPrint('🚀 Owner Halls Screen initState - loading halls...');
    context.read<OwnerHallsCubit>().loadOwnerHalls();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<OwnerHallsCubit, OwnerHallsState>(
        listener: (context, state) {
          if (state is OwnerHallOperationSuccess) {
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
          } else if (state is OwnerHallOperationError) {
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
              if (state is OwnerHallsLoading)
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
              else if (state is OwnerHallsError)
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
              else if (state is OwnerHallsLoaded)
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddEditHallScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Yangi to\'yxona',
          style: TextStyle(color: Colors.white),
        ),
      ).animate().scale(delay: 300.ms, duration: 300.ms),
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
                      'Mening to\'yxonalarim',
                      style:
                          AppTextStyles.headline3.copyWith(color: Colors.white),
                    ).animate(delay: 100.ms).fade(duration: 300.ms),
                    const SizedBox(height: 4),
                    Text(
                      'To\'yxonalarni boshqarish',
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

  Widget _buildHallCard(WeddingHall hall) {
    void openDetail() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OwnerHallDetailScreen(hall: hall),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: openDetail,
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Batafsil'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddEditHallScreen(hall: hall),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Tahrirlash'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showDeleteDialog(hall),
                        icon: const Icon(Icons.delete_rounded, size: 18),
                        label: const Text('O\'chirish'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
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

  void _showDeleteDialog(WeddingHall hall) {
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
              child: Text('To\'yxonani o\'chirish',
                  style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
        content: Text(
          'Haqiqatan ham "${hall.name}" to\'yxonasini o\'chirmoqchimisiz? Bu amalni qaytarib bo\'lmaydi.',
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
              context.read<OwnerHallsCubit>().deleteHall(hall.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('O\'chirish'),
          ),
        ],
      ),
    );
  }
}
