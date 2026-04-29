import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/repositories/halls_repository.dart';
import '../../../data/models/wedding_hall.dart';
import '../../../data/models/hall_photo.dart';
import '../../../data/models/hall_service.dart';
import '../../../data/models/availability.dart';

/// Hall Detail State
abstract class HallDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HallDetailInitial extends HallDetailState {}

class HallDetailLoading extends HallDetailState {}

class HallDetailLoaded extends HallDetailState {
  final WeddingHall hall;
  final List<HallPhoto> photos;
  final List<HallService> services;
  final List<Availability> availability;

  HallDetailLoaded({
    required this.hall,
    required this.photos,
    required this.services,
    this.availability = const [],
  });

  @override
  List<Object?> get props => [hall, photos, services, availability];
}

class HallDetailError extends HallDetailState {
  final String message;

  HallDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Hall Detail Cubit
class HallDetailCubit extends Cubit<HallDetailState> {
  final HallsRepository _repository = HallsRepository();

  HallDetailCubit() : super(HallDetailInitial());

  Future<void> loadHallDetail(int hallId) async {
    emit(HallDetailLoading());
    try {
      final result = await _repository.getHallDetail(hallId);
      final hall = result['hall'] as WeddingHall;
      final photos = result['photos'] as List<HallPhoto>;
      final services = result['services'] as List<HallService>;

      emit(HallDetailLoaded(
        hall: hall,
        photos: photos,
        services: services,
      ));
    } on ApiException catch (e) {
      emit(HallDetailError(message: e.message));
    } catch (e) {
      emit(HallDetailError(message: 'Xato: ${e.toString()}'));
    }
  }

  Future<void> loadAvailability(int hallId,
      {DateTime? startDate, DateTime? endDate}) async {
    if (state is! HallDetailLoaded) return;

    try {
      final availability = await _repository.getHallAvailability(
        hallId,
        startDate: startDate,
        endDate: endDate,
      );

      final currentState = state as HallDetailLoaded;
      emit(HallDetailLoaded(
        hall: currentState.hall,
        photos: currentState.photos,
        services: currentState.services,
        availability: availability,
      ));
    } catch (e) {
      // Keep current state if availability load fails
    }
  }
}
