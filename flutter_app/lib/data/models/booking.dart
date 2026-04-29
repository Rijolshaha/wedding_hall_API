import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'user.dart';
import 'wedding_hall.dart';

/// Booking model
class Booking extends Equatable {
  final int id;
  final User? user;
  final int? userId;
  final WeddingHall? hall;
  final int? hallId;
  final String? hallName;
  final DateTime eventDate;
  final int guestCount;
  final double totalPrice;
  final String status; // 'pending', 'confirmed', 'cancelled'
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Booking({
    required this.id,
    this.user,
    this.userId,
    this.hall,
    this.hallId,
    this.hallName,
    required this.eventDate,
    required this.guestCount,
    this.totalPrice = 0.0,
    this.status = 'pending',
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  /// Format event date for display (DD.MM.YYYY)
  String get formattedEventDate {
    return '${eventDate.day.toString().padLeft(2, '0')}.${eventDate.month.toString().padLeft(2, '0')}.${eventDate.year}';
  }

  /// Format total price for display
  String get formattedTotalPrice {
    return '${totalPrice.toStringAsFixed(0)} so\'m';
  }

  /// Hall name from nested hall or flat hall_name field.
  String get displayHallName {
    return hall?.name ?? hallName ?? 'To\'yxona';
  }

  /// Get status text in Uzbek
  String get statusText {
    switch (status) {
      case 'pending':
        return 'Kutilmoqda';
      case 'confirmed':
        return 'Tasdiqlangan';
      case 'cancelled':
        return 'Bekor qilingan';
      default:
        return status;
    }
  }

  /// Get status color
  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Check if booking is pending
  bool get isPending => status == 'pending';

  /// Check if booking is confirmed
  bool get isConfirmed => status == 'confirmed';

  /// Check if booking is cancelled
  bool get isCancelled => status == 'cancelled';

  /// Factory constructor from JSON
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: (json['id'] as int?) ?? 0,
      user: json['user'] != null && json['user'] is Map
          ? User.fromJson(json['user'])
          : null,
      userId:
          json['user'] is int ? json['user'] as int : json['user_id'] as int?,
      hall: json['hall'] != null && json['hall'] is Map
          ? WeddingHall.fromJson(json['hall'])
          : null,
      hallId:
          json['hall'] is int ? json['hall'] as int : json['hall_id'] as int?,
      hallName: json['hall_name'] as String?,
      eventDate: DateTime.parse(json['event_date'] as String),
      guestCount: (json['guest_count'] as int?) ?? 0,
      totalPrice: json['total_price'] != null
          ? (json['total_price'] is String
              ? double.tryParse(json['total_price'] as String) ?? 0.0
              : (json['total_price'] is int
                  ? (json['total_price'] as int).toDouble()
                  : (json['total_price'] as num).toDouble()))
          : 0.0,
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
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
      'hall': hall?.toJson(),
      'hall_id': hallId,
      'hall_name': hallName,
      'event_date':
          '${eventDate.year}-${eventDate.month.toString().padLeft(2, '0')}-${eventDate.day.toString().padLeft(2, '0')}',
      'guest_count': guestCount,
      'total_price': totalPrice,
      'status': status,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Copy with method
  Booking copyWith({
    int? id,
    User? user,
    int? userId,
    WeddingHall? hall,
    int? hallId,
    String? hallName,
    DateTime? eventDate,
    int? guestCount,
    double? totalPrice,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      user: user ?? this.user,
      userId: userId ?? this.userId,
      hall: hall ?? this.hall,
      hallId: hallId ?? this.hallId,
      hallName: hallName ?? this.hallName,
      eventDate: eventDate ?? this.eventDate,
      guestCount: guestCount ?? this.guestCount,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        userId,
        hall,
        hallId,
        hallName,
        eventDate,
        guestCount,
        totalPrice,
        status,
        notes,
        createdAt,
        updatedAt,
      ];
}
