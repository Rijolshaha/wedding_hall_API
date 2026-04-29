import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/api_exception.dart';
import '../../models/hall_category.dart';
import '../../models/wedding_hall.dart';
import '../../models/hall_photo.dart';
import '../../models/hall_service.dart';
import '../../models/availability.dart';
import '../dio_client.dart';

/// Halls service for wedding hall operations
class HallsService {
  final Dio _dio = DioClient.instance;

  Future<WeddingHall> _withFallbackMainPhoto(WeddingHall hall) async {
    if (hall.mainPhotoUrl != null && hall.mainPhotoUrl!.isNotEmpty) {
      return hall;
    }

    try {
      final detail = await getHallDetail(hall.id);
      final detailedHall = detail['hall'] as WeddingHall?;
      final photos = (detail['photos'] as List?)?.whereType<HallPhoto>().toList() ?? [];

      final detailMain = detailedHall?.mainPhotoUrl;
      if (detailMain != null && detailMain.isNotEmpty) {
        return hall.copyWith(mainPhoto: detailMain);
      }

      if (photos.isNotEmpty) {
        final mainPhoto = photos.firstWhere(
          (photo) => photo.isMain,
          orElse: () => photos.first,
        );
        return hall.copyWith(mainPhoto: mainPhoto.imageUrl);
      }
    } catch (_) {
      // Keep list loading resilient even if detail/photo fallback fails.
    }

    return hall;
  }

