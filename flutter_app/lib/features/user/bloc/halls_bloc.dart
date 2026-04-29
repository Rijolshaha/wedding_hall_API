import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/repositories/halls_repository.dart';
import '../../../data/models/wedding_hall.dart';
import 'halls_event.dart';
import 'halls_state.dart';

/// Halls BLoC
class HallsBloc extends Bloc<HallsEvent, HallsState> {
  final HallsRepository _hallsRepository = HallsRepository();

  HallsBloc() : super(const HallsInitial()) {
    on<HallsLoadRequested>(_onLoadRequested);
    on<HallsLoadMoreRequested>(_onLoadMoreRequested);
    on<HallsFilterByCategory>(_onFilterByCategory);
    on<HallsSearchRequested>(_onSearchRequested);
    on<HallsClearSearch>(_onClearSearch);
    on<HallsApplyFilters>(_onApplyFilters);
    on<HallsClearFilters>(_onClearFilters);
  }

  /// Load halls
  Future<void> _onLoadRequested(
    HallsLoadRequested event,
    Emitter<HallsState> emit,
  ) async {
    emit(const HallsLoading());

    try {
      // Load categories
      final categories = await _hallsRepository.getCategories(
        forceRefresh: event.forceRefresh,
      );

      // Load halls
      final result = await _hallsRepository.getHalls(page: 1);
      final halls = result['halls'] as List<WeddingHall>;
      final totalCount = (result['count'] as int?) ?? 0;
      final hasMore = result['next'] != null;

      emit(HallsLoaded(
        halls: halls,
        categories: categories,
        totalCount: totalCount,
        currentPage: 1,
        hasMore: hasMore,
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(
          message: 'To\'yxonalarni yuklashda xato: ${e.toString()}'));
    }
  }

  /// Load more halls (pagination)
  Future<void> _onLoadMoreRequested(
    HallsLoadMoreRequested event,
    Emitter<HallsState> emit,
  ) async {
    if (state is! HallsLoaded) return;

    final currentState = state as HallsLoaded;
    if (!currentState.hasMore) return;

    emit(HallsLoadingMore(
      currentHalls: currentState.halls,
      categories: currentState.categories,
    ));

    try {
      final nextPage = currentState.currentPage + 1;
      final result = await _hallsRepository.getHalls(
        page: nextPage,
        categoryId: currentState.selectedCategoryId,
        search: currentState.searchQuery,
      );

      final newHalls = result['halls'] as List<WeddingHall>;
      final hasMore = result['next'] != null;

      emit(currentState.copyWith(
        halls: [...currentState.halls, ...newHalls],
        currentPage: nextPage,
        hasMore: hasMore,
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(
          message:
              'Qo\'shimcha ma\'lumotlarni yuklashda xato: ${e.toString()}'));
    }
  }

  /// Filter by category
  Future<void> _onFilterByCategory(
    HallsFilterByCategory event,
    Emitter<HallsState> emit,
  ) async {
    if (state is! HallsLoaded) return;

    final currentState = state as HallsLoaded;
    emit(const HallsLoading());

    try {
      final result = await _hallsRepository.getHalls(
        page: 1,
        categoryId: event.categoryId,
      );

      final halls = result['halls'] as List<WeddingHall>;
      final totalCount = (result['count'] as int?) ?? 0;
      final hasMore = result['next'] != null;

      emit(HallsLoaded(
        halls: halls,
        categories: currentState.categories,
        totalCount: totalCount,
        currentPage: 1,
        hasMore: hasMore,
        selectedCategoryId: event.categoryId,
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(message: 'Filtrlashda xato: ${e.toString()}'));
    }
  }

  /// Search halls
  Future<void> _onSearchRequested(
    HallsSearchRequested event,
    Emitter<HallsState> emit,
  ) async {
    if (state is! HallsLoaded) return;

    final currentState = state as HallsLoaded;
    emit(const HallsLoading());

    try {
      final result = await _hallsRepository.getHalls(
        page: 1,
        search: event.query,
        categoryId: currentState.selectedCategoryId,
      );

      final halls = result['halls'] as List<WeddingHall>;
      final totalCount = (result['count'] as int?) ?? 0;
      final hasMore = result['next'] != null;

      emit(HallsLoaded(
        halls: halls,
        categories: currentState.categories,
        totalCount: totalCount,
        currentPage: 1,
        hasMore: hasMore,
        selectedCategoryId: currentState.selectedCategoryId,
        searchQuery: event.query,
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(message: 'Qidirishda xato: ${e.toString()}'));
    }
  }

  /// Clear search
  Future<void> _onClearSearch(
    HallsClearSearch event,
    Emitter<HallsState> emit,
  ) async {
    if (state is! HallsLoaded) return;

    final currentState = state as HallsLoaded;
    emit(const HallsLoading());

    try {
      final result = await _hallsRepository.getHalls(
        page: 1,
        categoryId: currentState.selectedCategoryId,
      );

      final halls = result['halls'] as List<WeddingHall>;
      final totalCount = (result['count'] as int?) ?? 0;
      final hasMore = result['next'] != null;

      emit(HallsLoaded(
        halls: halls,
        categories: currentState.categories,
        totalCount: totalCount,
        currentPage: 1,
        hasMore: hasMore,
        selectedCategoryId: currentState.selectedCategoryId,
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(message: 'Xato: ${e.toString()}'));
    }
  }

  /// Apply filters
  Future<void> _onApplyFilters(
    HallsApplyFilters event,
    Emitter<HallsState> emit,
  ) async {
    if (state is! HallsLoaded) return;

    final currentState = state as HallsLoaded;
    emit(const HallsLoading());

    try {
      final result = await _hallsRepository.getHalls(
        page: 1,
        categoryId: event.categoryId,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        minCapacity: event.minCapacity,
        maxCapacity: event.maxCapacity,
        ordering: event.ordering,
      );

      final halls = result['halls'] as List<WeddingHall>;
      final totalCount = (result['count'] as int?) ?? 0;
      final hasMore = result['next'] != null;

      emit(HallsLoaded(
        halls: halls,
        categories: currentState.categories,
        totalCount: totalCount,
        currentPage: 1,
        hasMore: hasMore,
        selectedCategoryId: event.categoryId,
        filters: {
          'minPrice': event.minPrice,
          'maxPrice': event.maxPrice,
          'minCapacity': event.minCapacity,
          'maxCapacity': event.maxCapacity,
          'ordering': event.ordering,
        },
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(message: 'Filtrlashda xato: ${e.toString()}'));
    }
  }

  /// Clear filters
  Future<void> _onClearFilters(
    HallsClearFilters event,
    Emitter<HallsState> emit,
  ) async {
    if (state is! HallsLoaded) return;

    final currentState = state as HallsLoaded;
    emit(const HallsLoading());

    try {
      final result = await _hallsRepository.getHalls(page: 1);

      final halls = result['halls'] as List<WeddingHall>;
      final totalCount = (result['count'] as int?) ?? 0;
      final hasMore = result['next'] != null;

      emit(HallsLoaded(
        halls: halls,
        categories: currentState.categories,
        totalCount: totalCount,
        currentPage: 1,
        hasMore: hasMore,
      ));
    } on ApiException catch (e) {
      emit(HallsError(message: e.message));
    } catch (e) {
      emit(HallsError(message: 'Xato: ${e.toString()}'));
    }
  }
}
