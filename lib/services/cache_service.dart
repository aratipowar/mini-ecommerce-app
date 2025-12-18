import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';

class CacheService {
  static const String productsBox = 'products';
  static const String favoritesBox = 'favorites';

  Future<void> init() async {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    Hive.init('${appDocumentDir.path}/hive');
    Hive.registerAdapter(ProductAdapter());
    await Hive.openBox<Product>(productsBox);
    await Hive.openBox<int>(favoritesBox);  // Store favorite product IDs
  }

  Future<void> cacheProducts(List<Product> products) async {
    final box = Hive.box<Product>(productsBox);
    await box.clear();
    for (var product in products) {
      await box.put(product.id, product);
    }
  }

  List<Product> getCachedProducts() {
    final box = Hive.box<Product>(productsBox);
    return box.values.toList();
  }

  Future<void> addFavorite(int productId) async {
    final box = Hive.box<int>(favoritesBox);
    if (!box.containsKey(productId)) {
      await box.put(productId, productId);
    }
  }

  Future<void> removeFavorite(int productId) async {
    final box = Hive.box<int>(favoritesBox);
    await box.delete(productId);
  }

  bool isFavorite(int productId) {
    final box = Hive.box<int>(favoritesBox);
    return box.containsKey(productId);
  }
}