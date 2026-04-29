import 'package:flutter/foundation.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/models/models.dart';
import '../../../../data/models/favorite.dart';
import '../../../../data/models/wedding_hall.dart';
import '../../../../data/repositories/halls_repository.dart';
import '../../../../data/repositories/reviews_repository.dart';

part 'halls_state.dart';

class HallsCubit extends Cubit<HallsState> {
  HallsCubit() : super(const HallsInitial());

  final HallsRepository _repo = HallsRepository();
  final ReviewsRepository _favsRepo = ReviewsRepository();

  List<HallModel> _allHalls = [];
  List<Favorite> _favorites = [];
  String _query = '';

  Future<void> loadHalls() async {
    emit(const HallsLoading());
    try {
      debugPrint('📦 Loading halls...'); // Debug
      final res = await _repo.getHalls();
      final hallsList = res['halls'] as List;
      debugPrint('✅ Got ${hallsList.length} halls from API'); // Debug

      // Handle different response formats
      _allHalls = hallsList.map((e) {
        if (e is HallModel) {
          // Already a HallModel
          return e;
        } else if (e is WeddingHall) {
          // Convert WeddingHall to HallModel
          return HallModel(
            id: e.id,
            name: e.name,
            categoryName: '', // WeddingHall doesn't have categoryName
            capacity: e.capacity,
            pricePerSeat: e.pricePerSeat.toString(),
            address: e.address,
            status: HallStatusX.fromString(e.status),
            avgRating: e.avgRating,
            totalRatings: e.totalRatings,
            mainPhoto: e.mainPhoto ?? '',
            ownerName: '', // WeddingHall doesn't have ownerName
            createdAt: e.createdAt ?? DateTime.now(),
            isFavorite: false,
          );
        } else if (e is Map<String, dynamic>) {
          // Parse from JSON
          return HallModel.fromJson(e);
        } else {
          throw Exception('Unknown hall type: ${e.runtimeType}');
        }
      }).toList();

      debugPrint('✅ Parsed ${_allHalls.length} HallModel objects'); // Debug
      await _loadFavoritesAndSync();
      debugPrint('✅ Synced favorites, emitting HallsLoaded'); // Debug
      emit(HallsLoaded(halls: _allHalls, favorites: _favorites));
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading halls: $e'); // Debug
      debugPrint('Stack trace: $stackTrace'); // Debug
      emit(HallsError(message: e.toString()));
    }
  }

  Future<void> _loadFavoritesAndSync() async {
    try {
      debugPrint('📦 Loading favorites...'); // Debug
      _favorites = await _favsRepo.getFavorites();
      debugPrint('✅ Got ${_favorites.length} favorites'); // Debug

      // Extract hall IDs from favorites
      final favIds = <int>{};
      for (final fav in _favorites) {
        // Try to get hall ID from different sources
        int? hallId;
        if (fav.hallId != null) {
          hallId = fav.hallId;
        } else if (fav.hall != null) {
          hallId = fav.hall!.id;
        }

        if (hallId != null) {
          favIds.add(hallId);
          debugPrint('  - Favorite hall ID: $hallId'); // Debug
        }
      }

      debugPrint('✅ Favorite IDs: $favIds'); // Debug

      // Update halls with favorite status
      _allHalls = _allHalls.map((h) {
        final fav = _favorites.where((f) {
          final fHallId = f.hallId ?? f.hall?.id;
          return fHallId == h.id;
        }).firstOrNull;

        final isFav = favIds.contains(h.id);
        if (isFav) {
          debugPrint('  ✓ Hall ${h.id} (${h.name}) is favorite'); // Debug
        }

        return h.copyWith(
          isFavorite: isFav,
          favoriteId: fav?.id,
        );
      }).toList();

      debugPrint(
          '✅ Synced ${_allHalls.where((h) => h.isFavorite).length} favorite halls'); // Debug
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading favorites: $e'); // Debug
      debugPrint('Stack trace: $stackTrace'); // Debug
    }
  }

  void search(String query) {
    _query = query;
    _applyFilter();
  }

  void _applyFilter() {
    var filtered = List<HallModel>.from(_allHalls);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      filtered = filtered
          .where(
            (h) =>
                h.name.toLowerCase().contains(q) ||
                h.address.toLowerCase().contains(q),
          )
          .toList();
    }
    emit(HallsLoaded(halls: filtered, favorites: _favorites));
  }

  Future<void> toggleFavorite(int hallId) async {
    final current = state;
    if (current is! HallsLoaded) return;

    try {
      debugPrint('🔄 Toggling favorite for hall $hallId'); // Debug
      final isAdded = await _favsRepo.toggleFavorite(hallId);
      debugPrint('✅ Favorite toggled: isAdded=$isAdded'); // Debug

      // Reload favorites to get updated list
      await _loadFavoritesAndSync();

      // Re-apply filter to update UI
      _applyFilter();

      debugPrint('✅ Favorites synced and UI updated'); // Debug
    } catch (e) {
      debugPrint('❌ Error toggling favorite: $e'); // Debug
    }
  }
}
