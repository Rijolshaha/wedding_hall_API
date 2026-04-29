import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/hall_photo.dart';
import '../../../data/models/wedding_hall.dart';
import '../../../data/remote/services/halls_service.dart';

class AdminHallDetailScreen extends StatefulWidget {
  final WeddingHall hall;

  const AdminHallDetailScreen({super.key, required this.hall});

  @override
  State<AdminHallDetailScreen> createState() => _AdminHallDetailScreenState();
}

class _AdminHallDetailScreenState extends State<AdminHallDetailScreen> {
  final HallsService _hallsService = HallsService();
  final PageController _photoController = PageController();
  late Future<List<String>> _photoUrlsFuture;
  int _photoIndex = 0;

  @override
  void initState() {
    super.initState();
    _photoUrlsFuture = _loadPhotoUrls();
  }

  @override
  void dispose() {
    _photoController.dispose();
    super.dispose();
  }

  Future<List<String>> _loadPhotoUrls() async {
    try {
      final result = await _hallsService.getHallDetail(widget.hall.id);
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
    final hall = widget.hall;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primary,
            title: const Text('To\'yxona ma\'lumotlari'),
            flexibleSpace: FlexibleSpaceBar(
              background: FutureBuilder<List<String>>(
                future: _photoUrlsFuture,
                builder: (context, snapshot) {
                  final urls = {
                    if (hall.mainPhotoUrl != null && hall.mainPhotoUrl!.isNotEmpty)
                      hall.mainPhotoUrl!,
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
                          if (mounted) setState(() => _photoIndex = index);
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
                            final active = index == _photoIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: active ? 16 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hall.name, style: AppTextStyles.headline3),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: AppColors.textHint),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(hall.address, style: AppTextStyles.body2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip(Icons.people_rounded, '${hall.capacity} kishi'),
                      _chip(Icons.attach_money_rounded,
                          '${hall.pricePerSeat.toStringAsFixed(0)} so\'m'),
                      _chip(Icons.person_outline_rounded,
                          hall.ownerName?.isNotEmpty == true
                              ? hall.ownerName!
                              : 'Owner noma\'lum'),
                      _chip(Icons.verified_rounded, hall.status),
                    ],
                  ),
                  if (hall.description != null && hall.description!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text('Tavsif', style: AppTextStyles.headline4),
                    const SizedBox(height: 8),
                    Text(hall.description!, style: AppTextStyles.body2),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
