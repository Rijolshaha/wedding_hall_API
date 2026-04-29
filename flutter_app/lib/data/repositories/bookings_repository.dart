import '../../core/utils/api_exception.dart';
import '../models/booking.dart';
import '../remote/services/bookings_service.dart';

/// Bookings repository
class BookingsRepository {
  final BookingsService _bookingsService = BookingsService();

  /// Create a new booking
  Future<Booking> createBooking({
    required int hallId,
    required DateTime eventDate,
    required int guestCount,
    String? notes,
  }) async {
    try {
      // Validate guest count
      if (guestCount <= 0) {
        throw ApiException.validationError(
            'Mehmonlar soni 0 dan katta bo\'lishi kerak');
      }

      // Validate event date is in the future
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final selectedDate =
          DateTime(eventDate.year, eventDate.month, eventDate.day);

      if (selectedDate.isBefore(today)) {
        throw ApiException.validationError(
            'Tadbir sanasi bugundan keyin bo\'lishi kerak');
      }

      return await _bookingsService.createBooking(
        hallId: hallId,
        eventDate: eventDate,
        guestCount: guestCount,
        notes: notes,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bron qilishda xato: ${e.toString()}');
    }
  }

  /// Get user's bookings
  Future<Map<String, dynamic>> getUserBookings({
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      return await _bookingsService.getUserBookings(
        page: page,
        pageSize: pageSize,
        status: status,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bronlarni olishda xato: ${e.toString()}');
    }
  }

  /// Get booking detail by ID
  Future<Booking> getBookingDetail(int id) async {
    try {
      return await _bookingsService.getBookingDetail(id);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Bron ma\'lumotlarini olishda xato: ${e.toString()}');
    }
  }

  /// Cancel booking
  Future<Booking> cancelBooking(int id) async {
    try {
      return await _bookingsService.cancelBooking(id);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
          message: 'Bronni bekor qilishda xato: ${e.toString()}');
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
      // Validate guest count if provided
      if (guestCount != null && guestCount <= 0) {
        throw ApiException.validationError(
            'Mehmonlar soni 0 dan katta bo\'lishi kerak');
      }

      // Validate event date if provided
      if (eventDate != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final selectedDate =
            DateTime(eventDate.year, eventDate.month, eventDate.day);

        if (selectedDate.isBefore(today)) {
          throw ApiException.validationError(
              'Tadbir sanasi bugundan keyin bo\'lishi kerak');
        }
      }

      return await _bookingsService.updateBooking(
        id: id,
        eventDate: eventDate,
        guestCount: guestCount,
        notes: notes,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bronni yangilashda xato: ${e.toString()}');
    }
  }

  /// Get bookings by status
  Future<List<Booking>> getBookingsByStatus(String status) async {
    try {
      final result = await getUserBookings(status: status);
      return result['bookings'] as List<Booking>;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bronlarni olishda xato: ${e.toString()}');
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
      return await _bookingsService.getOwnerBookings(
        page: page,
        pageSize: pageSize,
        status: status,
        fetchAllPages: fetchAllPages,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bronlarni olishda xato: ${e.toString()}');
    }
  }

  /// Get all bookings for admin scope
  Future<Map<String, dynamic>> getAllBookings({
    int page = 1,
    int pageSize = 20,
    String? status,
    bool fetchAllPages = true,
  }) async {
    try {
      return await _bookingsService.getAllBookings(
        page: page,
        pageSize: pageSize,
        status: status,
        fetchAllPages: fetchAllPages,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bronlarni olishda xato: ${e.toString()}');
    }
  }

  /// Approve booking (owner/admin only)
  Future<Booking> approveBooking(int id) async {
    try {
      return await _bookingsService.approveBooking(id);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Bronni tasdiqlashda xato: ${e.toString()}');
    }
  }
}
