part of 'catalog_bloc.dart';

class CatalogState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CatalogInitial extends CatalogState {}

class CatalogLoading extends CatalogState {}

class CatalogLoaded extends CatalogState {
  final List<CatalogItem> allCatalogs;
  final String searchQuery;
  final int? selectedCategoryId;

  CatalogLoaded(
    this.allCatalogs, {
    this.searchQuery = '',
    this.selectedCategoryId,
  });

  /// Deduplicated catalog items matching [searchQuery] and [selectedCategoryId].
  List<CatalogItem> get catalogs {
    return CatalogSearchUtils.filterCatalogItems(
      allCatalogs: allCatalogs,
      query: searchQuery,
      selectedCategoryId: selectedCategoryId,
      includeUnitMatch: true,
    );
  }

  CatalogLoaded copyWith({
    List<CatalogItem>? allCatalogs,
    String? searchQuery,
    int? selectedCategoryId,
    bool clearSelectedCategory = false,
  }) {
    return CatalogLoaded(
      allCatalogs ?? this.allCatalogs,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
    );
  }

  @override
  List<Object?> get props => [allCatalogs, searchQuery, selectedCategoryId];
}

class CatalogError extends CatalogState {
  final String message;

  CatalogError(this.message);

  @override
  List<Object?> get props => [message];
}
