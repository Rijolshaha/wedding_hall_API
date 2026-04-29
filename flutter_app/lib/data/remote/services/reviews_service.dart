import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/api_exception.dart';
import '../../models/rating.dart';
import '../../models/comment.dart';
import '../../models/favorite.dart';
import '../dio_client.dart';

/// Reviews service for ratings, comments, and favorites
class ReviewsService {
  final Dio _dio = DioClient.instance;

  /// Create or update rating
  Future<Rating> createRating({
    required int hallId,
    required int score,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.ratings,
        data: {
          'hall': hallId,
          'score': score,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Rating.fromJson(response.data);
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

  /// Create comment
  Future<Comment> createComment({
    required int hallId,
    required String text,
    int? parentId,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.comments,
        data: {
          'hall': hallId,
          'text': text,
          if (parentId != null) 'parent': parentId,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Comment.fromJson(response.data);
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

  /// Get comments for a hall
  Future<List<Comment>> getComments({
    required int hallId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.comments,
        queryParameters: {
          'hall': hallId,
          'page': page,
          'page_size': pageSize,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> results =
            data is List ? data : (data['results'] ?? []);
        return results.map((json) => Comment.fromJson(json)).toList();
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

  /// Toggle favorite (add or remove)
  Future<bool> toggleFavorite(int hallId) async {
    try {
      final response = await _dio.post(
        ApiConstants.favorites,
        data: {'hall': hallId},
      );

      // 201 = created (added to favorites)
      // 204 = deleted (removed from favorites)
      if (response.statusCode == 201) {
        return true; // Added
      } else if (response.statusCode == 204 || response.statusCode == 200) {
        return false; // Removed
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

  /// Get user's favorite halls
  Future<List<Favorite>> getFavorites({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.favorites,
        queryParameters: {
          'page': page,
          'page_size': pageSize,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> results =
            data is List ? data : (data['results'] ?? []);
        return results.map((json) => Favorite.fromJson(json)).toList();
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

  /// Check if hall is favorited
  Future<bool> isFavorite(int hallId) async {
    try {
      final response = await _dio.get(
        ApiConstants.favorites,
        queryParameters: {'hall': hallId},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> results =
            data is List ? data : (data['results'] ?? []);
        return results.any((item) {
          if (item is Map<String, dynamic>) {
            final dynamic hall = item['hall'];
            if (hall is int) return hall == hallId;
            if (hall is String) return int.tryParse(hall) == hallId;
          }
          return false;
        });
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Remove favorite
  Future<void> removeFavorite(int favoriteId) async {
    try {
      final response =
          await _dio.delete('${ApiConstants.favorites}$favoriteId/');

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
}
