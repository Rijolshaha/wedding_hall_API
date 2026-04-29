part of 'halls_cubit.dart';

abstract class HallsState extends Equatable {
  const HallsState();
  @override
  List<Object?> get props => [];
}

class HallsInitial extends HallsState {
  const HallsInitial();
}

class HallsLoading extends HallsState {
  const HallsLoading();
}

class HallsLoaded extends HallsState {
  final List<HallModel> halls;
  final List<Favorite> favorites;
  const HallsLoaded({required this.halls, required this.favorites});
  @override
  List<Object?> get props => [halls, favorites];
}

class HallsError extends HallsState {
  final String message;
  const HallsError({required this.message});
  @override
  List<Object?> get props => [message];
}
