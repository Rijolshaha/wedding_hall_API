import 'package:equatable/equatable.dart';
import '../../core/constants/api_constants.dart';
import 'user.dart';

/// User profile model
class UserProfile extends Equatable {
  final int id;
  final User? user;
  final int? userId;
  final String? phone;
  final String? avatar;
  final String? address;
  final String? bio;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.id,
    this.user,
    this.userId,
    this.phone,
    this.avatar,
    this.address,
    this.bio,
    this.createdAt,
    this.updatedAt,
  });

  /// Get avatar URL (handle relative paths)
  String? get avatarUrl {
    if (avatar == null || avatar!.isEmpty) return null;
    if (avatar!.startsWith('http')) return avatar;
    return '${ApiConstants.baseUrl}$avatar';
  }

  /// Factory constructor from JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      userId: json['user_id'] as int?,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      address: json['address'] as String?,
      bio: json['bio'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user?.toJson(),
      'user_id': userId,
      'phone': phone,
      'avatar': avatar,
      'address': address,
      'bio': bio,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Copy with method
  UserProfile copyWith({
    int? id,
    User? user,
    int? userId,
    String? phone,
    String? avatar,
    String? address,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      user: user ?? this.user,
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      address: address ?? this.address,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        userId,
        phone,
        avatar,
        address,
        bio,
        createdAt,
        updatedAt,
      ];
}
