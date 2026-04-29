import 'package:equatable/equatable.dart';
import '../../../data/models/hall_category.dart';
import '../../../data/models/wedding_hall.dart';

/// Halls states
abstract class HallsState extends Equatable {
  const HallsState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class HallsInitial extends HallsState {
  const HallsInitial();
}

/// Loading state
class HallsLoading extends HallsState {
  const HallsLoading();
}

/// Loaded state
class HallsLoaded extends HallsState {
  final List<WeddingHall> halls;
  final List<HallCategory> categories;
  final int totalCount;
  final int currentPage;
  final bool hasMore;
  final int? selectedCategoryId;
  final String? searchQuery;
  final Map<String, dynamic>? filters;

  const HallsLoaded({
    required this.halls,
    required this.categories,
    this.totalCount = 0,
    this.currentPage = 1,
    this.hasMore = false,
    this.selectedCategoryId,
    this.searchQuery,
    this.filters,
  });

  @override
  List<Object?> get props => [
        halls,
        categories,
        totalCount,
        currentPage,
        hasMore,
        selectedCategoryId,
        searchQuery,
        filters,
      ];

  HallsLoaded copyWith({
    List<WeddingHall>? halls,
    List<HallCategory>? categories,
    int? totalCount,
    int? currentPage,
    bool? hasMore,
    int? selectedCategoryId,
    String? searchQuery,
    Map<String, dynamic>? filters,
  }) {
    return HallsLoaded(
      halls: halls ?? this.halls,
      categories: categories ?? this.categories,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      filters: filters ?? this.filters,
    );
  }
}

/// Loading more state
class HallsLoadingMore extends HallsState {
  final List<WeddingHall> currentHalls;
  final List<HallCategory> categories;

  const HallsLoadingMore({
    required this.currentHalls,
    required this.categories,
  });

  @override
  List<Object?> get props => [currentHalls, categories];
}

/// Error state
class HallsError extends HallsState {
  final String message;

  const HallsError({required this.message});

  @override
  List<Object?> get props => [message];
}
