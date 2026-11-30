part of 'catalog_bloc.dart';

class CatalogEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadCatalogsEvent extends CatalogEvent {}

class SearchCatalogsEvent extends CatalogEvent {
  final String query;

  SearchCatalogsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterCatalogsByCategoryEvent extends CatalogEvent {
  final int? categoryId;

  FilterCatalogsByCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class AddCatalogEvent extends CatalogEvent {
  final CatalogItem catalog;

  AddCatalogEvent(this.catalog);

  @override
  List<Object?> get props => [catalog];
}

class DeleteCatalogEvent extends CatalogEvent {
  final int catalogId;

  DeleteCatalogEvent(this.catalogId);

  @override
  List<Object?> get props => [catalogId];
}

class UpdateCatalogEvent extends CatalogEvent {
  final CatalogItem catalog;

  UpdateCatalogEvent(this.catalog);

  @override
  List<Object?> get props => [catalog];
}
