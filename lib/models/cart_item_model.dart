import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  final String portion; // 'Half' or 'Full'
  final int quantity;

  const CartItemModel({
    required this.product,
    required this.portion,
    required this.quantity,
  });

  String get uniqueKey => '${product.productId}::$portion';

  double get unitPrice => product.priceForPortion(portion);

  double get itemTotal => unitPrice * quantity;

  CartItemModel copyWith({
    ProductModel? product,
    String? portion,
    int? quantity,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      portion: portion ?? this.portion,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'portion': portion,
        'quantity': quantity,
      };

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(
        Map<String, dynamic>.from(json['product'] as Map),
      ),
      portion: (json['portion'] ?? 'Half').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
