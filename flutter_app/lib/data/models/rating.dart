import 'package:equatable/equatable.dart';
import 'user.dart';

/// Rating model
class Rating extends Equatable {
  final int id;
  final User? user;
  final int? userId;
  final int hallId;
  final int score; // 1-5
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Rating({
    required this.id,
    this.user,
    this.userId,
    required this.hallId,
    required this.score,
    this.createdAt,
    this.updatedAt,
  });

  /// Validate score is between 1 and 5
  bool get isValidScore => score >= 1 && score <= 5;

  /// Factory constructor from JSON
  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'] as int,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      userId: json['user_id'] as int?,
      hallId: json['hall'] as int? ?? json['hall_id'] as int,
      score: json['score'] as int,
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
      'hall': hallId,
      'score': score,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Copy with method
  Rating copyWith({
    int? id,
    User? user,
    int? userId,
    int? hallId,
    int? score,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Rating(
      id: id ?? this.id,
      user: user ?? this.user,
      userId: userId ?? this.userId,
      hallId: hallId ?? this.hallId,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, user, userId, hallId, score, createdAt, updatedAt];
}
