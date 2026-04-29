import 'package:equatable/equatable.dart';
import '../../../data/models/booking.dart';

abstract class OwnerBookingsState extends Equatable {
  const OwnerBookingsState();

  @override
  List<Object?> get props => [];
}

class OwnerBookingsInitial extends OwnerBookingsState {}

class OwnerBookingsLoading extends OwnerBookingsState {}

class OwnerBookingsLoaded extends OwnerBookingsState {
  final List<Booking> bookings;
  final String? filter; // 'pending', 'confirmed', 'cancelled', null = all

  const OwnerBookingsLoaded({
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

class OwnerBookingsError extends OwnerBookingsState {
  final String message;

  const OwnerBookingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class OwnerBookingOperationLoading extends OwnerBookingsState {}

class OwnerBookingOperationSuccess extends OwnerBookingsState {
  final String message;

  const OwnerBookingOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class OwnerBookingOperationError extends OwnerBookingsState {
  final String message;

  const OwnerBookingOperationError(this.message);

  @override
  List<Object?> get props => [message];
}
