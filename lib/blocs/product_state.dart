import 'package:equatable/equatable.dart';
import '../models/product.dart';

class ProductState extends Equatable {
  @override
  List<Object> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<Product> products;
  final List<String> categories;
  final List<int> favorites;

  ProductLoaded(this.products, this.categories, this.favorites);

  @override
  List<Object> get props => [products, categories, favorites];
}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);

  @override
  List<Object> get props => [message];
}