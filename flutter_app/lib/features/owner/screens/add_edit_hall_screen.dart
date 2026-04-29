import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/hall_photo.dart';
import '../../../data/models/wedding_hall.dart';
import '../../../data/remote/services/halls_service.dart';
import '../cubit/owner_halls_cubit.dart';

class AddEditHallScreen extends StatefulWidget {
  final WeddingHall? hall;

  const AddEditHallScreen({super.key, this.hall});

  @override
  State<AddEditHallScreen> createState() => _AddEditHallScreenState();
}

class _AddEditHallScreenState extends State<AddEditHallScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _capacityController;
  late TextEditingController _priceController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  final ImagePicker _imagePicker = ImagePicker();
  final HallsService _hallsService = HallsService();
  List<XFile> _selectedImages = [];
  bool _isPhotosLoading = false;
  bool _isDeletingPhoto = false;
  bool _isSettingMainPhoto = false;
  bool _isSaving = false;
  List<HallPhoto> _existingPhotos = [];

  bool get isEditing => widget.hall != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hall?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.hall?.description ?? '');
    _capacityController =
        TextEditingController(text: widget.hall?.capacity.toString() ?? '');
    _priceController = TextEditingController(
        text: widget.hall?.pricePerSeat.toStringAsFixed(0) ?? '');
    _addressController =
        TextEditingController(text: widget.hall?.address ?? '');
    _phoneController = TextEditingController(text: widget.hall?.phone ?? '');
    if (isEditing) {
      _loadExistingPhotos();
    }
  }
  Future<void> _loadExistingPhotos() async {
    setState(() => _isPhotosLoading = true);
    try {
      final result = await _hallsService.getHallDetail(widget.hall!.id);
      final photos = (result['photos'] as List?)?.whereType<HallPhoto>().toList() ?? [];
      if (!mounted) return;
      setState(() => _existingPhotos = photos);
    } catch (_) {
      // Non-blocking for edit form.
    } finally {
      if (mounted) {
        setState(() => _isPhotosLoading = false);
      }
    }
  }


  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _capacityController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
            isEditing ? 'To\'yxonani tahrirlash' : 'Yangi to\'yxona qo\'shish'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Asosiy ma\'lumotlar', style: AppTextStyles.headline4)
                        .animate(delay: 150.ms)
                        .fade(duration: 300.ms),
                    const SizedBox(height: 20),

                    // Name
                    AppTextField(
                      label: 'To\'yxona nomi *',
                      hint: 'Masalan: Guliston to\'yxonasi',
                      icon: Icons.apartment_rounded,
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'To\'yxona nomini kiriting';
                        }
                        return null;
                      },
                    )
                        .animate(delay: 200.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 16),

                    // Description
                    AppTextField(
                      label: 'Tavsif *',
                      hint: 'To\'yxona haqida qisqacha ma\'lumot',
                      icon: Icons.description_rounded,
                      controller: _descriptionController,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Tavsifni kiriting';
                        }
                        return null;
                      },
                    )
                        .animate(delay: 250.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 16),

                    // Capacity
                    AppTextField(
                      label: 'Sig\'im (kishilar soni) *',
                      hint: 'Masalan: 500',
                      icon: Icons.people_rounded,
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Sig\'imni kiriting';
                        }
                        final capacity = int.tryParse(value);
                        if (capacity == null || capacity <= 0) {
                          return 'To\'g\'ri sig\'im kiriting';
                        }
                        return null;
                      },
                    )
                        .animate(delay: 300.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 16),

                    // Price per seat
                    AppTextField(
                      label: 'Bir o\'rindiq narxi (so\'m) *',
                      hint: 'Masalan: 225000',
                      icon: Icons.attach_money_rounded,
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Narxni kiriting';
                        }
                        final price = double.tryParse(value);
                        if (price == null || price <= 0) {
                          return 'To\'g\'ri narx kiriting';
                        }
                        return null;
                      },
                    )
                        .animate(delay: 350.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 32),

                    Text('Manzil va aloqa', style: AppTextStyles.headline4)
                        .animate(delay: 400.ms)
                        .fade(duration: 300.ms),
                    const SizedBox(height: 20),

                    // Address
                    AppTextField(
                      label: 'Manzil *',
                      hint: 'To\'liq manzilni kiriting',
                      icon: Icons.location_on_rounded,
                      controller: _addressController,
                      maxLines: 2,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Manzilni kiriting';
                        }
                        return null;
                      },
                    )
                        .animate(delay: 450.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 16),

                    // Phone
                    AppTextField(
                      label: 'Telefon raqam',
                      hint: '+998 XX XXX XX XX',
                      icon: Icons.phone_rounded,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    )
                        .animate(delay: 500.ms)
                        .fade(duration: 300.ms)
                        .slideX(begin: -0.1),
                    const SizedBox(height: 24),
                    Text('Rasmlar', style: AppTextStyles.headline4)
                        .animate(delay: 520.ms)
                        .fade(duration: 300.ms),
                    const SizedBox(height: 10),
                    Text(
                      isEditing
                          ? 'Mavjud to\'yxonaga yangi rasmlar qo\'shishingiz mumkin'
                          : 'To\'yxona yaratishda bir nechta rasm qo\'shishingiz mumkin',
                      style: AppTextStyles.body3,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.add_photo_alternate_rounded),
                      label: Text(
                        _selectedImages.isEmpty
                            ? 'Rasm tanlash'
                            : 'Yana rasm qo\'shish',
                      ),
                    ),
                    if (_selectedImages.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildSelectedImagesGrid(),
                    ],
                    if (isEditing) ...[
                      const SizedBox(height: 16),
                      _buildExistingPhotosSection(),
                    ],
                    const SizedBox(height: 32),

                    // Save button
                    AppButton(
                      text: _isSaving
                          ? (isEditing ? 'Saqlanmoqda...' : 'Qo\'shilmoqda...')
                          : (isEditing ? 'Saqlash' : 'Qo\'shish'),
                      loading: _isSaving,
                      onTap: _isSaving ? null : _saveHall,
                    )
                        .animate(delay: 550.ms)
                        .fade(duration: 300.ms)
                        .scale(begin: const Offset(0.9, 0.9)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isEditing ? Icons.edit_rounded : Icons.add_business_rounded,
              size: 60,
              color: Colors.white,
            ),
          ).animate().scale(duration: 400.ms),
          const SizedBox(height: 16),
          Text(
            isEditing ? 'To\'yxonani tahrirlash' : 'Yangi to\'yxona',
            style: AppTextStyles.headlineWhite,
            textAlign: TextAlign.center,
          ).animate(delay: 100.ms).fade(duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildSelectedImagesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _selectedImages.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final image = _selectedImages[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List>(
                future: image.readAsBytes(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Container(
                      color: AppColors.primaryTint,
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  }
                  return Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                  );
                },
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedImages.removeAt(index);
                    });
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExistingPhotosSection() {
    if (_isPhotosLoading) {
      return const SizedBox(
        height: 90,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_existingPhotos.isEmpty) {
      return const Text('Mavjud rasmlar yo\'q');
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _existingPhotos.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final photo = _existingPhotos[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              HallImage(
                imageUrl: photo.imageUrl,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: _isDeletingPhoto ? null : () => _deleteExistingPhoto(photo),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.delete_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 4,
                bottom: 4,
                child: GestureDetector(
                  onTap: (photo.isMain || _isSettingMainPhoto)
                      ? null
                      : () => _setMainPhoto(photo),
                  child: Container(
                    decoration: BoxDecoration(
                      color: photo.isMain
                          ? AppColors.primary.withValues(alpha: 0.95)
                          : Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          photo.isMain ? Icons.star : Icons.star_border_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          photo.isMain ? 'Main' : 'Set main',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (photo.isMain)
                Positioned(
                  left: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Main',
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImages() async {
    final images = await _imagePicker.pickMultiImage();
    if (images.isEmpty) return;

    setState(() {
      _selectedImages = [..._selectedImages, ...images];
    });
  }

  Future<void> _deleteExistingPhoto(HallPhoto photo) async {
    if (!isEditing || _isDeletingPhoto) return;

    setState(() => _isDeletingPhoto = true);
    try {
      await _hallsService.deleteHallPhoto(
        hallId: widget.hall!.id,
        photoId: photo.id,
      );
      if (!mounted) return;
      setState(() {
        _existingPhotos.removeWhere((p) => p.id == photo.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rasm o\'chirildi')),
      );
      await _loadExistingPhotos();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rasmni o\'chirishda xato: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeletingPhoto = false);
      }
    }
  }

  Future<void> _setMainPhoto(HallPhoto photo) async {
    if (!isEditing || _isSettingMainPhoto || photo.isMain) return;

    setState(() => _isSettingMainPhoto = true);
    try {
      await _hallsService.setMainHallPhoto(
        hallId: widget.hall!.id,
        photoId: photo.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Asosiy rasm yangilandi')),
      );
      await _loadExistingPhotos();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Asosiy rasmni belgilashda xato: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSettingMainPhoto = false);
      }
    }
  }

  void _saveHall() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim();
      final capacity = int.parse(_capacityController.text.trim());
      final pricePerSeat = double.parse(_priceController.text.trim());
      final address = _addressController.text.trim();
      final phone = _phoneController.text.trim();

      if (isEditing) {
        await context.read<OwnerHallsCubit>().updateHall(
              hallId: widget.hall!.id,
              name: name,
              description: description,
              capacity: capacity,
              pricePerSeat: pricePerSeat,
              address: address,
              phone: phone.isNotEmpty ? phone : null,
              images: _selectedImages,
            );
      } else {
        await context.read<OwnerHallsCubit>().createHall(
              name: name,
              description: description,
              capacity: capacity,
              pricePerSeat: pricePerSeat,
              address: address,
              phone: phone.isNotEmpty ? phone : null,
              images: _selectedImages,
            );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
