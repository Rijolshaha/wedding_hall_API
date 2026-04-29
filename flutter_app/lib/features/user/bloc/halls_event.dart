import 'package:equatable/equatable.dart';

/// Halls events
abstract class HallsEvent extends Equatable {
  const HallsEvent();

  @override
  List<Object?> get props => [];
}

/// Load halls event
class HallsLoadRequested extends HallsEvent {
  final bool forceRefresh;

  const HallsLoadRequested({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Load more halls (pagination)
class HallsLoadMoreRequested extends HallsEvent {
  const HallsLoadMoreRequested();
}

/// Filter by category
class HallsFilterByCategory extends HallsEvent {
  final int? categoryId;

  const HallsFilterByCategory({this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Search halls
class HallsSearchRequested extends HallsEvent {
  final String query;

  const HallsSearchRequested({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Clear search
class HallsClearSearch extends HallsEvent {
  const HallsClearSearch();
}

/// Apply filters
class HallsApplyFilters extends HallsEvent {
  final int? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final int? minCapacity;
  final int? maxCapacity;
  final String? ordering;

  const HallsApplyFilters({
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.minCapacity,
    this.maxCapacity,
    this.ordering,
  });

  @override
  List<Object?> get props => [
        categoryId,
        minPrice,
        maxPrice,
        minCapacity,
        maxCapacity,
        ordering,
      ];
}

/// Clear filters
class HallsClearFilters extends HallsEvent {
  const HallsClearFilters();
}
