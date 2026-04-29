import 'package:equatable/equatable.dart';
import '../../core/constants/api_constants.dart';

/// Hall photo model
class HallPhoto extends Equatable {
  final int id;
  final int hallId;
  final String image;
  final bool isMain;
  final String? caption;
  final DateTime? uploadedAt;

  const HallPhoto({
    required this.id,
    required this.hallId,
    required this.image,
    this.isMain = false,
    this.caption,
    this.uploadedAt,
  });

  /// Get image URL (handle relative paths)
  String get imageUrl {
    if (image.startsWith('http')) return image;
    final path = image.startsWith('/') ? image : '/$image';
    return '${ApiConstants.baseUrl}$path';
  }

  /// Factory constructor from JSON
  factory HallPhoto.fromJson(Map<String, dynamic> json) {
    return HallPhoto(
      id: json['id'] as int,
      hallId: json['hall'] as int? ?? json['hall_id'] as int? ?? 0,
      image: json['image'] as String,
      isMain: json['is_main'] as bool? ?? false,
      caption: json['caption'] as String?,
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hall': hallId,
      'image': image,
      'is_main': isMain,
      'caption': caption,
      'uploaded_at': uploadedAt?.toIso8601String(),
    };
  }

  /// Copy with method
  HallPhoto copyWith({
    int? id,
    int? hallId,
    String? image,
    bool? isMain,
    String? caption,
    DateTime? uploadedAt,
  }) {
    return HallPhoto(
      id: id ?? this.id,
      hallId: hallId ?? this.hallId,
      image: image ?? this.image,
      isMain: isMain ?? this.isMain,
      caption: caption ?? this.caption,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  @override
  List<Object?> get props => [id, hallId, image, isMain, caption, uploadedAt];
}
