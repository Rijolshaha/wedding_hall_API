import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/repositories/bookings_repository.dart';
import '../../../data/models/booking.dart';

/// Bookings State
abstract class BookingsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BookingsInitial extends BookingsState {}

class BookingsLoading extends BookingsState {}

class BookingsLoaded extends BookingsState {
  final List<Booking> bookings;
  final String? filterStatus;

  BookingsLoaded({required this.bookings, this.filterStatus});

  @override
  List<Object?> get props => [bookings, filterStatus];
}

class BookingCreating extends BookingsState {}

class BookingCreated extends BookingsState {
  final Booking booking;

  BookingCreated({required this.booking});

  @override
  List<Object?> get props => [booking];
}

class BookingsError extends BookingsState {
  final String message;

  BookingsError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Bookings Cubit
class BookingsCubit extends Cubit<BookingsState> {
  final BookingsRepository _repository = BookingsRepository();

  BookingsCubit() : super(BookingsInitial());

  Future<void> loadBookings({String? status}) async {
    emit(BookingsLoading());
    try {
      final result = await _repository.getUserBookings(status: status);
      final bookings = result['bookings'] as List<Booking>;
      emit(BookingsLoaded(bookings: bookings, filterStatus: status));
    } on ApiException catch (e) {
      emit(BookingsError(message: e.message));
    } catch (e) {
      emit(BookingsError(message: 'Xato: ${e.toString()}'));
    }
  }

  Future<void> createBooking({
    required int hallId,
    required DateTime eventDate,
    required int guestCount,
    String? notes,
  }) async {
    emit(BookingCreating());
    try {
      final booking = await _repository.createBooking(
        hallId: hallId,
        eventDate: eventDate,
        guestCount: guestCount,
        notes: notes,
      );
      emit(BookingCreated(booking: booking));
    } on ApiException catch (e) {
      emit(BookingsError(message: e.message));
    } catch (e) {
      emit(BookingsError(message: 'Xato: ${e.toString()}'));
    }
  }

  Future<void> cancelBooking(int id) async {
    try {
      await _repository.cancelBooking(id);
      await loadBookings();
    } on ApiException catch (e) {
      emit(BookingsError(message: e.message));
    }
  }
}
