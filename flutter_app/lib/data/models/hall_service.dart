import 'package:equatable/equatable.dart';

/// Hall service model
class HallService extends Equatable {
  final int id;
  final int hallId;
  final String name;
  final String? description;
  final double price;
  final bool isIncluded;

  const HallService({
    required this.id,
    required this.hallId,
    required this.name,
    this.description,
    this.price = 0.0,
    this.isIncluded = false,
  });

  /// Format price for display
  String get formattedPrice {
    if (isIncluded) {
      return 'Narxga kiritilgan';
    }
    return '${price.toStringAsFixed(0)} so\'m';
  }

  /// Factory constructor from JSON
  factory HallService.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value, {int defaultValue = 0}) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? defaultValue;
      if (value is num) return value.toInt();
      return defaultValue;
    }

    return HallService(
      id: parseInt(json['id']),
      hallId: parseInt(json['hall'] ?? json['hall_id']),
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : (json['price'] as num?)?.toDouble() ?? 0.0,
      isIncluded: json['is_included'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hall': hallId,
      'name': name,
      'description': description,
      'price': price,
      'is_included': isIncluded,
    };
  }

  /// Copy with method
  HallService copyWith({
    int? id,
    int? hallId,
    String? name,
    String? description,
    double? price,
    bool? isIncluded,
  }) {
    return HallService(
      id: id ?? this.id,
      hallId: hallId ?? this.hallId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      isIncluded: isIncluded ?? this.isIncluded,
    );
  }

  @override
  List<Object?> get props => [id, hallId, name, description, price, isIncluded];
}
