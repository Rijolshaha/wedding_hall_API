import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/api_exception.dart';
import '../../../core/utils/token_storage.dart';
import '../../models/user.dart';
import '../../models/user_profile.dart';
import '../dio_client.dart';

/// Authentication service
class AuthService {
  final Dio _dio = DioClient.instance;

  /// Login with username and password
  /// Returns access and refresh tokens
  Future<Map<String, String>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final accessToken = data['access'] as String;
        final refreshToken = data['refresh'] as String;

        // Store tokens
        await TokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        return {
          'access': accessToken,
          'refresh': refreshToken,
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

  /// Register new user
  Future<User> register({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String password2,
    String role = 'user',
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: {
          'username': username,
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'password': password,
          'password2': password2,
          'role': role,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // If tokens are returned, store them
        if (data.containsKey('access') && data.containsKey('refresh')) {
          await TokenStorage.saveTokens(
            accessToken: data['access'] as String,
            refreshToken: data['refresh'] as String,
          );
        }

        // Parse user data
        final userData = data.containsKey('user') ? data['user'] : data;
        final user = User.fromJson(userData);

        // Store user ID
        await TokenStorage.saveUserId(user.id);

        return user;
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

  /// Get current authenticated user
  Future<User> getCurrentUser() async {
    try {
      final response = await _dio.get(ApiConstants.currentUser);

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        await TokenStorage.saveUserId(user.id);
        final prefs = await SharedPreferences.getInstance();
        await Future.wait([
          prefs.setBool(ApiConstants.isLoggedInKey, true),
          prefs.setString(ApiConstants.userRoleKey, user.role),
          prefs.setString(ApiConstants.usernameKey, user.username),
          prefs.setString(ApiConstants.userFullNameKey, user.fullName),
          prefs.setString('user_email', user.email ?? ''),
        ]);
        return user;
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

  /// Get user profile
  Future<UserProfile> getUserProfile() async {
    try {
      final response = await _dio.get(ApiConstants.userProfile);

      if (response.statusCode == 200) {
        return UserProfile.fromJson(response.data);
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

  /// Update user profile
  Future<UserProfile> updateProfile({
    String? phone,
    String? address,
    String? bio,
  }) async {
    try {
      final response = await _dio.patch(
        ApiConstants.userProfile,
        data: {
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (bio != null) 'bio': bio,
        },
      );

      if (response.statusCode == 200) {
        return UserProfile.fromJson(response.data);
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

  /// Logout - clear stored tokens
  Future<void> logout() async {
    await TokenStorage.clearTokens();
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setBool(ApiConstants.isLoggedInKey, false),
      prefs.remove(ApiConstants.userRoleKey),
      prefs.remove(ApiConstants.usernameKey),
      prefs.remove(ApiConstants.userFullNameKey),
      prefs.remove('user_email'),
    ]);
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    return await TokenStorage.isAuthenticated();
  }

  /// Get stored access token
  Future<String?> getAccessToken() async {
    return await TokenStorage.getAccessToken();
  }

  /// Get stored refresh token
  Future<String?> getRefreshToken() async {
    return await TokenStorage.getRefreshToken();
  }
}
