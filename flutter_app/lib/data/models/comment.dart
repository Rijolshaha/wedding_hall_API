import 'package:equatable/equatable.dart';
import 'user.dart';

/// Comment model
class Comment extends Equatable {
  final int id;
  final User? user;
  final int? userId;
  final int hallId;
  final int? parentId;
  final String text;
  final bool isApproved;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Comment({
    required this.id,
    this.user,
    this.userId,
    required this.hallId,
    this.parentId,
    required this.text,
    this.isApproved = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Check if this is a reply to another comment
  bool get isReply => parentId != null;

  /// Format created date for display
  String get formattedDate {
    if (createdAt == null) return '';

    final now = DateTime.now();
    final difference = now.difference(createdAt!);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years yil oldin';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months oy oldin';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} kun oldin';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} soat oldin';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} daqiqa oldin';
    } else {
      return 'Hozirgina';
    }
  }

  /// Factory constructor from JSON
  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as int,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      userId: json['user_id'] as int?,
      hallId: json['hall'] as int? ?? json['hall_id'] as int,
      parentId: json['parent'] as int?,
      text: json['text'] as String,
      isApproved: json['is_approved'] as bool? ?? false,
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
      'parent': parentId,
      'text': text,
      'is_approved': isApproved,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Copy with method
  Comment copyWith({
    int? id,
    User? user,
    int? userId,
    int? hallId,
    int? parentId,
    String? text,
    bool? isApproved,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Comment(
      id: id ?? this.id,
      user: user ?? this.user,
      userId: userId ?? this.userId,
      hallId: hallId ?? this.hallId,
      parentId: parentId ?? this.parentId,
      text: text ?? this.text,
      isApproved: isApproved ?? this.isApproved,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        userId,
        hallId,
        parentId,
        text,
        isApproved,
        createdAt,
        updatedAt,
      ];
}
