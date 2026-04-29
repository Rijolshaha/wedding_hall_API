import 'package:equatable/equatable.dart';

/// Auth events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Login event
class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  const AuthLoginRequested({
    required this.username,
    required this.password,
  });

  @override
  List<Object?> get props => [username, password];
}

/// Register event
class AuthRegisterRequested extends AuthEvent {
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String password;
  final String password2;
  final String role;

  const AuthRegisterRequested({
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.password,
    required this.password2,
    this.role = 'user',
  });

  @override
  List<Object?> get props =>
      [username, email, firstName, lastName, password, password2, role];
}

/// Logout event
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Check auth status event
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Get current user event
class AuthGetCurrentUser extends AuthEvent {
  const AuthGetCurrentUser();
}
