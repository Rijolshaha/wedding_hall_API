import 'package:equatable/equatable.dart';
import '../../../data/models/wedding_hall.dart';

abstract class OwnerHallsState extends Equatable {
  const OwnerHallsState();

  @override
  List<Object?> get props => [];
}

class OwnerHallsInitial extends OwnerHallsState {}

class OwnerHallsLoading extends OwnerHallsState {}

class OwnerHallsLoaded extends OwnerHallsState {
  final List<WeddingHall> halls;

  const OwnerHallsLoaded(this.halls);

  @override
  List<Object?> get props => [halls];
}

class OwnerHallsError extends OwnerHallsState {
  final String message;

  const OwnerHallsError(this.message);

  @override
  List<Object?> get props => [message];
}

class OwnerHallOperationLoading extends OwnerHallsState {}

class OwnerHallOperationSuccess extends OwnerHallsState {
  final String message;

  const OwnerHallOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class OwnerHallOperationError extends OwnerHallsState {
  final String message;

  const OwnerHallOperationError(this.message);

  @override
  List<Object?> get props => [message];
}
