import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/remote/services/halls_service.dart';
import 'owner_halls_state.dart';

class OwnerHallsCubit extends Cubit<OwnerHallsState> {
  OwnerHallsCubit() : super(OwnerHallsInitial());

  final HallsService _hallsService = HallsService();

  bool _matchesOwner({
    required dynamic hall,
    required int userId,
  }) {
    return hall.ownerId == userId;
  }

  Future<void> loadOwnerHalls() async {
    emit(OwnerHallsLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt(ApiConstants.userIdKey);

      if (userId == null) {
        emit(const OwnerHallsError('Foydalanuvchi ID topilmadi'));
        return;
      }

      debugPrint('🌐 Loading owner halls for user ID: $userId');

      // Get all halls from API
      final allHalls = await _hallsService.getAllHalls();
      debugPrint('📦 Received ${allHalls.length} halls from API');

      // Filter halls by owner.
      // Backend list serializer may omit owner id, so fallback to owner_name.
      final ownerHalls = allHalls
          .where((hall) => _matchesOwner(
                hall: hall,
                userId: userId,
              ))
          .toList();

      // Fallback: some list serializers omit owner data; resolve via detail API.
      if (ownerHalls.isEmpty && allHalls.isNotEmpty) {
        debugPrint(
            '⚠️ Owner halls empty from list serializer, trying detail fallback...');
        for (final hall in allHalls) {
          if (hall.ownerId != 0) {
            continue;
          }

          try {
            final detail = await _hallsService.getHallDetail(hall.id);
            final detailedHall = detail['hall'];
            final photos = detail['photos'] as List?;
            dynamic resolvedHall = detailedHall;

            if (detailedHall != null &&
                photos != null &&
                photos.isNotEmpty &&
                (detailedHall.mainPhotoUrl == null ||
                    detailedHall.mainPhotoUrl!.isEmpty)) {
              final mainPhoto = photos.firstWhere(
                (photo) => photo.isMain,
                orElse: () => photos.first,
              );
              resolvedHall = detailedHall.copyWith(mainPhoto: mainPhoto.imageUrl);
            }

            if (detailedHall != null &&
                _matchesOwner(
                  hall: resolvedHall,
                  userId: userId,
                )) {
              ownerHalls.add(resolvedHall);
            }
          } catch (e) {
            debugPrint('⚠️ Failed hall detail fallback for hall ${hall.id}: $e');
          }
        }
      }

      debugPrint(
          '✅ Loaded ${ownerHalls.length} owner halls (total: ${allHalls.length})');
      emit(OwnerHallsLoaded(ownerHalls));
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerHallsError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerHallsError('Xatolik: $e'));
    }
  }

  Future<void> createHall({
    required String name,
    required String description,
    required int capacity,
    required double pricePerSeat,
    required String address,
    String? phone,
    int? categoryId,
    List<XFile> images = const [],
  }) async {
    emit(OwnerHallOperationLoading());
    try {
      debugPrint('📤 Creating hall: $name');
      final createdHall = await _hallsService.createHall(
        name: name,
        description: description,
        capacity: capacity,
        pricePerSeat: pricePerSeat,
        address: address,
        phone: phone,
        categoryId: categoryId,
      );

      if (images.isNotEmpty) {
        debugPrint(
          '📤 Uploading ${images.length} photos for hall ID: ${createdHall.id}',
        );
        await _hallsService.uploadHallPhotos(
          hallId: createdHall.id,
          images: images,
        );
      }

      debugPrint('✅ Hall created successfully');
      emit(const OwnerHallOperationSuccess(
          'To\'yxona muvaffaqiyatli qo\'shildi'));
      await loadOwnerHalls();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerHallOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerHallOperationError('Xatolik: $e'));
    }
  }

  Future<void> updateHall({
    required int hallId,
    required String name,
    required String description,
    required int capacity,
    required double pricePerSeat,
    required String address,
    String? phone,
    int? categoryId,
    List<XFile> images = const [],
  }) async {
    emit(OwnerHallOperationLoading());
    try {
      debugPrint('📤 Updating hall ID: $hallId');
      await _hallsService.updateHall(
        hallId: hallId,
        name: name,
        description: description,
        capacity: capacity,
        pricePerSeat: pricePerSeat,
        address: address,
        phone: phone,
        categoryId: categoryId,
      );

      if (images.isNotEmpty) {
        debugPrint('📤 Uploading ${images.length} photos for hall ID: $hallId');
        await _hallsService.uploadHallPhotos(
          hallId: hallId,
          images: images,
        );
      }

      debugPrint('✅ Hall updated successfully');
      emit(const OwnerHallOperationSuccess(
          'To\'yxona muvaffaqiyatli yangilandi'));
      await loadOwnerHalls();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerHallOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerHallOperationError('Xatolik: $e'));
    }
  }

  Future<void> deleteHall(int hallId) async {
    emit(OwnerHallOperationLoading());
    try {
      debugPrint('📤 Deleting hall ID: $hallId');
      await _hallsService.deleteHall(hallId);

      debugPrint('✅ Hall deleted successfully');
      emit(const OwnerHallOperationSuccess(
          'To\'yxona muvaffaqiyatli o\'chirildi'));
      await loadOwnerHalls();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerHallOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerHallOperationError('Xatolik: $e'));
    }
  }
}
