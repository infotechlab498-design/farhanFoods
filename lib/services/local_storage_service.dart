import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/user_profile_model.dart';

class LocalStorageService {
  static const String _cartKey = 'farhan_foods_cart_v1';
  static const String _addressesKey = 'farhan_foods_addresses_v1';
  static const String _productsCacheKey = 'farhan_foods_products_cache_v1';

  Future<List<CartItemModel>> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cartKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCart(List<CartItemModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_cartKey, raw);
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  Future<List<DeliveryAddressModel>> loadSavedAddresses(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('${_addressesKey}_$uid');
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map(
            (e) => DeliveryAddressModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAddresses(
    String uid,
    List<DeliveryAddressModel> addresses,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(addresses.map((e) => e.toJson()).toList());
    await prefs.setString('${_addressesKey}_$uid', raw);
  }

  Future<List<ProductModel>> loadCachedProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_productsCacheKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> cacheProducts(List<ProductModel> products) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(products.map((e) => e.toJson()).toList());
    await prefs.setString(_productsCacheKey, raw);
  }
}
