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

  /// Filtered catalog items matching [searchQuery] and [selectedCategoryId].
  List<CatalogItem> get catalogs {
    final trimmed = searchQuery.trim().toLowerCase();
    return allCatalogs.where((item) {
      if (selectedCategoryId != null &&
          item.category?.id != selectedCategoryId) {
        return false;
      }
      if (trimmed.isNotEmpty) {
        final nameMatch = item.name.toLowerCase().contains(trimmed);
        final categoryMatch = (item.category?.name ?? '')
            .toLowerCase()
            .contains(trimmed);
        final unitMatch = (item.defaultUnit ?? '').toLowerCase().contains(
          trimmed,
        );
        return nameMatch || categoryMatch || unitMatch;
      }
      return true;
    }).toList();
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
