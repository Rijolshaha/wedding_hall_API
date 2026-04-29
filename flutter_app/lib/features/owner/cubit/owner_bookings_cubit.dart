import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/repositories/bookings_repository.dart';
import 'owner_bookings_state.dart';

class OwnerBookingsCubit extends Cubit<OwnerBookingsState> {
  OwnerBookingsCubit() : super(OwnerBookingsInitial());

  final BookingsRepository _repository = BookingsRepository();
  String? _currentFilter;

  Future<void> loadOwnerBookings() async {
    emit(OwnerBookingsLoading());
    try {
      debugPrint('🌐 Loading owner bookings...');
      final result = await _repository.getOwnerBookings(status: _currentFilter);
      final bookings = result['bookings'] as List;
      debugPrint('✅ Loaded ${bookings.length} owner bookings');

      emit(OwnerBookingsLoaded(
        bookings: bookings.cast(),
        filter: _currentFilter,
      ));
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerBookingsError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerBookingsError('Bronlarni yuklashda xato: $e'));
    }
  }

  void filterByStatus(String? status) {
    _currentFilter = status;
    final currentState = state;
    if (currentState is OwnerBookingsLoaded) {
      emit(OwnerBookingsLoaded(
        bookings: currentState.bookings,
        filter: status,
      ));
    }
  }

  Future<void> approveBooking(int bookingId) async {
    emit(OwnerBookingOperationLoading());
    try {
      debugPrint('📤 Approving booking ID: $bookingId');
      await _repository.approveBooking(bookingId);
      debugPrint('✅ Booking approved successfully');

      emit(const OwnerBookingOperationSuccess('Bron tasdiqlandi'));
      await loadOwnerBookings();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerBookingOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerBookingOperationError('Bronni tasdiqlashda xato: $e'));
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    emit(OwnerBookingOperationLoading());
    try {
      debugPrint('📤 Cancelling booking ID: $bookingId');
      await _repository.cancelBooking(bookingId);
      debugPrint('✅ Booking cancelled successfully');

      emit(const OwnerBookingOperationSuccess('Bron rad etildi'));
      await loadOwnerBookings();
    } on ApiException catch (e) {
      debugPrint('❌ API Exception: ${e.message}');
      emit(OwnerBookingOperationError(e.message));
    } catch (e) {
      debugPrint('❌ Exception: $e');
      emit(OwnerBookingOperationError('Bronni rad etishda xato: $e'));
    }
  }
}
