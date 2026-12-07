import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import 'menu_provider.dart';
import 'service_providers.dart';

class CheckoutAddressDraft {
  final String customerName;
  final String phone;
  final String houseNo;
  final String street;
  final String area;
  final String city;
  final String fullAddress;
  final double? latitude;
  final double? longitude;

  const CheckoutAddressDraft({
    this.customerName = '',
    this.phone = '',
    this.houseNo = '',
    this.street = '',
    this.area = '',
    this.city = '',
    this.fullAddress = '',
    this.latitude,
    this.longitude,
  });

  bool get isValid =>
      customerName.trim().isNotEmpty &&
      phone.trim().isNotEmpty &&
      fullAddress.trim().isNotEmpty;
}

class CartState {
  final List<CartItemModel> items;
  final CheckoutAddressDraft? addressDraft;

  const CartState({
    this.items = const [],
    this.addressDraft,
  });

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold<double>(0, (sum, item) => sum + item.itemTotal);

  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    List<CartItemModel>? items,
    CheckoutAddressDraft? addressDraft,
    bool clearAddress = false,
  }) {
    return CartState(
      items: items ?? this.items,
      addressDraft: clearAddress ? null : (addressDraft ?? this.addressDraft),
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  final Ref _ref;

  CartNotifier(this._ref) : super(const CartState()) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final saved = await _ref.read(localStorageServiceProvider).loadCart();
    if (saved.isNotEmpty) {
      state = state.copyWith(items: saved);
    }
  }

  Future<void> addItem({
    required ProductModel product,
    required String portion,
    required int quantity,
  }) async {
    if (!product.isOrderable || quantity <= 0) return;

    final key = '${product.productId}::$portion';
    final current = [...state.items];
    final idx = current.indexWhere((i) => i.uniqueKey == key);

    if (idx >= 0) {
      final existing = current[idx];
      current[idx] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      current.add(
        CartItemModel(
          product: product,
          portion: portion,
          quantity: quantity,
        ),
      );
    }

    state = state.copyWith(items: current);
    await _ref.read(localStorageServiceProvider).saveCart(current);
  }

  Future<void> updateQuantity(String uniqueKey, int newQuantity) async {
    final current = [...state.items];
    if (newQuantity <= 0) {
      current.removeWhere((i) => i.uniqueKey == uniqueKey);
    } else {
      final idx = current.indexWhere((i) => i.uniqueKey == uniqueKey);
      if (idx >= 0) {
        current[idx] = current[idx].copyWith(quantity: newQuantity);
      }
    }
    state = state.copyWith(items: current);
    await _ref.read(localStorageServiceProvider).saveCart(current);
  }

  Future<void> removeItem(String uniqueKey) async {
    final current =
        state.items.where((i) => i.uniqueKey != uniqueKey).toList();
    state = state.copyWith(items: current);
    await _ref.read(localStorageServiceProvider).saveCart(current);
  }

  Future<void> clearCart() async {
    state = state.copyWith(items: []);
    await _ref.read(localStorageServiceProvider).clearCart();
  }

  void setAddressDraft(CheckoutAddressDraft draft) {
    state = state.copyWith(addressDraft: draft);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>(
  (ref) => CartNotifier(ref),
);

final cartGrandTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  if (cart.isEmpty) return 0;
  final deliveryFee = ref.watch(settingsProvider).deliveryFee;
  return cart.subtotal + deliveryFee;
});
