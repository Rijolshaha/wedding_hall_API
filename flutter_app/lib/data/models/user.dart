import 'package:equatable/equatable.dart';

/// User model
class User extends Equatable {
  final int id;
  final String username;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String role; // 'user', 'owner', 'admin'
  final bool isActive;
  final DateTime? dateJoined;

  const User({
    required this.id,
    required this.username,
    this.email,
    this.firstName,
    this.lastName,
    required this.role,
    this.isActive = true,
    this.dateJoined,
  });

  /// Get full name
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName'.trim();
    }
    return username;
  }

  /// Check if user is admin
  bool get isAdmin => role == 'admin';

  /// Check if user is owner
  bool get isOwner => role == 'owner';

  /// Factory constructor from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      role: json['role'] as String? ?? 'user',
      isActive: json['is_active'] as bool? ?? true,
      dateJoined: json['date_joined'] != null
          ? DateTime.parse(json['date_joined'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'role': role,
      'is_active': isActive,
      'date_joined': dateJoined?.toIso8601String(),
    };
  }

  /// Copy with method
  User copyWith({
    int? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    bool? isActive,
    DateTime? dateJoined,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      dateJoined: dateJoined ?? this.dateJoined,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        firstName,
        lastName,
        role,
        isActive,
        dateJoined,
      ];
}
