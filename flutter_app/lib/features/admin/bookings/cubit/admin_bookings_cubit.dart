import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/api_exception.dart';
import '../../../../data/repositories/bookings_repository.dart';
import 'admin_bookings_state.dart';

class AdminBookingsCubit extends Cubit<AdminBookingsState> {
  AdminBookingsCubit() : super(AdminBookingsInitial());

  final BookingsRepository _repository = BookingsRepository();
  String? _currentFilter;

  Future<void> loadAllBookings() async {
    emit(AdminBookingsLoading());
    try {
      debugPrint('🌐 Loading all bookings (admin)...');
      final result = await _repository.getAllBookings();

      final bookings = result['bookings'] as List;
      debugPrint('✅ Loaded ${bookings.length} bookings');

      emit(AdminBookingsLoaded(
        bookings: bookings.cast(),
        filter: _currentFilter,
      ));
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminBookingsError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminBookingsError('Bronlarni yuklashda xato: $e'));
    }
  }

  void filterByStatus(String? status) {
    _currentFilter = status;
    final currentState = state;
    if (currentState is AdminBookingsLoaded) {
      emit(AdminBookingsLoaded(
        bookings: currentState.bookings,
        filter: status,
      ));
    }
  }

  Future<void> approveBooking(int bookingId) async {
    emit(AdminBookingOperationLoading());
    try {
      debugPrint('📤 Approving booking ID: $bookingId');
      await _repository.approveBooking(bookingId);
      debugPrint('✅ Booking approved successfully');

      emit(const AdminBookingOperationSuccess('Bron tasdiqlandi'));
      await loadAllBookings();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminBookingOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminBookingOperationError('Bronni tasdiqlashda xato: $e'));
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    emit(AdminBookingOperationLoading());
    try {
      debugPrint('📤 Cancelling booking ID: $bookingId');
      await _repository.cancelBooking(bookingId);
      debugPrint('✅ Booking cancelled successfully');

      emit(const AdminBookingOperationSuccess('Bron rad etildi'));
      await loadAllBookings();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(AdminBookingOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(AdminBookingOperationError('Bronni rad etishda xato: $e'));
    }
  }
}
