import 'package:flutter/foundation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/models/booking.dart';
import '../../../../data/models/models.dart';
import '../../../../data/repositories/bookings_repository.dart';

part 'bookings_state.dart';

class BookingsCubit extends Cubit<BookingsState> {
  BookingsCubit() : super(const BookingsInitial());

  final BookingsRepository _repo = BookingsRepository();
  BookingStatus? _filter;

  Future<void> loadBookings() async {
    emit(const BookingsLoading());
    try {
      debugPrint('📦 Starting to load bookings...'); // Debug
      final res = await _repo.getUserBookings();
      debugPrint('📦 API Response type: ${res.runtimeType}'); // Debug
      debugPrint('📦 API Response keys: ${res.keys}'); // Debug

      // Check if bookings key exists
      if (!res.containsKey('bookings')) {
        debugPrint('❌ Response does not contain bookings key'); // Debug
        debugPrint('📦 Full response: $res'); // Debug
        throw Exception('Invalid API response: missing bookings key');
      }

      final bookingsData = res['bookings'];
      debugPrint('📦 Bookings data type: ${bookingsData.runtimeType}'); // Debug

      // Handle different response formats
      List<Booking> bookings;
      if (bookingsData is List<Booking>) {
        // Already parsed as List<Booking>
        bookings = bookingsData;
      } else if (bookingsData is List) {
        // Parse each item as Booking
        debugPrint(
            '📦 Parsing ${bookingsData.length} bookings from raw list'); // Debug
        bookings = bookingsData.map((item) {
          if (item is Booking) {
            return item;
          } else if (item is Map<String, dynamic>) {
            return Booking.fromJson(item);
          } else {
            throw Exception('Invalid booking item type: ${item.runtimeType}');
          }
        }).toList();
      } else {
        throw Exception(
            'Invalid bookings data type: ${bookingsData.runtimeType}');
      }

      debugPrint('✅ Got ${bookings.length} bookings'); // Debug

      emit(BookingsLoaded(bookings: bookings, filter: _filter));
    } catch (e, stackTrace) {
      debugPrint('❌ Bronlarni yuklashda xato: $e'); // Debug
      debugPrint('Stack trace: $stackTrace'); // Debug

      // Extract user-friendly error message
      String errorMessage = e.toString();
      if (errorMessage.contains('401') ||
          errorMessage.contains('Unauthorized')) {
        errorMessage = 'Tizimga kirish kerak';
      } else if (errorMessage.contains('400')) {
        errorMessage = 'Noto\'g\'ri so\'rov yuborildi';
      } else if (errorMessage.contains('403')) {
        errorMessage = 'Ruxsat yo\'q';
      } else if (errorMessage.contains('404')) {
        errorMessage = 'Ma\'lumot topilmadi';
      } else if (errorMessage.contains('500')) {
        errorMessage = 'Server xatosi';
      } else if (errorMessage.contains('type') &&
          errorMessage.contains('subtype')) {
        errorMessage = 'Ma\'lumotlarni o\'qishda xato';
      } else if (errorMessage.contains('Invalid')) {
        errorMessage = 'Ma\'lumotlarni o\'qishda xato: ${e.toString()}';
      } else {
        errorMessage = 'Bronlarni yuklashda xato';
      }

      emit(BookingsError(message: errorMessage));
    }
  }

  void filterByStatus(BookingStatus? status) {
    _filter = status;
    final cur = state;
    if (cur is BookingsLoaded) {
      emit(BookingsLoaded(bookings: cur.bookings, filter: _filter));
    }
  }

  Future<void> createBooking({
    required int hallId,
    required DateTime eventDate,
    required int guestCount,
    String? notes,
  }) async {
    emit(const BookingsLoading());
    try {
      debugPrint(
          '📤 Creating booking: hall=$hallId, date=$eventDate, guests=$guestCount'); // Debug
      await _repo.createBooking(
        hallId: hallId,
        eventDate: eventDate,
        guestCount: guestCount,
        notes: notes,
      );
      debugPrint('✅ Booking created successfully'); // Debug
      await loadBookings();
    } catch (e, stackTrace) {
      debugPrint('❌ Bron qilishda xato: $e'); // Debug
      debugPrint('Stack trace: $stackTrace'); // Debug
      // Extract user-friendly error message
      String errorMessage = e.toString();
      if (errorMessage.contains('event_date')) {
        errorMessage = 'Bu sana uchun allaqachon bron mavjud';
      } else if (errorMessage.contains('400')) {
        errorMessage = 'Noto\'g\'ri ma\'lumot yuborildi';
      } else if (errorMessage.contains('401')) {
        errorMessage = 'Tizimga kirish kerak';
      } else if (errorMessage.contains('403')) {
        errorMessage = 'Ruxsat yo\'q';
      }
      emit(BookingsError(message: errorMessage));
    }
  }

  Future<void> cancelBooking(int id) async {
    try {
      await _repo.cancelBooking(id);
      await loadBookings();
    } catch (e) {
      final cur = state;
      if (cur is BookingsLoaded) {
        emit(BookingsError(message: e.toString()));
        emit(BookingsLoaded(bookings: cur.bookings, filter: _filter));
      }
    }
  }
}
