import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/models.dart';
import '../../../data/models/hall_photo.dart';
import '../../../data/repositories/halls_repository.dart';
import 'cubit/halls_cubit.dart';
import '../bookings/cubit/bookings_cubit.dart';

class HallDetailScreen extends StatefulWidget {
  final int hallId;
  const HallDetailScreen({super.key, required this.hallId});
  @override
  State<HallDetailScreen> createState() => _HallDetailScreenState();
}

class _HallDetailScreenState extends State<HallDetailScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  final _guestsCtrl = TextEditingController(text: '100');
  final _notesCtrl = TextEditingController();
  final HallsRepository _hallsRepository = HallsRepository();
  final PageController _photoController = PageController();
  late final Future<List<String>> _photoUrlsFuture;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    _photoUrlsFuture = _loadPhotoUrls();
  }

  @override
  void dispose() {
    _photoController.dispose();
    _guestsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<List<String>> _loadPhotoUrls() async {
    try {
      final result = await _hallsRepository.getHallDetail(widget.hallId);
      final photos = (result['photos'] as List?)?.whereType<HallPhoto>() ?? [];
      final urls = <String>[];
      for (final photo in photos) {
        if (photo.imageUrl.isNotEmpty && !urls.contains(photo.imageUrl)) {
          urls.add(photo.imageUrl);
        }
      }
      return urls;
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HallsCubit, HallsState>(
      builder: (context, state) {
        if (state is! HallsLoaded) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              title: const Text('Yuklanmoqda...'),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final h =
            state.halls.where((hall) => hall.id == widget.hallId).firstOrNull;
        if (h == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              title: const Text('Xato'),
            ),
            body: const Center(child: Text('To\'yxona topilmadi')),
          );
        }

        return _buildContent(context, h);
      },
    );
  }

  Widget _buildContent(BuildContext context, HallModel h) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers: [
        // App bar with hero image
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          backgroundColor: AppColors.primary,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.textPrimary),
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () => context.read<HallsCubit>().toggleFavorite(h.id),
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  h.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  color: h.isFavorite ? AppColors.error : AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: FutureBuilder<List<String>>(
              future: _photoUrlsFuture,
              builder: (context, snapshot) {
                final urls = {
                  if (h.mainPhotoUrl.isNotEmpty) h.mainPhotoUrl,
                  ...?snapshot.data,
                }.toList();

                if (urls.length <= 1) {
                  return HallImage(
                    imageUrl: urls.isNotEmpty ? urls.first : null,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  );
                }

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _photoController,
                      itemCount: urls.length,
                      onPageChanged: (index) {
                        if (mounted) {
                          setState(() => _photoIndex = index);
                        }
                      },
                      itemBuilder: (context, index) => HallImage(
                        imageUrl: urls[index],
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(urls.length, (index) {
                          final isActive = index == _photoIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 16 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Name + status
              Row(children: [
                Expanded(child: Text(h.name, style: AppTextStyles.headline3)),
                StatusBadge(
                  text: h.status.isActive ? 'Ochiq' : 'Yopiq',
                  color:
                      h.status.isActive ? AppColors.success : AppColors.error,
                ),
              ]).animate().fade(duration: 300.ms),

              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Expanded(child: Text(h.address, style: AppTextStyles.body3)),
              ]),

              const SizedBox(height: 12),

              // Stats row
              Row(children: [
                _Stat(
                    icon: Icons.star_rounded,
                    value: h.avgRating.toStringAsFixed(1),
                    label: '${h.totalRatings} baho',
                    color: AppColors.gold),
                const SizedBox(width: 20),
                _Stat(
                    icon: Icons.people_outline_rounded,
                    value: h.capacity.toString(),
                    label: 'Mehmon',
                    color: AppColors.primary),
                const SizedBox(width: 20),
                _Stat(
                    icon: Icons.category_outlined,
                    value: '',
                    label: h.categoryName,
                    color: AppColors.primaryLight),
              ]).animate(delay: 100.ms).fade(duration: 300.ms),

              const SizedBox(height: 16),

              // Price
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.primaryTint2.withValues(alpha: 0.4)),
                ),
                child: Row(children: [
                  const Icon(Icons.payments_outlined,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 12),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Har bir o'rindiq narxi",
                            style: AppTextStyles.caption),
                        Text(_fmt(h.priceInt), style: AppTextStyles.priceLarge),
                      ]),
                ]),
              ).animate(delay: 150.ms).fade(duration: 300.ms),

              const SizedBox(height: 20),

              // Action buttons
              Row(children: [
                Expanded(
                  child: AppButton(
                    text: 'Bron qilish',
                    onTap: () => _showBookingSheet(context, h),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.shadow1,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.phone_outlined,
                        color: AppColors.primary),
                    onPressed: () {
                      // TODO: Add phone call functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Telefon raqami: +998 XX XXX XX XX'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ]).animate(delay: 200.ms).fade(duration: 300.ms),

              const SizedBox(height: 24),
              const GoldDivider(),
              const SizedBox(height: 16),

              Text('Xizmatlar', style: AppTextStyles.headline4),
              const SizedBox(height: 12),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ServiceChip('Parking'),
                  _ServiceChip('WiFi'),
                  _ServiceChip('Musiqa'),
                  _ServiceChip('Konditsioner'),
                ],
              ),

              const SizedBox(height: 32),
            ]),
          ),
        ),
      ]),
    );
  }

  void _showBookingSheet(BuildContext context, HallModel hall) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: context.read<BookingsCubit>(),
        child: _BookingSheet(
          hall: hall,
          selectedDate: _date,
          guestsCtrl: _guestsCtrl,
          notesCtrl: _notesCtrl,
          onDateChanged: (d) => setState(() => _date = d),
          onSuccess: () => Navigator.pop(ctx),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _Stat(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(height: 4),
      if (value.isNotEmpty)
        Text(value, style: AppTextStyles.label.copyWith(color: color)),
      Text(label, style: AppTextStyles.caption),
    ]);
  }
}

