import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/app_exceptions.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/restaurant_settings_model.dart';
import 'service_providers.dart';

class MenuState {
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final RestaurantSettingsModel settings;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final String selectedCategory;

  const MenuState({
    this.products = const [],
    this.categories = const [],
    this.settings = const RestaurantSettingsModel(),
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
    this.selectedCategory = 'All',
  });

  List<ProductModel> get activeProducts =>
      products.where((p) => p.isActive).toList();

  List<ProductModel> get featuredProducts =>
      activeProducts.where((p) => p.isFeatured).toList();

  List<ProductModel> get popularProducts {
    final featured = featuredProducts;
    if (featured.isNotEmpty) return featured;
    return activeProducts.take(6).toList();
  }

  List<ProductModel> get filteredProducts {
    final q = searchQuery.trim().toLowerCase();
    return activeProducts.where((p) {
      final matchesCat = selectedCategory == 'All' ||
          p.category.toLowerCase() == selectedCategory.toLowerCase();
      final matchesSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();
  }

  MenuState copyWith({
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    RestaurantSettingsModel? settings,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? searchQuery,
    String? selectedCategory,
  }) {
    return MenuState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class MenuNotifier extends StateNotifier<MenuState> {
  final Ref _ref;

  MenuNotifier(this._ref) : super(const MenuState()) {
    loadMenu();
  }

  Future<void> loadMenu() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(productRepositoryProvider);
      final results = await Future.wait([
        repo.fetchProducts(),
        repo.fetchCategories(),
        repo.fetchSettings(),
      ]);

      state = state.copyWith(
        products: results[0] as List<ProductModel>,
        categories: results[1] as List<CategoryModel>,
        settings: results[2] as RestaurantSettingsModel,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }
}

final menuProvider = StateNotifierProvider<MenuNotifier, MenuState>(
  (ref) => MenuNotifier(ref),
);

final settingsProvider = Provider<RestaurantSettingsModel>(
  (ref) => ref.watch(menuProvider).settings,
);
