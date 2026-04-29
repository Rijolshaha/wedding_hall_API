import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../../data/models/wedding_hall.dart';
import '../../../data/models/hall_photo.dart';
import '../../../data/repositories/halls_repository.dart';
import '../../../core/widgets/app_widgets.dart';
import '../halls/cubit/halls_cubit.dart';
import '../bookings/cubit/bookings_cubit.dart';

class HallDetailScreenSimple extends StatefulWidget {
  final WeddingHall hall;

  const HallDetailScreenSimple({super.key, required this.hall});

  @override
  State<HallDetailScreenSimple> createState() => _HallDetailScreenSimpleState();
}

class _HallDetailScreenSimpleState extends State<HallDetailScreenSimple> {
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
      final result = await _hallsRepository.getHallDetail(widget.hall.id);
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
    // Try to get HallsCubit if available (may be null)
    final hallsCubit = context.read<HallsCubit?>();

    // If HallsCubit is available, use BlocBuilder
    if (hallsCubit != null) {
      return BlocBuilder<HallsCubit, HallsState>(
        builder: (context, state) {
          bool isFavorite = false;
          if (state is HallsLoaded) {
            final hallModel =
                state.halls.where((h) => h.id == widget.hall.id).firstOrNull;
            if (hallModel != null) {
              isFavorite = hallModel.isFavorite;
            }
          }

          return _buildScaffold(context,
              isFavorite: isFavorite, hallsCubit: hallsCubit);
        },
      );
    }

    // If HallsCubit is not available, build without favorite functionality
    return _buildScaffold(context);
  }

  Widget _buildScaffold(BuildContext context,
      {bool isFavorite = false, HallsCubit? hallsCubit}) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            actions: [
              // Favorite button (only show if HallsCubit is available)
              if (hallsCubit != null)
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.white,
                  ),
                  onPressed: () {
                    hallsCubit.toggleFavorite(widget.hall.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isFavorite
                              ? 'Sevimlilardan o\'chirildi'
                              : 'Sevimlilarga qo\'shildi',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: FutureBuilder<List<String>>(
                future: _photoUrlsFuture,
                builder: (context, snapshot) {
                  final urls = {
                    if (widget.hall.mainPhotoUrl != null &&
                        widget.hall.mainPhotoUrl!.isNotEmpty)
                      widget.hall.mainPhotoUrl!,
                    ...?snapshot.data,
                  }.toList();

                  if (urls.length <= 1) {
                    return HallImage(
                      imageUrl: urls.isNotEmpty ? urls.first : null,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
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
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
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
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    widget.hall.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Address with location button
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.hall.address,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      // Location button (if coordinates available)
                      if (widget.hall.latitude != null &&
                          widget.hall.longitude != null)
                        IconButton(
                          icon: const Icon(Icons.map, color: Colors.blue),
                          onPressed: () => _openMap(
                            widget.hall.latitude!,
                            widget.hall.longitude!,
                          ),
                          tooltip: 'Xaritada ko\'rish',
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stats Row
                  Row(
                    children: [
                      // Capacity
                      _buildStatCard(
                        icon: Icons.people,
                        label: 'Sig\'im',
                        value: widget.hall.formattedCapacity,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 12),

                      // Rating
                      _buildStatCard(
                        icon: Icons.star,
                        label: 'Reyting',
                        value:
                            '${widget.hall.avgRating.toStringAsFixed(1)} (${widget.hall.totalRatings})',
                        color: Colors.amber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Price
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.payments,
                          color: Theme.of(context).primaryColor,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Har bir o\'rindiq narxi',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.hall.formattedPrice,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  if (widget.hall.description != null &&
                      widget.hall.description!.isNotEmpty) ...[
                    const Text(
                      'Tavsif',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.hall.description!,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Book Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => _showBookingSheet(context),
                      icon: const Icon(Icons.book_online),
                      label: const Text(
                        'Bron qilish',
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Open map with coordinates
  Future<void> _openMap(double latitude, double longitude) async {
    final url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Xaritani ochib bo\'lmadi')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Xaritani ochishda xato')),
        );
      }
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: context.read<BookingsCubit>(),
        child: _BookingSheet(
          hallId: widget.hall.id,
          hallName: widget.hall.name,
          capacity: widget.hall.capacity,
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

class _BookingSheet extends StatefulWidget {
  final int hallId;
  final String hallName;
  final int capacity;
  final DateTime selectedDate;
  final TextEditingController guestsCtrl, notesCtrl;
  final void Function(DateTime) onDateChanged;
  final VoidCallback onSuccess;

  const _BookingSheet({
    required this.hallId,
    required this.hallName,
    required this.capacity,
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
                  backgroundColor: Colors.green,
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
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
      builder: (ctx, state) {
        final loading = state is BookingsLoading;
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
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
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bron qilish',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.hallName,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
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
                                  primary: Colors.blue,
                                ),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null) {
                            setState(() => _date = picked);
                            widget.onDateChanged(picked);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: loading ? Colors.grey[200] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded,
                            color: Colors.blue, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('d MMMM, yyyy', 'uz').format(_date),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const Spacer(),
                        Icon(Icons.chevron_right_rounded,
                            color: Colors.grey[400]),
                      ],
                    ),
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
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          if (guests > widget.capacity) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '❌ Mehmon soni ${widget.capacity} dan oshmasligi kerak'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          ctx.read<BookingsCubit>().createBooking(
                                hallId: widget.hallId,
                                eventDate: _date,
                                guestCount: guests,
                                notes: widget.notesCtrl.text.trim().isEmpty
                                    ? null
                                    : widget.notesCtrl.text.trim(),
                              );
                        },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}
