// ─────────────────────────────────────────────
//  Data Models — Farg'ona To'yxonalar
//  Matches: Farg'ona Wedding Hall API (OpenAPI 3.0)
// ─────────────────────────────────────────────
import '../../core/constants/api_constants.dart';

// ── Hall Status ───────────────────────────────
enum HallStatus { active, inactive, pending }

extension HallStatusX on HallStatus {
  String get value {
    switch (this) {
      case HallStatus.active:
        return 'active';
      case HallStatus.inactive:
        return 'inactive';
      case HallStatus.pending:
        return 'pending';
    }
  }

  static HallStatus fromString(String s) {
    switch (s) {
      case 'inactive':
        return HallStatus.inactive;
      case 'pending':
        return HallStatus.pending;
      default:
        return HallStatus.active;
    }
  }

  bool get isActive => this == HallStatus.active;
}

// ── Booking Status ────────────────────────────
enum BookingStatus { pending, confirmed, cancelled }

extension BookingStatusX on BookingStatus {
  String get value {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.confirmed:
        return 'confirmed';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }

  static BookingStatus fromString(String s) {
    switch (s) {
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }
}

// ── Role Enum ─────────────────────────────────
enum UserRole { user, owner, admin }

extension UserRoleX on UserRole {
  String get value {
    switch (this) {
      case UserRole.user:
        return 'user';
      case UserRole.owner:
        return 'owner';
      case UserRole.admin:
        return 'admin';
    }
  }

  static UserRole fromString(String s) {
    switch (s) {
      case 'owner':
        return UserRole.owner;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.user;
    }
  }
}

// ── Pagination (DRF format) ───────────────────
// API returns: {count, next, previous, results:[...]}
class PaginatedResponse<T> {
  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  const PaginatedResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });
}

// ── Hall Category ─────────────────────────────
class HallCategoryModel {
  final int id;
  final String name;
  final String? icon;

  const HallCategoryModel({required this.id, required this.name, this.icon});

  factory HallCategoryModel.fromJson(Map<String, dynamic> j) =>
      HallCategoryModel(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String,
        icon: j['icon'] as String?,
      );
}

// ── Hall Photo ────────────────────────────────
class HallPhotoModel {
  final int id;
  final String image;
  final bool isMain;
  final String? caption;
  final DateTime uploadedAt;

  const HallPhotoModel({
    required this.id,
    required this.image,
    required this.isMain,
    this.caption,
    required this.uploadedAt,
  });

  factory HallPhotoModel.fromJson(Map<String, dynamic> j) => HallPhotoModel(
        id: (j['id'] as num).toInt(),
        image: j['image'] as String,
        isMain: j['is_main'] as bool? ?? false,
        caption: j['caption'] as String?,
        uploadedAt: DateTime.parse(j['uploaded_at'] as String),
      );
}

// ── Hall Service ──────────────────────────────
class HallServiceModel {
  final int id;
  final String name;
  final String? description;
  final String? price;
  final bool isIncluded;

  const HallServiceModel({
    required this.id,
    required this.name,
    this.description,
    this.price,
    required this.isIncluded,
  });

  factory HallServiceModel.fromJson(Map<String, dynamic> j) => HallServiceModel(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String,
        description: j['description'] as String?,
        price: j['price'] as String?,
        isIncluded: j['is_included'] as bool? ?? false,
      );
}

// ── Hall List Model (qisqacha) ────────────────
class HallModel {
  final int id;
  final String name;
  final String categoryName;
  final int capacity;
  final String pricePerSeat; // decimal string e.g. "25000.00"
  final String address;
  final HallStatus status;
  final double avgRating;
  final int totalRatings;
  final String mainPhoto;
  final String ownerName;
  final DateTime createdAt;
  // client-side
  bool isFavorite;
  int? favoriteId; // ID from Favorite model (needed for delete)

  HallModel({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.capacity,
    required this.pricePerSeat,
    required this.address,
    required this.status,
    this.avgRating = 0.0,
    this.totalRatings = 0,
    required this.mainPhoto,
    required this.ownerName,
    required this.createdAt,
    this.isFavorite = false,
    this.favoriteId,
  });

  /// Get main photo URL (handle relative paths)
  String get mainPhotoUrl {
    if (mainPhoto.isEmpty) return '';

    if (mainPhoto.startsWith('http')) {
      return mainPhoto;
    }

    // Ensure path starts with /
    final path = mainPhoto.startsWith('/') ? mainPhoto : '/$mainPhoto';
    return '${ApiConstants.baseUrl}$path';
  }