  /// Get all hall categories
  Future<List<HallCategory>> getCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categories);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is List
            ? response.data
            : (response.data['results'] ?? []);
        return data.map((json) => HallCategory.fromJson(json)).toList();
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get halls list with pagination and filtering
  Future<Map<String, dynamic>> getHalls({
    int page = 1,
    int pageSize = 20,
    int? categoryId,
    String? search,
    double? minPrice,
    double? maxPrice,
    int? minCapacity,
    int? maxCapacity,
    String? ordering,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
        if (categoryId != null) 'category': categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        if (minPrice != null) 'min_price': minPrice,
        if (maxPrice != null) 'max_price': maxPrice,
        if (minCapacity != null) 'min_capacity': minCapacity,
        if (maxCapacity != null) 'max_capacity': maxCapacity,
        if (ordering != null) 'ordering': ordering,
      };

      final response = await _dio.get(
        ApiConstants.halls,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Handle paginated response
        final List<dynamic> results = data['results'] ?? [];
        final halls =
            results.map((json) => WeddingHall.fromJson(json)).toList();

        return {
          'halls': halls,
          'count': data['count'] ?? halls.length,
          'next': data['next'],
          'previous': data['previous'],
        };
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get hall detail by ID
  Future<Map<String, dynamic>> getHallDetail(int id) async {
    try {
      final response = await _dio.get(ApiConstants.hallDetail(id));

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Parse hall
        final hall = WeddingHall.fromJson(data);

        // Parse photos
        final List<HallPhoto> photos = [];
        if (data.containsKey('photos') && data['photos'] is List) {
          photos.addAll(
            (data['photos'] as List).map((json) => HallPhoto.fromJson(json)),
          );
        }

        // Parse services
        final List<HallService> services = [];
        if (data.containsKey('services') && data['services'] is List) {
          services.addAll(
            (data['services'] as List)
                .map((json) => HallService.fromJson(json)),
          );
        }

        return {
          'hall': hall,
          'photos': photos,
          'services': services,
        };
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get hall availability dates
  Future<List<Availability>> getHallAvailability(
    int hallId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        if (startDate != null)
          'start_date':
              '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
        if (endDate != null)
          'end_date':
              '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
      };

      final response = await _dio.get(
        ApiConstants.hallAvailability(hallId),
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is List
            ? response.data
            : (response.data['results'] ?? []);
        return data.map((json) => Availability.fromJson(json)).toList();
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Search halls by name or address
  Future<List<WeddingHall>> searchHalls(String query) async {
    try {
      final response = await _dio.get(
        ApiConstants.halls,
        queryParameters: {'search': query},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final List<dynamic> results = data['results'] ?? [];
        return results.map((json) => WeddingHall.fromJson(json)).toList();
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get all halls (for owner - returns all halls, filtering done client-side)
  Future<List<WeddingHall>> getAllHalls() async {
    try {
      final allResults = <dynamic>[];
      int page = 1;
      String? nextUrl;

      do {
        final response = await _dio.get(
          nextUrl ?? ApiConstants.halls,
          queryParameters: nextUrl == null ? {'page': page, 'page_size': 100} : null,
        );

        if (response.statusCode != 200) {
          throw ApiException.fromResponse(response.statusCode, response.data);
        }

        if (response.data is List) {
          // Non-paginated API: return immediately.
          allResults.addAll(response.data as List);
          nextUrl = null;
        } else if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final results = data['results'];
          if (results is List) {
            allResults.addAll(results);
          }
          nextUrl = data['next'] as String?;
        } else {
          throw ApiException(message: 'Noto\'g\'ri javob formati');
        }

        page++;
      } while (nextUrl != null);

      final halls = allResults.map((json) => WeddingHall.fromJson(json)).toList();
      final enrichedHalls = await Future.wait(
        halls.map(_withFallbackMainPhoto),
      );
      return enrichedHalls;
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Create a new hall (owner only)
  Future<WeddingHall> createHall({
    required String name,
    required String description,
    required int capacity,
    required double pricePerSeat,
    required String address,
    String? phone,
    int? categoryId,
  }) async {
    try {
      final body = {
        'name': name,
        'description': description,
        'capacity': capacity,
        'price_per_seat': pricePerSeat.toString(),
        'address': address,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (categoryId != null) 'category': categoryId,
      };

      final response = await _dio.post(
        ApiConstants.halls,
        data: body,
      );

      if (response.statusCode == 201) {
        final created = WeddingHall.fromJson(response.data as Map<String, dynamic>);
        if (created.id > 0) {
          return created;
        }

        // Some backend deployments return create serializer without id.
        // Fallback: find the latest matching hall from list endpoint.
        final halls = await getAllHalls();
        final match = halls.where((hall) {
          return hall.name.trim().toLowerCase() == name.trim().toLowerCase() &&
              hall.address.trim().toLowerCase() == address.trim().toLowerCase() &&
              hall.capacity == capacity;
        }).toList();

        if (match.isNotEmpty) {
          return match.first;
        }
        return created;
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Update an existing hall (owner only)
  Future<WeddingHall> updateHall({
    required int hallId,
    required String name,
    required String description,
    required int capacity,
    required double pricePerSeat,
    required String address,
    String? phone,
    int? categoryId,
  }) async {
    try {
      final body = {
        'name': name,
        'description': description,
        'capacity': capacity,
        'price_per_seat': pricePerSeat.toString(),
        'address': address,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (categoryId != null) 'category': categoryId,
      };

      final response = await _dio.put(
        ApiConstants.hallDetail(hallId),
        data: body,
      );

      if (response.statusCode == 200) {
        return WeddingHall.fromJson(response.data);
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Delete a hall (owner only)
  Future<void> deleteHall(int hallId) async {
    try {
      final response = await _dio.delete(ApiConstants.hallDetail(hallId));

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Upload hall photos (multipart, backend field: images)
  Future<List<HallPhoto>> uploadHallPhotos({
    required int hallId,
    required List<XFile> images,
  }) async {
    if (images.isEmpty) return [];

    try {
      final multipartImages = <MultipartFile>[];
      for (final image in images) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          multipartImages.add(
            MultipartFile.fromBytes(
              bytes,
              filename: image.name,
            ),
          );
        } else {
          multipartImages.add(
            await MultipartFile.fromFile(
              image.path,
              filename: image.name,
            ),
          );
        }
      }

      final formData = FormData.fromMap({
        'images': multipartImages,
      });

      final response = await _dio.post(
        '${ApiConstants.hallDetail(hallId)}upload_photos/',
        data: formData,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data
              .map((json) => HallPhoto.fromJson(json as Map<String, dynamic>))
              .toList();
        }
        return [];
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Delete a hall photo by id
  Future<void> deleteHallPhoto({
    required int hallId,
    required int photoId,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.hallDetail(hallId)}delete_photo/',
        data: {'photo_id': photoId},
      );

      if (response.statusCode != 200) {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Set a hall photo as main photo
  Future<void> setMainHallPhoto({
    required int hallId,
    required int photoId,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.hallDetail(hallId)}set_main_photo/',
        data: {'photo_id': photoId},
      );

      if (response.statusCode != 200) {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }
}
