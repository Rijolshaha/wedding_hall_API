import 'package:equatable/equatable.dart';

/// Hall category model
class HallCategory extends Equatable {
  final int id;
  final String name;
  final String? icon;
  final DateTime? createdAt;

  const HallCategory({
    required this.id,
    required this.name,
    this.icon,
    this.createdAt,
  });

  /// Factory constructor from JSON
  factory HallCategory.fromJson(Map<String, dynamic> json) {
    return HallCategory(
      id: json['id'] as int,
      name: json['name'] as String,
      icon: json['icon'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Copy with method
  HallCategory copyWith({
    int? id,
    String? name,
    String? icon,
    DateTime? createdAt,
  }) {
    return HallCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, icon, createdAt];
}
