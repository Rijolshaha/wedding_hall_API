import 'package:equatable/equatable.dart';
import 'user.dart';
import 'wedding_hall.dart';

/// Favorite model
class Favorite extends Equatable {
  final int id;
  final User? user;
  final int? userId;
  final WeddingHall? hall;
  final int? hallId;
  final DateTime? createdAt;

  const Favorite({
    required this.id,
    this.user,
    this.userId,
    this.hall,
    this.hallId,
    this.createdAt,
  });

  /// Factory constructor from JSON
  factory Favorite.fromJson(Map<String, dynamic> json) {
    // Handle user field - can be int (ID) or Map (full object)
    User? userObj;
    int? userIdValue;

    if (json['user'] != null) {
      if (json['user'] is Map) {
        userObj = User.fromJson(json['user'] as Map<String, dynamic>);
        userIdValue = userObj.id;
      } else if (json['user'] is int) {
        userIdValue = json['user'] as int;
      }
    } else if (json['user_id'] != null) {
      userIdValue = json['user_id'] as int;
    }

    // Handle hall field - can be int (ID) or Map (full object)
    WeddingHall? hallObj;
    int? hallIdValue;

    if (json['hall'] != null) {
      if (json['hall'] is Map) {
        hallObj = WeddingHall.fromJson(json['hall'] as Map<String, dynamic>);
        hallIdValue = hallObj.id;
      } else if (json['hall'] is int) {
        hallIdValue = json['hall'] as int;
      } else if (json['hall'] is WeddingHall) {
        hallObj = json['hall'] as WeddingHall;
        hallIdValue = hallObj.id;
      }
    } else if (json['hall_id'] != null) {
      hallIdValue = json['hall_id'] as int;
    }

    return Favorite(
      id: (json['id'] as int?) ?? 0,
      user: userObj,
      userId: userIdValue,
      hall: hallObj,
      hallId: hallIdValue,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user?.toJson(),
      'user_id': userId,
      'hall': hall?.toJson(),
      'hall_id': hallId,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Copy with method
  Favorite copyWith({
    int? id,
    User? user,
    int? userId,
    WeddingHall? hall,
    int? hallId,
    DateTime? createdAt,
  }) {
    return Favorite(
      id: id ?? this.id,
      user: user ?? this.user,
      userId: userId ?? this.userId,
      hall: hall ?? this.hall,
      hallId: hallId ?? this.hallId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, user, userId, hall, hallId, createdAt];
}
