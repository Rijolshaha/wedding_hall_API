import 'package:equatable/equatable.dart';
import '../../core/constants/api_constants.dart';
import 'hall_category.dart';
import 'models.dart';

/// Wedding hall model
class WeddingHall extends Equatable {
  final int id;
  final int ownerId;
  final HallCategory? category;
  final int? categoryId;
  final String name;
  final String? description;
  final int capacity;
  final double pricePerSeat;
  final String address;
  final String? phone;
  final double? latitude;
  final double? longitude;
  final String status; // 'active', 'inactive', 'pending'
  final double avgRating;
  final int totalRatings;
  final String? mainPhoto;
  final String? ownerName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const WeddingHall({
    required this.id,
    required this.ownerId,
    this.category,
    this.categoryId,
    required this.name,
    this.description,
    required this.capacity,
    required this.pricePerSeat,
    required this.address,
    this.phone,
    this.latitude,
    this.longitude,
    this.status = 'active',
    this.avgRating = 0.0,
    this.totalRatings = 0,
    this.mainPhoto,
    this.ownerName,
    this.createdAt,
    this.updatedAt,
  });

  /// Get main photo URL (handle relative paths)
  String? get mainPhotoUrl {
    if (mainPhoto == null || mainPhoto!.isEmpty) return null;

    if (mainPhoto!.startsWith('http')) {
      return mainPhoto;
    }

    // Ensure path starts with /
    final path = mainPhoto!.startsWith('/') ? mainPhoto : '/$mainPhoto';
    return '${ApiConstants.baseUrl}$path';
  }

  /// Check if hall is active
  bool get isActive => status == 'active';

  /// Format price for display
  String get formattedPrice {
    return '${pricePerSeat.toStringAsFixed(0)} so\'m';
  }

  /// Format capacity for display
  String get formattedCapacity {
    return '$capacity kishi';
  }

  /// Factory constructor from JSON
  factory WeddingHall.fromJson(Map<String, dynamic> json) {
    try {
      int parseInt(dynamic value, {int defaultValue = 0}) {
        if (value == null) return defaultValue;
        if (value is int) return value;
        if (value is String) return int.tryParse(value) ?? defaultValue;
        if (value is num) return value.toInt();
        return defaultValue;
      }

      int parseOwnerId(Map<String, dynamic> json) {
        final owner = json['owner'];
        if (owner is int) return owner;
        if (owner is String) return int.tryParse(owner) ?? 0;
        if (owner is Map<String, dynamic>) {
          return parseInt(owner['id']);
        }
        return parseInt(json['owner_id']);
      }

      double? parseNullableDouble(dynamic value) {
        if (value == null) return null;
        if (value is double) return value;
        if (value is int) return value.toDouble();
        if (value is String) return double.tryParse(value);
        if (value is num) return value.toDouble();
        return null;
      }

      // Parse price_per_seat (can be String, int, or double)
      double parsePricePerSeat(dynamic value) {
        if (value == null) return 0.0;
        if (value is int) return value.toDouble();
        if (value is double) return value;
        if (value is String) {
          return double.tryParse(value) ?? 0.0;
        }
        return 0.0;
      }

      return WeddingHall(
        id: parseInt(json['id']),
        ownerId: parseOwnerId(json),
        category: json['category'] != null
            ? (json['category'] is Map
                ? HallCategory.fromJson(json['category'])
                : null)
            : null,
        categoryId: parseInt(json['category_id'], defaultValue: -1) == -1
            ? null
            : parseInt(json['category_id']),
        name: json['name'] as String? ?? '',
        description: json['description'] as String?,
        capacity: parseInt(json['capacity']),
        pricePerSeat: parsePricePerSeat(json['price_per_seat']),
        address: json['address'] as String? ?? '',
        phone: json['phone'] as String?,
        latitude: parseNullableDouble(json['latitude']),
        longitude: parseNullableDouble(json['longitude']),
        status: json['status'] as String? ?? 'active',
        avgRating: (json['avg_rating'] is num)
            ? (json['avg_rating'] as num).toDouble()
            : (json['avg_rating'] is String)
                ? double.tryParse(json['avg_rating']) ?? 0.0
                : 0.0,
        totalRatings: parseInt(json['total_ratings']),
        mainPhoto: json['main_photo'] as String?,
        ownerName: json['owner_name'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : null,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Factory constructor from HallModel (for compatibility with Cubit)
  factory WeddingHall.fromHallModel(HallModel hallModel) {
    return WeddingHall(
      id: hallModel.id,
      ownerId: 0, // Not available in HallModel
      category: null,
      categoryId: null,
      name: hallModel.name,
      description: null,
      capacity: hallModel.capacity,
      pricePerSeat: double.tryParse(hallModel.pricePerSeat) ?? 0.0,
      address: hallModel.address,
      phone: null,
      latitude: null,
      longitude: null,
      status: hallModel.status.value,
      avgRating: hallModel.avgRating,
      totalRatings: hallModel.totalRatings,
      mainPhoto: hallModel
          .mainPhoto, // Use raw mainPhoto, mainPhotoUrl getter will handle URL construction
      ownerName: hallModel.ownerName,
      createdAt: hallModel.createdAt,
      updatedAt: null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner': ownerId,
      'category': category?.toJson(),
      'category_id': categoryId,
      'name': name,
      'description': description,
      'capacity': capacity,
      'price_per_seat': pricePerSeat,
      'address': address,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'avg_rating': avgRating,
      'total_ratings': totalRatings,
      'main_photo': mainPhoto,
      'owner_name': ownerName,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Copy with method
  WeddingHall copyWith({
    int? id,
    int? ownerId,
    HallCategory? category,
    int? categoryId,
    String? name,
    String? description,
    int? capacity,
    double? pricePerSeat,
    String? address,
    String? phone,
    double? latitude,
    double? longitude,
    String? status,
    double? avgRating,
    int? totalRatings,
    String? mainPhoto,
    String? ownerName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeddingHall(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      capacity: capacity ?? this.capacity,
      pricePerSeat: pricePerSeat ?? this.pricePerSeat,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
      avgRating: avgRating ?? this.avgRating,
      totalRatings: totalRatings ?? this.totalRatings,
      mainPhoto: mainPhoto ?? this.mainPhoto,
      ownerName: ownerName ?? this.ownerName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ownerId,
        category,
        categoryId,
        name,
        description,
        capacity,
        pricePerSeat,
        address,
        phone,
        latitude,
        longitude,
        status,
        avgRating,
        totalRatings,
        mainPhoto,
        ownerName,
        createdAt,
        updatedAt,
      ];
}
