import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

/// Secure token storage using SharedPreferences
class TokenStorage {
  static SharedPreferences? _prefs;

  /// Initialize SharedPreferences
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Get SharedPreferences instance
  static Future<SharedPreferences> get _instance async {
    if (_prefs == null) {
      await init();
    }
    return _prefs!;
  }

  /// Save access token
  static Future<bool> saveAccessToken(String token) async {
    final prefs = await _instance;
    return prefs.setString(ApiConstants.accessTokenKey, token);
  }

  /// Get access token
  static Future<String?> getAccessToken() async {
    final prefs = await _instance;
    return prefs.getString(ApiConstants.accessTokenKey);
  }

  /// Save refresh token
  static Future<bool> saveRefreshToken(String token) async {
    final prefs = await _instance;
    return prefs.setString(ApiConstants.refreshTokenKey, token);
  }

  /// Get refresh token
  static Future<String?> getRefreshToken() async {
    final prefs = await _instance;
    return prefs.getString(ApiConstants.refreshTokenKey);
  }

  /// Save both tokens
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      saveAccessToken(accessToken),
      saveRefreshToken(refreshToken),
    ]);
  }

  /// Save user ID
  static Future<bool> saveUserId(int userId) async {
    final prefs = await _instance;
    return prefs.setInt(ApiConstants.userIdKey, userId);
  }

  /// Get user ID
  static Future<int?> getUserId() async {
    final prefs = await _instance;
    return prefs.getInt(ApiConstants.userIdKey);
  }

  /// Get access token synchronously (only works after init() has been called)
  static String? getAccessTokenSync() {
    return _prefs?.getString(ApiConstants.accessTokenKey);
  }

  /// Check if user is authenticated (has access token)
  static Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all tokens (logout)
  static Future<void> clearTokens() async {
    final prefs = await _instance;
    await Future.wait([
      prefs.remove(ApiConstants.accessTokenKey),
      prefs.remove(ApiConstants.refreshTokenKey),
      prefs.remove(ApiConstants.userIdKey),
    ]);
  }

  /// Clear all app data
  static Future<void> clearAll() async {
    final prefs = await _instance;
    await prefs.clear();
  }
}
