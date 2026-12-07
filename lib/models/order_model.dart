import 'order_item_model.dart';

class OrderModel {
  final String orderId;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final DateTime orderDate;
  final String deliveryAddress;
  final double? latitude;
  final double? longitude;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String status;
  final String whatsappConfirmationStatus;
  final String adminNote;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.orderDate,
    required this.deliveryAddress,
    this.latitude,
    this.longitude,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.whatsappConfirmationStatus,
    this.adminNote = '',
    this.items = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasCoordinates =>
      latitude != null && longitude != null && (latitude != 0 || longitude != 0);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['Items'] ?? json['items']) as List<dynamic>? ?? [];
    return OrderModel(
      orderId: (json['OrderID'] ?? json['orderId'] ?? '').toString(),
      customerId: (json['CustomerID'] ?? json['customerId'] ?? '').toString(),
      customerName:
          (json['CustomerName'] ?? json['customerName'] ?? '').toString(),
      customerPhone:
          (json['CustomerPhone'] ?? json['customerPhone'] ?? '').toString(),
      orderDate: DateTime.tryParse(
              (json['OrderDate'] ?? json['orderDate'] ?? '').toString()) ??
          DateTime.now(),
      deliveryAddress:
          (json['DeliveryAddress'] ?? json['deliveryAddress'] ?? '').toString(),
      latitude: _toNullableDouble(json['Latitude'] ?? json['latitude']),
      longitude: _toNullableDouble(json['Longitude'] ?? json['longitude']),
      subtotal: _toDouble(json['Subtotal'] ?? json['subtotal']),
      deliveryFee: _toDouble(json['DeliveryFee'] ?? json['deliveryFee']),
      total: _toDouble(json['Total'] ?? json['total']),
      status: (json['Status'] ?? json['status'] ?? 'Pending').toString(),
      whatsappConfirmationStatus: (json['WhatsAppConfirmationStatus'] ??
              json['whatsappConfirmationStatus'] ??
              'Not Sent')
          .toString(),
      adminNote: (json['AdminNote'] ?? json['adminNote'] ?? '').toString(),
      items: rawItems
          .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: DateTime.tryParse(
              (json['CreatedAt'] ?? json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(
              (json['UpdatedAt'] ?? json['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'OrderID': orderId,
        'CustomerID': customerId,
        'CustomerName': customerName,
        'CustomerPhone': customerPhone,
        'OrderDate': orderDate.toIso8601String(),
        'DeliveryAddress': deliveryAddress,
        'Latitude': latitude,
        'Longitude': longitude,
        'Subtotal': subtotal,
        'DeliveryFee': deliveryFee,
        'Total': total,
        'Status': status,
        'WhatsAppConfirmationStatus': whatsappConfirmationStatus,
        'AdminNote': adminNote,
        'Items': items.map((e) => e.toJson()).toList(),
        'CreatedAt': createdAt.toIso8601String(),
        'UpdatedAt': updatedAt.toIso8601String(),
      };

  OrderModel copyWith({
    String? status,
    String? whatsappConfirmationStatus,
    String? adminNote,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      orderId: orderId,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      orderDate: orderDate,
      deliveryAddress: deliveryAddress,
      latitude: latitude,
      longitude: longitude,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: total,
      status: status ?? this.status,
      whatsappConfirmationStatus:
          whatsappConfirmationStatus ?? this.whatsappConfirmationStatus,
      adminNote: adminNote ?? this.adminNote,
      items: items,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse((v ?? '0').toString()) ?? 0;
  }

  static double? _toNullableDouble(dynamic v) {
    if (v == null || v.toString().trim().isEmpty) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}
