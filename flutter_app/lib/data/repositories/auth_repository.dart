import '../../core/utils/api_exception.dart';
import '../models/user.dart';
import '../models/user_profile.dart';
import '../remote/services/auth_service.dart';

/// Authentication repository
class AuthRepository {
  final AuthService _authService = AuthService();

  /// Login with username and password
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final tokens = await _authService.login(
        username: username,
        password: password,
      );

      // Get current user after successful login
      final user = await _authService.getCurrentUser();

      return {
        'user': user,
        'tokens': tokens,
      };
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Login xatosi: ${e.toString()}');
    }
  }

  /// Register new user
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String password2,
    String role = 'user',
  }) async {
    try {
      // Validate passwords match
      if (password != password2) {
        throw ApiException.validationError('Parollar mos kelmaydi');
      }

      // Validate password length
      if (password.length < 6) {
        throw ApiException.validationError(
            'Parol kamida 6 ta belgidan iborat bo\'lishi kerak');
      }

      final user = await _authService.register(
        username: username,
        email: email,
        firstName: firstName,
        lastName: lastName,
        password: password,
        password2: password2,
        role: role,
      );

      // Try to get tokens if auto-login is enabled
      try {
        final tokens = await _authService.login(
          username: username,
          password: password,
        );
        return {
          'user': user,
          'tokens': tokens,
        };
      } catch (e) {
        // If auto-login fails, just return user
        return {
          'user': user,
        };
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Ro\'yxatdan o\'tish xatosi: ${e.toString()}');
    }
  }

  /// Get current authenticated user
  Future<User> getCurrentUser() async {
    try {
      return await _authService.getCurrentUser();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message:
              'Foydalanuvchi ma\'lumotlarini olishda xato: ${e.toString()}');
    }
  }

  /// Get user profile
  Future<UserProfile> getUserProfile() async {
    try {
      return await _authService.getUserProfile();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Profil ma\'lumotlarini olishda xato: ${e.toString()}');
    }
  }

  /// Update user profile
  Future<UserProfile> updateProfile({
    String? phone,
    String? address,
    String? bio,
  }) async {
    try {
      return await _authService.updateProfile(
        phone: phone,
        address: address,
        bio: bio,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Profilni yangilashda xato: ${e.toString()}');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (e) {
      throw ApiException(message: 'Chiqishda xato: ${e.toString()}');
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    try {
      return await _authService.isAuthenticated();
    } catch (e) {
      return false;
    }
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return await _authService.getAccessToken();
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return await _authService.getRefreshToken();
  }
}
