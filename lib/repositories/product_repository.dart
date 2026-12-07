import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/restaurant_settings_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class ProductRepository {
  final ApiService _apiService;
  final LocalStorageService _localStorage;

  ProductRepository({
    required ApiService apiService,
    required LocalStorageService localStorage,
  })  : _apiService = apiService,
        _localStorage = localStorage;

  Future<List<ProductModel>> fetchProducts({bool includeInactive = false}) async {
    try {
      final res = await _apiService.get(
        'getProducts',
        params: includeInactive ? {'includeInactive': 'true'} : null,
        requireAuth: includeInactive,
      );
      final list = (res['data'] as List<dynamic>? ?? [])
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (!includeInactive) {
        await _localStorage.cacheProducts(list);
      }
      return list;
    } catch (_) {
      if (!includeInactive) {
        final cached = await _localStorage.loadCachedProducts();
        if (cached.isNotEmpty) return cached;
      }
      rethrow;
    }
  }

  Future<ProductModel> fetchProductDetails(String productId) async {
    final res = await _apiService.get(
      'getProductDetails',
      params: {'productId': productId},
      requireAuth: false,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return ProductModel.fromJson(data);
  }

  Future<List<CategoryModel>> fetchCategories({bool includeInactive = false}) async {
    final res = await _apiService.get(
      'getCategories',
      params: includeInactive ? {'includeInactive': 'true'} : null,
      requireAuth: includeInactive,
    );
    final list = (res['data'] as List<dynamic>? ?? [])
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  Future<RestaurantSettingsModel> fetchSettings() async {
    final res = await _apiService.get('getSettings', requireAuth: false);
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return RestaurantSettingsModel.fromJson(data);
  }
}
