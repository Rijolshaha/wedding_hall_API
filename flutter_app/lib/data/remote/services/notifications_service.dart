import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/api_exception.dart';
import '../../models/notification.dart';
import '../dio_client.dart';

/// Notifications service
class NotificationsService {
  final Dio _dio = DioClient.instance;

  /// Get user's notifications
  Future<Map<String, dynamic>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
        if (isRead != null) 'is_read': isRead,
      };

      final response = await _dio.get(
        ApiConstants.notifications,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Handle paginated response
        final List<dynamic> results = data['results'] ?? [];
        final notifications =
            results.map((json) => AppNotification.fromJson(json)).toList();

        return {
          'notifications': notifications,
          'count': data['count'] ?? notifications.length,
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

  /// Get unread notifications count
  Future<int> getUnreadCount() async {
    try {
      final response = await _dio.get(ApiConstants.unreadCount);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('count')) {
          return data['count'] as int;
        } else if (data is Map && data.containsKey('unread_count')) {
          return data['unread_count'] as int;
        } else if (data is int) {
          return data;
        }
        return 0;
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

  /// Mark notification as read
  Future<AppNotification> markAsRead(int id) async {
    try {
      final response = await _dio.post(ApiConstants.markAsRead(id));

      if (response.statusCode == 200) {
        return AppNotification.fromJson(response.data);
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

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      final response =
          await _dio.post('${ApiConstants.notifications}mark_all_read/');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Delete notification
  Future<void> deleteNotification(int id) async {
    try {
      final response = await _dio.delete('${ApiConstants.notifications}$id/');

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
