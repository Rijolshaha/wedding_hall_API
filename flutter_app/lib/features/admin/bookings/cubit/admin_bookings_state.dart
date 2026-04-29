import 'package:equatable/equatable.dart';
import '../../../../data/models/booking.dart';

abstract class AdminBookingsState extends Equatable {
  const AdminBookingsState();

  @override
  List<Object?> get props => [];
}

class AdminBookingsInitial extends AdminBookingsState {}

class AdminBookingsLoading extends AdminBookingsState {}

class AdminBookingsLoaded extends AdminBookingsState {
  final List<Booking> bookings;
  final String? filter;

  const AdminBookingsLoaded({
    required this.bookings,
    this.filter,
  });

  List<Booking> get filteredBookings {
    if (filter == null) return bookings;
    return bookings.where((b) => b.status == filter).toList();
  }

  @override
  List<Object?> get props => [bookings, filter];
}

class AdminBookingsError extends AdminBookingsState {
  final String message;

  const AdminBookingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminBookingOperationLoading extends AdminBookingsState {}

class AdminBookingOperationSuccess extends AdminBookingsState {
  final String message;

  const AdminBookingOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminBookingOperationError extends AdminBookingsState {
  final String message;

  const AdminBookingOperationError(this.message);

  @override
  List<Object?> get props => [message];
}
