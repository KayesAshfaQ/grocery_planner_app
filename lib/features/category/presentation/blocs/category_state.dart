part of 'category_bloc.dart';

class CategoryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final List<Category> allCategories;
  final String searchQuery;

  CategoryLoaded(
    this.allCategories, {
    this.searchQuery = '',
  });

  /// Filtered categories matching [searchQuery], preserving full backwards
  /// compatibility with existing `state.categories` consumers.
  List<Category> get categories {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return allCategories;
    return allCategories.where((category) {
      final nameMatch =
          (category.name ?? '').toLowerCase().contains(trimmed);
      final descMatch =
          (category.description ?? '').toLowerCase().contains(trimmed);
      return nameMatch || descMatch;
    }).toList();
  }

  CategoryLoaded copyWith({
    List<Category>? allCategories,
    String? searchQuery,
  }) {
    return CategoryLoaded(
      allCategories ?? this.allCategories,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [allCategories, searchQuery];
}

class CategoryError extends CategoryState {
  final String message;

  CategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
