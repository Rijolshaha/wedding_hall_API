import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../data/models/models.dart';
import '../../../../data/models/user.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../core/constants/api_constants.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  final AuthRepository _authRepo = AuthRepository();

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final result =
          await _authRepo.login(username: username, password: password);
      final user = _toUserModel(result['user']);
      emit(AuthSuccess(user: user));
    } catch (e) {
      emit(AuthError(message: _msg(e)));
    }
  }

  Future<void> register({
    required String username,
    required String password,
    required String password2,
    String? email,
    String? firstName,
    String? lastName,
  }) async {
    emit(const AuthLoading());
    try {
      final result = await _authRepo.register(
        username: username,
        email: email ?? '',
        firstName: firstName ?? '',
        lastName: lastName ?? '',
        password: password,
        password2: password2,
      );
      final user = _toUserModel(result['user']);
      emit(AuthSuccess(user: user));
    } catch (e) {
      emit(AuthError(message: _msg(e)));
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    emit(const AuthInitial());
  }

  Future<bool> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(ApiConstants.isLoggedInKey) ?? false;
  }

  Future<String?> getSavedRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConstants.userRoleKey);
  }

  void resetError() {
    if (state is AuthError) emit(const AuthInitial());
  }

  UserModel _toUserModel(dynamic rawUser) {
    if (rawUser is UserModel) return rawUser;
    if (rawUser is User) {
      return UserModel(
        id: rawUser.id,
        username: rawUser.username,
        email: rawUser.email,
        firstName: rawUser.firstName ?? '',
        lastName: rawUser.lastName ?? '',
        role: UserRoleX.fromString(rawUser.role),
        dateJoined: rawUser.dateJoined ?? DateTime.now(),
      );
    }
    if (rawUser is Map<String, dynamic>) {
      return UserModel.fromJson(rawUser);
    }
    throw StateError('Noto\'g\'ri user formati: ${rawUser.runtimeType}');
  }

  String _msg(Object e) => e.toString().replaceAll('Exception: ', '');
}
