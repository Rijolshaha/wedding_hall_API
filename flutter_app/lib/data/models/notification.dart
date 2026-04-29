import 'package:equatable/equatable.dart';

/// Notification model
class AppNotification extends Equatable {
  final int id;
  final int? recipientId;
  final String title;
  final String message;
  final bool isRead;
  final int? relatedBookingId;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    this.recipientId,
    required this.title,
    required this.message,
    this.isRead = false,
    this.relatedBookingId,
    this.createdAt,
  });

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
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int,
      recipientId: (json['recipient'] as int?) ?? (json['recipient_id'] as int?),
      title: json['title'] as String,
      message: json['message'] as String,
      isRead: json['is_read'] as bool? ?? false,
      relatedBookingId: json['related_booking'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipient': recipientId,
      'title': title,
      'message': message,
      'is_read': isRead,
      'related_booking': relatedBookingId,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Copy with method
  AppNotification copyWith({
    int? id,
    int? recipientId,
    String? title,
    String? message,
    bool? isRead,
    int? relatedBookingId,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      recipientId: recipientId ?? this.recipientId,
      title: title ?? this.title,
      message: message ?? this.message,
      isRead: isRead ?? this.isRead,
      relatedBookingId: relatedBookingId ?? this.relatedBookingId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        recipientId,
        title,
        message,
        isRead,
        relatedBookingId,
        createdAt,
      ];
}
