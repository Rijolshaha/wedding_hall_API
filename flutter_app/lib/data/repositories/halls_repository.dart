import '../../core/utils/api_exception.dart';
import '../models/hall_category.dart';
import '../models/wedding_hall.dart';
import '../models/availability.dart';
import '../remote/services/halls_service.dart';

/// Halls repository with caching
class HallsRepository {
  final HallsService _hallsService = HallsService();

  // Cache
  List<HallCategory>? _cachedCategories;
  DateTime? _categoriesCacheTime;
  final Map<int, Map<String, dynamic>> _hallDetailsCache = {};
  final Duration _cacheDuration = const Duration(minutes: 5);

  /// Get all hall categories (with caching)
  Future<List<HallCategory>> getCategories({bool forceRefresh = false}) async {
    try {
      // Return cached data if available and not expired
      if (!forceRefresh &&
          _cachedCategories != null &&
          _categoriesCacheTime != null &&
          DateTime.now().difference(_categoriesCacheTime!) < _cacheDuration) {
        return _cachedCategories!;
      }

      // Fetch from API
      final categories = await _hallsService.getCategories();

      // Update cache
      _cachedCategories = categories;
      _categoriesCacheTime = DateTime.now();

      return categories;
    } on ApiException {
      // If API fails and we have cached data, return it
      if (_cachedCategories != null) {
        return _cachedCategories!;
      }
      rethrow;
    } catch (e) {
      // If we have cached data, return it
      if (_cachedCategories != null) {
        return _cachedCategories!;
      }
      throw ApiException(
          message: 'Kategoriyalarni olishda xato: ${e.toString()}');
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
      return await _hallsService.getHalls(
        page: page,
        pageSize: pageSize,
        categoryId: categoryId,
        search: search,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minCapacity: minCapacity,
        maxCapacity: maxCapacity,
        ordering: ordering,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'To\'yxonalarni olishda xato: ${e.toString()}');
    }
  }

  /// Get hall detail by ID (with caching)
  Future<Map<String, dynamic>> getHallDetail(int id,
      {bool forceRefresh = false}) async {
    try {
      // Return cached data if available and not expired
      if (!forceRefresh && _hallDetailsCache.containsKey(id)) {
        final cached = _hallDetailsCache[id]!;
        final cacheTime = cached['cacheTime'] as DateTime;
        if (DateTime.now().difference(cacheTime) < _cacheDuration) {
          return {
            'hall': cached['hall'],
            'photos': cached['photos'],
            'services': cached['services'],
          };
        }
      }

      // Fetch from API
      final result = await _hallsService.getHallDetail(id);

      // Update cache
      _hallDetailsCache[id] = {
        'hall': result['hall'],
        'photos': result['photos'],
        'services': result['services'],
        'cacheTime': DateTime.now(),
      };

      return result;
    } on ApiException {
      // If API fails and we have cached data, return it
      if (_hallDetailsCache.containsKey(id)) {
        final cached = _hallDetailsCache[id]!;
        return {
          'hall': cached['hall'],
          'photos': cached['photos'],
          'services': cached['services'],
        };
      }
      rethrow;
    } catch (e) {
      // If we have cached data, return it
      if (_hallDetailsCache.containsKey(id)) {
        final cached = _hallDetailsCache[id]!;
        return {
          'hall': cached['hall'],
          'photos': cached['photos'],
          'services': cached['services'],
        };
      }
      throw ApiException(
          message: 'To\'yxona ma\'lumotlarini olishda xato: ${e.toString()}');
    }
  }

  /// Get hall availability dates
  Future<List<Availability>> getHallAvailability(
    int hallId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      return await _hallsService.getHallAvailability(
        hallId,
        startDate: startDate,
        endDate: endDate,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Mavjudlik ma\'lumotlarini olishda xato: ${e.toString()}');
    }
  }

  /// Search halls by name or address
  Future<List<WeddingHall>> searchHalls(String query) async {
    try {
      if (query.trim().isEmpty) {
        return [];
      }
      return await _hallsService.searchHalls(query);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Qidiruvda xato: ${e.toString()}');
    }
  }

  /// Clear cache
  void clearCache() {
    _cachedCategories = null;
    _categoriesCacheTime = null;
    _hallDetailsCache.clear();
  }

  /// Clear specific hall cache
  void clearHallCache(int hallId) {
    _hallDetailsCache.remove(hallId);
  }
}
