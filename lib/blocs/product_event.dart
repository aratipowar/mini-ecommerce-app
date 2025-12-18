import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchProducts extends ProductEvent {}

class SearchProducts extends ProductEvent {
  final String query;

  SearchProducts(this.query);

  @override
  List<Object> get props => [query];
}

class FilterByCategory extends ProductEvent {
  final String category;

  FilterByCategory(this.category);

  @override
  List<Object> get props => [category];
}

class ToggleFavorite extends ProductEvent {
  final int productId;

  ToggleFavorite(this.productId);

  @override
  List<Object> get props => [productId];
}