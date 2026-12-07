class OrderItemModel {
  final String orderItemId;
  final String orderId;
  final String productId;
  final String productNameSnapshot;
  final String portion;
  final int quantity;
  final double unitPrice;
  final double itemTotal;

  const OrderItemModel({
    required this.orderItemId,
    required this.orderId,
    required this.productId,
    required this.productNameSnapshot,
    required this.portion,
    required this.quantity,
    required this.unitPrice,
    required this.itemTotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      orderItemId:
          (json['OrderItemID'] ?? json['orderItemId'] ?? '').toString(),
      orderId: (json['OrderID'] ?? json['orderId'] ?? '').toString(),
      productId: (json['ProductID'] ?? json['productId'] ?? '').toString(),
      productNameSnapshot: (json['ProductNameSnapshot'] ??
              json['productNameSnapshot'] ??
              '')
          .toString(),
      portion: (json['Portion'] ?? json['portion'] ?? 'Half').toString(),
      quantity: _toInt(json['Quantity'] ?? json['quantity']),
      unitPrice: _toDouble(json['UnitPrice'] ?? json['unitPrice']),
      itemTotal: _toDouble(json['ItemTotal'] ?? json['itemTotal']),
    );
  }

  Map<String, dynamic> toJson() => {
        'OrderItemID': orderItemId,
        'OrderID': orderId,
        'ProductID': productId,
        'ProductNameSnapshot': productNameSnapshot,
        'Portion': portion,
        'Quantity': quantity,
        'UnitPrice': unitPrice,
        'ItemTotal': itemTotal,
      };

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse((v ?? '1').toString()) ?? 1;
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse((v ?? '0').toString()) ?? 0;
  }
}
