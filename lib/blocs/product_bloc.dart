import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;
  List<Product> allProducts = [];
  List<String> categories = [];
  List<int> favorites = [];

  ProductBloc(this.repository) : super(ProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<SearchProducts>(_onSearchProducts);
    on<FilterByCategory>(_onFilterByCategory);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  Future<void> _onFetchProducts(FetchProducts event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      allProducts = await repository.getProducts();
      categories = await repository.getCategories();
      favorites = Hive.box<int>('favorites').values.toList();
      emit(ProductLoaded(allProducts, categories, favorites));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  void _onSearchProducts(SearchProducts event, Emitter<ProductState> emit) {
    final filtered = allProducts.where((p) => p.title.toLowerCase().contains(event.query.toLowerCase())).toList();
    emit(ProductLoaded(filtered, categories, favorites));
  }

  Future<void> _onFilterByCategory(FilterByCategory event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      final filtered = await repository.getProductsByCategory(event.category);
      emit(ProductLoaded(filtered, categories, favorites));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  void _onToggleFavorite(ToggleFavorite event, Emitter<ProductState> emit) {
    if (repository.cacheService.isFavorite(event.productId)) {
      repository.cacheService.removeFavorite(event.productId);
    } else {
      repository.cacheService.addFavorite(event.productId);
    }
    favorites = Hive.box<int>('favorites').values.toList();
    emit(ProductLoaded(state is ProductLoaded ? (state as ProductLoaded).products : allProducts, categories, favorites));
  }
}