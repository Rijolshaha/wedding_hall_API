import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/api_exception.dart';
import '../../models/booking.dart';
import '../dio_client.dart';

/// Bookings service for booking operations
class BookingsService {
  final Dio _dio = DioClient.instance;

  Future<Map<String, dynamic>> _getBookings({
    int page = 1,
    int pageSize = 20,
    String? status,
    bool fetchAllPages = false,
  }) async {
    final all = <Booking>[];
    int currentPage = page;
    String? nextUrl;
    int totalCount = 0;
    dynamic previous;

    do {
      final queryParams = <String, dynamic>{
        'page': currentPage,
        'page_size': pageSize,
        if (status != null && status.isNotEmpty) 'status': status,
      };

      final response = await _dio.get(
        nextUrl ?? ApiConstants.bookings,
        queryParameters: nextUrl == null ? queryParams : null,
      );

      if (response.statusCode != 200) {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }

      final data = response.data as Map<String, dynamic>;
      final List<dynamic> results = data['results'] ?? [];
      all.addAll(results.map((json) => Booking.fromJson(json)).toList());

      totalCount = data['count'] ?? all.length;
      nextUrl = fetchAllPages ? data['next'] as String? : null;
      previous = data['previous'];
      currentPage++;
    } while (nextUrl != null);

    return {
      'bookings': all,
      'count': totalCount,
      'next': nextUrl,
      'previous': previous,
    };
  }

  /// Create a new booking
  Future<Booking> createBooking({
    required int hallId,
    required DateTime eventDate,
    required int guestCount,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.bookings,
        data: {
          'hall': hallId,
          'event_date':
              '${eventDate.year}-${eventDate.month.toString().padLeft(2, '0')}-${eventDate.day.toString().padLeft(2, '0')}',
          'guest_count': guestCount,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Booking.fromJson(response.data);
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get user's bookings
  Future<Map<String, dynamic>> getUserBookings({
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      return await _getBookings(
        page: page,
        pageSize: pageSize,
        status: status,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get booking detail by ID
  Future<Booking> getBookingDetail(int id) async {
    try {
      final response = await _dio.get(ApiConstants.bookingDetail(id));

      if (response.statusCode == 200) {
        return Booking.fromJson(response.data);
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Cancel booking
  Future<Booking> cancelBooking(int id) async {
    try {
      // Backend cancellation is implemented as a custom action endpoint.
      final response = await _dio.post(
        '${ApiConstants.bookingDetail(id)}cancel/',
      );

      if (response.statusCode == 200) {
        return Booking.fromJson(response.data);
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Update booking
  Future<Booking> updateBooking({
    required int id,
    DateTime? eventDate,
    int? guestCount,
    String? notes,
  }) async {
    try {
      final response = await _dio.patch(
        ApiConstants.bookingDetail(id),
        data: {
          if (eventDate != null)
            'event_date':
                '${eventDate.year}-${eventDate.month.toString().padLeft(2, '0')}-${eventDate.day.toString().padLeft(2, '0')}',
          if (guestCount != null) 'guest_count': guestCount,
          if (notes != null) 'notes': notes,
        },
      );

      if (response.statusCode == 200) {
        return Booking.fromJson(response.data);
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get owner's bookings (for halls owned by the user)
  Future<Map<String, dynamic>> getOwnerBookings({
    int page = 1,
    int pageSize = 20,
    String? status,
    bool fetchAllPages = true,
  }) async {
    try {
      return await _getBookings(
        page: page,
        pageSize: pageSize,
        status: status,
        fetchAllPages: fetchAllPages,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Get all bookings for admin (backend permission decides full scope)
  Future<Map<String, dynamic>> getAllBookings({
    int page = 1,
    int pageSize = 20,
    String? status,
    bool fetchAllPages = true,
  }) async {
    try {
      return await _getBookings(
        page: page,
        pageSize: pageSize,
        status: status,
        fetchAllPages: fetchAllPages,
      );
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

  /// Approve booking (owner/admin only)
  Future<Booking> approveBooking(int id) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.bookingDetail(id)}approve/',
      );

      if (response.statusCode == 200) {
        return Booking.fromJson(response.data);
      } else {
        throw ApiException.fromResponse(response.statusCode, response.data);
      }
    } on DioException catch (e) {
      if (e.error is ApiException) {
        rethrow;
      }
      throw ApiException.fromResponse(e.response?.statusCode, e.response?.data);
    }
  }

}
