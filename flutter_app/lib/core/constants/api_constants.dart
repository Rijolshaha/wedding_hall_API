/// API constants for Farg'ona Wedding Hall backend
class ApiConstants {
  // Base URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://farganawedding.pythonanywhere.com',
  );
  static const String apiPrefix = '/api/v1';
  static const String backendHost = 'farganawedding.pythonanywhere.com';
  static const String backendIpFallback = '35.173.69.207';

  /// Fallback base URLs for unstable mobile networks.
  /// If HTTPS handshake/DNS fails on device, app can retry over HTTP.
  static List<String> get fallbackBaseUrls {
    if (baseUrl.startsWith('https://')) {
      return [baseUrl, baseUrl.replaceFirst('https://', 'http://')];
    }
    if (baseUrl.startsWith('http://')) {
      return [baseUrl, baseUrl.replaceFirst('http://', 'https://')];
    }
    return [baseUrl];
  }

  static Uri? buildIpFallbackUri(Uri uri) {
    if (uri.host != backendHost) return null;
    return uri.replace(
      scheme: 'http',
      host: backendIpFallback,
      port: 80,
    );
  }

  /// DNS fallback map for networks where domain resolution fails.
  /// Value is backend IP that serves the same API.
  static const Map<String, String> hostIpFallback = {
    'farganawedding.pythonanywhere.com': '35.173.69.207',
  };

  // Auth endpoints
  static const String login = '/api/token/';
  static const String tokenRefresh = '/api/token/refresh/';
  static const String register = '$apiPrefix/accounts/register/';
  static const String currentUser = '$apiPrefix/accounts/me/';
  static const String userProfile = '$apiPrefix/accounts/profile/';

  // Halls endpoints
  static const String categories = '$apiPrefix/halls/categories/';
  static const String halls = '$apiPrefix/halls/';
  static String hallDetail(int id) => '$apiPrefix/halls/$id/';
  static String hallAvailability(int id) =>
      '$apiPrefix/halls/$id/availability/';

  // Bookings endpoints
  static const String bookings = '$apiPrefix/bookings/';
  static String bookingDetail(int id) => '$apiPrefix/bookings/$id/';

  // Reviews endpoints
  static const String ratings = '$apiPrefix/reviews/ratings/';
  static const String comments = '$apiPrefix/reviews/comments/';
  static const String favorites = '$apiPrefix/reviews/favorites/';

  // Notifications endpoints
  static const String notifications = '$apiPrefix/notifications/';
  static const String unreadCount = '$apiPrefix/notifications/unread_count/';
  static String markAsRead(int id) => '$apiPrefix/notifications/$id/mark_read/';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Storage keys
  static const String tokenKey = 'access_token'; // Alias for accessTokenKey
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String isLoggedInKey = 'is_logged_in';
  static const String userRoleKey = 'user_role';
  static const String userFullNameKey = 'user_full_name';
  static const String usernameKey = 'username';
}