class _ServiceChip extends StatelessWidget {
  final String label;
  const _ServiceChip(this.label);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(8),
        border:
            Border.all(color: AppColors.primaryTint2.withValues(alpha: 0.5)),
      ),
      child: Text(label,
          style: AppTextStyles.chip.copyWith(color: AppColors.primary)),
    );
  }
}

class _BookingSheet extends StatefulWidget {
  final HallModel hall;
  final DateTime selectedDate;
  final TextEditingController guestsCtrl, notesCtrl;
  final void Function(DateTime) onDateChanged;
  final VoidCallback onSuccess;
  const _BookingSheet({
    required this.hall,
    required this.selectedDate,
    required this.guestsCtrl,
    required this.notesCtrl,
    required this.onDateChanged,
    required this.onSuccess,
  });
  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  late DateTime _date;
  @override
  void initState() {
    super.initState();
    _date = widget.selectedDate;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingsCubit, BookingsState>(
      listener: (ctx, state) {
        if (state is BookingsLoaded) {
          // Close the bottom sheet first
          widget.onSuccess();
          // Then show success message on the main screen
          Future.delayed(const Duration(milliseconds: 300), () {
            if (ctx.mounted) {
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(
                  content: Text('✅ Bron muvaffaqiyatli yuborildi!'),
                  backgroundColor: AppColors.success,
                  duration: Duration(seconds: 3),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          });
        }
        if (state is BookingsError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text('❌ Xato: ${state.message}'),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
      builder: (ctx, state) {
        final loading = state is BookingsLoading;
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                      child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(999)))),
                  const SizedBox(height: 16),
                  Text('Bron qilish', style: AppTextStyles.headline4),
                  Text(widget.hall.name, style: AppTextStyles.body3),
                  const SizedBox(height: 20),
                  // Date picker
                  GestureDetector(
                    onTap: loading
                        ? null
                        : () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime.now(),
                              lastDate:
                                  DateTime.now().add(const Duration(days: 365)),
                              builder: (ctx, child) => Theme(
                                  data: Theme.of(ctx).copyWith(
                                      colorScheme: const ColorScheme.light(
                                          primary: AppColors.primary)),
                                  child: child!),
                            );
                            if (picked != null) {
                              setState(() => _date = picked);
                              widget.onDateChanged(picked);
                            }
                          },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: loading
                              ? AppColors.border.withValues(alpha: 0.3)
                              : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border)),
                      child: Row(children: [
                        const Icon(Icons.calendar_month_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 12),
                        Text(DateFormat('d MMMM, yyyy', 'uz').format(_date),
                            style: AppTextStyles.body2),
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.textHint),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'Mehmon soni',
                    hint: '100',
                    icon: Icons.people_outline_rounded,
                    controller: widget.guestsCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    label: 'Izoh (ixtiyoriy)',
                    hint: "Qo'shimcha talablar...",
                    icon: Icons.notes_rounded,
                    controller: widget.notesCtrl,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: loading ? 'Yuborilmoqda...' : 'Bronni yuborish',
                    loading: loading,
                    onTap: loading
                        ? null
                        : () {
                            final guests =
                                int.tryParse(widget.guestsCtrl.text) ?? 0;
                            if (guests < 1) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      '❌ Mehmon soni 1 dan katta bo\'lishi kerak'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }
                            if (guests > widget.hall.capacity) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '❌ Mehmon soni ${widget.hall.capacity} dan oshmasligi kerak'),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                              return;
                            }
                            ctx.read<BookingsCubit>().createBooking(
                                  hallId: widget.hall.id,
                                  eventDate: _date,
                                  guestCount: guests,
                                  notes: widget.notesCtrl.text.trim().isEmpty
                                      ? null
                                      : widget.notesCtrl.text.trim(),
                                );
                          },
                  ),
                  const SizedBox(height: 8),
                ]),
          ),
        );
      },
    );
  }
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