  factory HallModel.fromJson(Map<String, dynamic> j) => HallModel(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String,
        categoryName: j['category_name'] as String? ?? '',
        capacity: (j['capacity'] as num).toInt(),
        pricePerSeat: j['price_per_seat'] as String? ?? '0',
        address: j['address'] as String,
        status: HallStatusX.fromString(j['status'] as String? ?? 'active'),
        avgRating: (j['avg_rating'] as num?)?.toDouble() ?? 0.0,
        totalRatings: (j['total_ratings'] as num?)?.toInt() ?? 0,
        mainPhoto: j['main_photo'] as String? ?? '',
        ownerName: j['owner_name'] as String? ?? '',
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  HallModel copyWith({bool? isFavorite, int? favoriteId}) => HallModel(
        id: id,
        name: name,
        categoryName: categoryName,
        capacity: capacity,
        pricePerSeat: pricePerSeat,
        address: address,
        status: status,
        avgRating: avgRating,
        totalRatings: totalRatings,
        mainPhoto: mainPhoto,
        ownerName: ownerName,
        createdAt: createdAt,
        isFavorite: isFavorite ?? this.isFavorite,
        favoriteId: favoriteId ?? this.favoriteId,
      );

  /// Display price: "25 000 so'm" per seat
  int get priceInt => (double.tryParse(pricePerSeat) ?? 0).toInt();
}

// ── Hall Detail Model ─────────────────────────
class HallDetailModel {
  final int id;
  final String name;
  final String description;
  final HallCategoryModel? category;
  final int capacity;
  final String pricePerSeat;
  final String address;
  final String? phone;
  final double? latitude;
  final double? longitude;
  final HallStatus status;
  final double avgRating;
  final int totalRatings;
  final List<HallPhotoModel> photos;
  final List<HallServiceModel> services;
  final DateTime createdAt;

  const HallDetailModel({
    required this.id,
    required this.name,
    required this.description,
    this.category,
    required this.capacity,
    required this.pricePerSeat,
    required this.address,
    this.phone,
    this.latitude,
    this.longitude,
    required this.status,
    this.avgRating = 0.0,
    this.totalRatings = 0,
    this.photos = const [],
    this.services = const [],
    required this.createdAt,
  });

