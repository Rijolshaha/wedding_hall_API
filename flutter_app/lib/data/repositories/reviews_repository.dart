import '../../core/utils/api_exception.dart';
import '../models/rating.dart';
import '../models/comment.dart';
import '../models/favorite.dart';
import '../remote/services/reviews_service.dart';

/// Reviews repository with caching for favorites
class ReviewsRepository {
  final ReviewsService _reviewsService = ReviewsService();

  // Cache for favorites
  List<Favorite>? _cachedFavorites;
  DateTime? _favoritesCacheTime;
  final Set<int> _favoriteHallIds = {};
  final Duration _cacheDuration = const Duration(minutes: 5);

  /// Create or update rating
  Future<Rating> createRating({
    required int hallId,
    required int score,
  }) async {
    try {
      // Validate score
      if (score < 1 || score > 5) {
        throw ApiException.validationError(
            'Baho 1 dan 5 gacha bo\'lishi kerak');
      }

      return await _reviewsService.createRating(
        hallId: hallId,
        score: score,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Baho berishda xato: ${e.toString()}');
    }
  }

  /// Create comment
  Future<Comment> createComment({
    required int hallId,
    required String text,
    int? parentId,
  }) async {
    try {
      // Validate text
      if (text.trim().isEmpty) {
        throw ApiException.validationError(
            'Komment bo\'sh bo\'lishi mumkin emas');
      }

      if (text.trim().length < 3) {
        throw ApiException.validationError(
            'Komment kamida 3 ta belgidan iborat bo\'lishi kerak');
      }

      return await _reviewsService.createComment(
        hallId: hallId,
        text: text.trim(),
        parentId: parentId,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Komment yozishda xato: ${e.toString()}');
    }
  }

  /// Get comments for a hall
  Future<List<Comment>> getComments({
    required int hallId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      return await _reviewsService.getComments(
        hallId: hallId,
        page: page,
        pageSize: pageSize,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Kommentlarni olishda xato: ${e.toString()}');
    }
  }

  /// Toggle favorite (add or remove)
  Future<bool> toggleFavorite(int hallId) async {
    try {
      final isAdded = await _reviewsService.toggleFavorite(hallId);

      // Update cache
      if (isAdded) {
        _favoriteHallIds.add(hallId);
      } else {
        _favoriteHallIds.remove(hallId);
      }

      // Invalidate favorites list cache
      _cachedFavorites = null;
      _favoritesCacheTime = null;

      return isAdded;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Sevimlilarni o\'zgartirishda xato: ${e.toString()}');
    }
  }

  /// Get user's favorite halls (with caching)
  Future<List<Favorite>> getFavorites({
    int page = 1,
    int pageSize = 20,
    bool forceRefresh = false,
  }) async {
    try {
      // Return cached data if available and not expired
      if (!forceRefresh &&
          _cachedFavorites != null &&
          _favoritesCacheTime != null &&
          DateTime.now().difference(_favoritesCacheTime!) < _cacheDuration) {
        return _cachedFavorites!;
      }

      // Fetch from API
      final favorites = await _reviewsService.getFavorites(
        page: page,
        pageSize: pageSize,
      );

      // Update cache
      _cachedFavorites = favorites;
      _favoritesCacheTime = DateTime.now();

      // Update favorite hall IDs set
      _favoriteHallIds.clear();
      for (final favorite in favorites) {
        if (favorite.hallId != null) {
          _favoriteHallIds.add(favorite.hallId!);
        }
      }

      return favorites;
    } on ApiException {
      // If API fails and we have cached data, return it
      if (_cachedFavorites != null) {
        return _cachedFavorites!;
      }
      rethrow;
    } catch (e) {
      // If we have cached data, return it
      if (_cachedFavorites != null) {
        return _cachedFavorites!;
      }
      throw ApiException(message: 'Sevimlilarni olishda xato: ${e.toString()}');
    }
  }

  /// Check if hall is favorited (from cache)
  bool isFavorite(int hallId) {
    return _favoriteHallIds.contains(hallId);
  }

  /// Check if hall is favorited (from API)
  Future<bool> isFavoriteFromApi(int hallId) async {
    try {
      return await _reviewsService.isFavorite(hallId);
    } catch (e) {
      return false;
    }
  }

  /// Remove favorite
  Future<void> removeFavorite(int favoriteId) async {
    try {
      await _reviewsService.removeFavorite(favoriteId);

      // Invalidate cache
      _cachedFavorites = null;
      _favoritesCacheTime = null;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Sevimlilardan o\'chirishda xato: ${e.toString()}');
    }
  }

  /// Clear cache
  void clearCache() {
    _cachedFavorites = null;
    _favoritesCacheTime = null;
    _favoriteHallIds.clear();
  }
}
