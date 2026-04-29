import 'package:equatable/equatable.dart';
import '../../../../data/models/wedding_hall.dart';

abstract class AdminHallsState extends Equatable {
  const AdminHallsState();

  @override
  List<Object?> get props => [];
}

class AdminHallsInitial extends AdminHallsState {}

class AdminHallsLoading extends AdminHallsState {}

class AdminHallsLoaded extends AdminHallsState {
  final List<WeddingHall> halls;

  const AdminHallsLoaded(this.halls);

  @override
  List<Object?> get props => [halls];
}

class AdminHallsError extends AdminHallsState {
  final String message;

  const AdminHallsError(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminHallOperationLoading extends AdminHallsState {}

class AdminHallOperationSuccess extends AdminHallsState {
  final String message;

  const AdminHallOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminHallOperationError extends AdminHallsState {
  final String message;

  const AdminHallOperationError(this.message);

  @override
  List<Object?> get props => [message];
}
