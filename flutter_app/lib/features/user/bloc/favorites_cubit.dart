import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/repositories/reviews_repository.dart';
import '../../../data/models/favorite.dart';

/// Favorites State
abstract class FavoritesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FavoritesInitial extends FavoritesState {}

class FavoritesLoading extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  final List<Favorite> favorites;

  FavoritesLoaded({required this.favorites});

  @override
  List<Object?> get props => [favorites];
}

class FavoritesError extends FavoritesState {
  final String message;

  FavoritesError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Favorites Cubit
class FavoritesCubit extends Cubit<FavoritesState> {
  final ReviewsRepository _repository = ReviewsRepository();

  FavoritesCubit() : super(FavoritesInitial());

  Future<void> loadFavorites() async {
    emit(FavoritesLoading());
    try {
      final favorites = await _repository.getFavorites();
      emit(FavoritesLoaded(favorites: favorites));
    } on ApiException catch (e) {
      emit(FavoritesError(message: e.message));
    } catch (e) {
      emit(FavoritesError(message: 'Xato: ${e.toString()}'));
    }
  }

  Future<void> toggleFavorite(int hallId) async {
    try {
      await _repository.toggleFavorite(hallId);
      await loadFavorites();
    } on ApiException catch (e) {
      emit(FavoritesError(message: e.message));
    }
  }

  bool isFavorite(int hallId) {
    return _repository.isFavorite(hallId);
  }
}
