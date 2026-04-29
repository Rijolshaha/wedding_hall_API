import 'package:equatable/equatable.dart';

/// Availability model
class Availability extends Equatable {
  final int id;
  final int hallId;
  final DateTime date;
  final bool isAvailable;
  final String? note;

  const Availability({
    required this.id,
    required this.hallId,
    required this.date,
    this.isAvailable = true,
    this.note,
  });

  /// Format date for display (DD.MM.YYYY)
  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  /// Get status text
  String get statusText => isAvailable ? 'Bo\'sh' : 'Band';

  /// Factory constructor from JSON
  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      id: json['id'] as int,
      hallId: json['hall'] as int? ?? json['hall_id'] as int,
      date: DateTime.parse(json['date'] as String),
      isAvailable: json['is_available'] as bool? ?? true,
      note: json['note'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hall': hallId,
      'date':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'is_available': isAvailable,
      'note': note,
    };
  }

  /// Copy with method
  Availability copyWith({
    int? id,
    int? hallId,
    DateTime? date,
    bool? isAvailable,
    String? note,
  }) {
    return Availability(
      id: id ?? this.id,
      hallId: hallId ?? this.hallId,
      date: date ?? this.date,
      isAvailable: isAvailable ?? this.isAvailable,
      note: note ?? this.note,
    );
  }

  @override
  List<Object?> get props => [id, hallId, date, isAvailable, note];
}