  factory HallDetailModel.fromJson(Map<String, dynamic> j) => HallDetailModel(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String,
        description: j['description'] as String? ?? '',
        category: j['category'] != null
            ? HallCategoryModel.fromJson(j['category'] as Map<String, dynamic>)
            : null,
        capacity: (j['capacity'] as num).toInt(),
        pricePerSeat: j['price_per_seat'] as String? ?? '0',
        address: j['address'] as String,
        phone: j['phone'] as String?,
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
        status: HallStatusX.fromString(j['status'] as String? ?? 'active'),
        avgRating: (j['avg_rating'] as num?)?.toDouble() ?? 0.0,
        totalRatings: (j['total_ratings'] as num?)?.toInt() ?? 0,
        photos: (j['photos'] as List<dynamic>? ?? [])
            .map((e) => HallPhotoModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        services: (j['services'] as List<dynamic>? ?? [])
            .map((e) => HallServiceModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  int get priceInt => (double.tryParse(pricePerSeat) ?? 0).toInt();
}

// ── Booking Model ─────────────────────────────
class BookingModel {
  final int id;
  final int user;
  final String userName;
  final int hall;
  final String hallName;
  final DateTime eventDate;
  final int guestCount;
  final String totalPrice; // decimal string
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BookingModel({
    required this.id,
    required this.user,
    required this.userName,
    required this.hall,
    required this.hallName,
    required this.eventDate,
    required this.guestCount,
    required this.totalPrice,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> j) => BookingModel(
        id: (j['id'] as num).toInt(),
        user: (j['user'] as num).toInt(),
        userName: j['user_name'] as String? ?? '',
        hall: (j['hall'] as num).toInt(),
        hallName: j['hall_name'] as String? ?? '',
        eventDate: DateTime.parse(j['event_date'] as String),
        guestCount: (j['guest_count'] as num).toInt(),
        totalPrice: j['total_price'] as String? ?? '0',
        status: BookingStatusX.fromString(j['status'] as String? ?? 'pending'),
        notes: j['notes'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  BookingModel copyWith({BookingStatus? status}) => BookingModel(
        id: id,
        user: user,
        userName: userName,
        hall: hall,
        hallName: hallName,
        eventDate: eventDate,
        guestCount: guestCount,
        totalPrice: totalPrice,
        status: status ?? this.status,
        notes: notes,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  int get totalPriceInt => (double.tryParse(totalPrice) ?? 0).toInt();
}

// ── Favorite Model ────────────────────────────
class FavoriteModel {
  final int id;
  final int user;
  final int hall;
  final String hallName;
  final DateTime createdAt;

  const FavoriteModel({
    required this.id,
    required this.user,
    required this.hall,
    required this.hallName,
    required this.createdAt,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> j) => FavoriteModel(
        id: (j['id'] as num).toInt(),
        user: (j['user'] as num).toInt(),
        hall: (j['hall'] as num).toInt(),
        hallName: j['hall_name'] as String? ?? '',
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ── Rating Model ──────────────────────────────
class RatingModel {
  final int id;
  final int user;
  final String userName;
  final int hall;
  final int score; // 1-5
  final DateTime createdAt;
  final DateTime updatedAt;

  const RatingModel({
    required this.id,
    required this.user,
    required this.userName,
    required this.hall,
    required this.score,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> j) => RatingModel(
        id: (j['id'] as num).toInt(),
        user: (j['user'] as num).toInt(),
        userName: j['user_name'] as String? ?? '',
        hall: (j['hall'] as num).toInt(),
        score: (j['score'] as num).toInt(),
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );
}

// ── Comment Model ─────────────────────────────
class CommentModel {
  final int id;
  final int user;
  final String userName;
  final int hall;
  final int? parent;
  final String text;
  final bool isApproved;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    required this.user,
    required this.userName,
    required this.hall,
    this.parent,
    required this.text,
    required this.isApproved,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> j) => CommentModel(
        id: (j['id'] as num).toInt(),
        user: (j['user'] as num).toInt(),
        userName: j['user_name'] as String? ?? '',
        hall: (j['hall'] as num).toInt(),
        parent: j['parent'] != null ? (j['parent'] as num).toInt() : null,
        text: j['text'] as String,
        isApproved: j['is_approved'] as bool? ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ── Notification Model ────────────────────────
class NotificationModel {
  final int id;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) =>
      NotificationModel(
        id: (j['id'] as num).toInt(),
        title: j['title'] as String,
        message: j['message'] as String,
        isRead: j['is_read'] as bool? ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

// ── Profile Model ─────────────────────────────
class ProfileModel {
  final int id;
  final String username;
  final String email;
  final String fullName;
  final String? phone;
  final String? avatar;
  final String? address;
  final String? bio;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileModel({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    this.phone,
    this.avatar,
    this.address,
    this.bio,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> j) => ProfileModel(
        id: (j['id'] as num).toInt(),
        username: j['username'] as String,
        email: j['email'] as String? ?? '',
        fullName: j['full_name'] as String? ?? '',
        phone: j['phone'] as String?,
        avatar: j['avatar'] as String?,
        address: j['address'] as String?,
        bio: j['bio'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );
}

// ── User Model ────────────────────────────────
class UserModel {
  final int id;
  final String username;
  final String? email;
  final String firstName;
  final String lastName;
  final UserRole role;
  final DateTime dateJoined;
  final ProfileModel? profile;

  const UserModel({
    required this.id,
    required this.username,
    this.email,
    this.firstName = '',
    this.lastName = '',
    required this.role,
    required this.dateJoined,
    this.profile,
  });

  String get fullName {
    final n = '$firstName $lastName'.trim();
    return n.isNotEmpty ? n : username;
  }

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: (j['id'] as num).toInt(),
        username: j['username'] as String,
        email: j['email'] as String?,
        firstName: j['first_name'] as String? ?? '',
        lastName: j['last_name'] as String? ?? '',
        role: UserRoleX.fromString(j['role'] as String? ?? 'user'),
        dateJoined: DateTime.parse(j['date_joined'] as String),
        profile: j['profile'] != null
            ? ProfileModel.fromJson(j['profile'] as Map<String, dynamic>)
            : null,
      );
}

// ── Auth Response ─────────────────────────────
// POST /api/token/ → {access, refresh}
class TokenResponse {
  final String access;
  final String refresh;

  const TokenResponse({required this.access, required this.refresh});

  factory TokenResponse.fromJson(Map<String, dynamic> j) => TokenResponse(
        access: j['access'] as String,
        refresh: j['refresh'] as String,
      );
}

// ── Hall Filter Params ────────────────────────
class HallFilterParams {
  final String? search;
  final String? address;
  final int? category;
  final int? minCapacity;
  final int? maxCapacity;
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final String? status;
  final String? ordering;
  final int page;

  const HallFilterParams({
    this.search,
    this.address,
    this.category,
    this.minCapacity,
    this.maxCapacity,
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.status,
    this.ordering,
    this.page = 1,
  });

  Map<String, dynamic> toQueryParams() {
    final map = <String, dynamic>{};
    if (search != null && search!.isNotEmpty) map['search'] = search;
    if (address != null) map['address'] = address;
    if (category != null) map['category'] = category;
    if (minCapacity != null) map['min_capacity'] = minCapacity;
    if (maxCapacity != null) map['max_capacity'] = maxCapacity;
    if (minPrice != null) map['min_price'] = minPrice;
    if (maxPrice != null) map['max_price'] = maxPrice;
    if (minRating != null) map['min_rating'] = minRating;
    if (status != null) map['status'] = status;
    if (ordering != null) map['ordering'] = ordering;
    map['page'] = page;
    return map;
  }
}
