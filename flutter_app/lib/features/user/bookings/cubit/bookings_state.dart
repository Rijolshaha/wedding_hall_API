part of 'bookings_cubit.dart';

abstract class BookingsState extends Equatable {
  const BookingsState();
  @override
  List<Object?> get props => [];
}

class BookingsInitial extends BookingsState {
  const BookingsInitial();
}

class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

class BookingsLoaded extends BookingsState {
  final List<Booking> bookings;
  final BookingStatus? filter;
  const BookingsLoaded({required this.bookings, this.filter});

  List<Booking> get filtered => filter == null
      ? bookings
      : bookings.where((b) => b.status == filter!.value).toList();

  @override
  List<Object?> get props => [bookings, filter];
}

class BookingsError extends BookingsState {
  final String message;
  const BookingsError({required this.message});
  @override
  List<Object?> get props => [message];
}
