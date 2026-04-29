import '../../core/utils/api_exception.dart';
import '../models/notification.dart';
import '../remote/services/notifications_service.dart';

/// Notifications repository with caching for unread count
class NotificationsRepository {
  final NotificationsService _notificationsService = NotificationsService();

  // Cache for unread count
  int? _cachedUnreadCount;
  DateTime? _unreadCountCacheTime;
  final Duration _cacheDuration = const Duration(minutes: 1);

  /// Get user's notifications
  Future<Map<String, dynamic>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  }) async {
    try {
      return await _notificationsService.getNotifications(
        page: page,
        pageSize: pageSize,
        isRead: isRead,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Bildirishnomalarni olishda xato: ${e.toString()}');
    }
  }

  /// Get unread notifications count (with caching)
  Future<int> getUnreadCount({bool forceRefresh = false}) async {
    try {
      // Return cached data if available and not expired
      if (!forceRefresh &&
          _cachedUnreadCount != null &&
          _unreadCountCacheTime != null &&
          DateTime.now().difference(_unreadCountCacheTime!) < _cacheDuration) {
        return _cachedUnreadCount!;
      }

      // Fetch from API
      final count = await _notificationsService.getUnreadCount();

      // Update cache
      _cachedUnreadCount = count;
      _unreadCountCacheTime = DateTime.now();

      return count;
    } on ApiException {
      // If API fails and we have cached data, return it
      if (_cachedUnreadCount != null) {
        return _cachedUnreadCount!;
      }
      rethrow;
    } catch (e) {
      // If we have cached data, return it
      if (_cachedUnreadCount != null) {
        return _cachedUnreadCount!;
      }
      throw ApiException(
          message:
              'O\'qilmagan bildirishnomalar sonini olishda xato: ${e.toString()}');
    }
  }

  /// Mark notification as read
  Future<AppNotification> markAsRead(int id) async {
    try {
      final notification = await _notificationsService.markAsRead(id);

      // Invalidate unread count cache
      _cachedUnreadCount = null;
      _unreadCountCacheTime = null;

      return notification;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message:
              'Bildirishnomani o\'qilgan deb belgilashda xato: ${e.toString()}');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _notificationsService.markAllAsRead();

      // Update cache
      _cachedUnreadCount = 0;
      _unreadCountCacheTime = DateTime.now();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message:
              'Barcha bildirishnomalarni o\'qilgan deb belgilashda xato: ${e.toString()}');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(int id) async {
    try {
      await _notificationsService.deleteNotification(id);

      // Invalidate unread count cache
      _cachedUnreadCount = null;
      _unreadCountCacheTime = null;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Bildirishnomani o\'chirishda xato: ${e.toString()}');
    }
  }

  /// Get unread notifications
  Future<List<AppNotification>> getUnreadNotifications({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final result = await getNotifications(
        page: page,
        pageSize: pageSize,
        isRead: false,
      );
      return result['notifications'] as List<AppNotification>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message:
              'O\'qilmagan bildirishnomalarni olishda xato: ${e.toString()}');
    }
  }

  /// Clear cache
  void clearCache() {
    _cachedUnreadCount = null;
    _unreadCountCacheTime = null;
  }

  /// Decrement unread count (for optimistic updates)
  void decrementUnreadCount() {
    if (_cachedUnreadCount != null && _cachedUnreadCount! > 0) {
      _cachedUnreadCount = _cachedUnreadCount! - 1;
    }
  }
}
