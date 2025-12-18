import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class ProductRepository {
  final ApiService apiService = ApiService();
  final CacheService cacheService = CacheService();

  Future<List<Product>> getProducts() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return cacheService.getCachedProducts();
    }
    try {
      final products = await apiService.fetchProducts();
      await cacheService.cacheProducts(products);
      return products;
    } catch (e) {
      return cacheService.getCachedProducts();
    }
  }

  Future<List<String>> getCategories() async {
    try {
      return await apiService.fetchCategories();
    } catch (e) {
      return [];  // Fallback to empty if offline
    }
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return cacheService.getCachedProducts().where((p) => p.category == category).toList();
    }
    try {
      return await apiService.fetchProductsByCategory(category);
    } catch (e) {
      return cacheService.getCachedProducts().where((p) => p.category == category).toList();
    }
  }
}