import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class OrderRepository {
  final ApiService _apiService;

  OrderRepository({required ApiService apiService}) : _apiService = apiService;

  /// Creates an order in Google Sheets first using an idempotencyKey so
  /// repeated taps never create duplicate orders. Prices and delivery fee
  /// are recalculated and validated server-side.
  Future<OrderModel> createOrder({
    required String idempotencyKey,
    required String customerName,
    required String customerPhone,
    required String deliveryAddress,
    double? latitude,
    double? longitude,
    required List<CartItemModel> items,
  }) async {
    final res = await _apiService.post(
      'createOrder',
      body: {
        'idempotencyKey': idempotencyKey,
        'customerName': customerName.trim(),
        'customerPhone': customerPhone.trim(),
        'deliveryAddress': deliveryAddress.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'items': items
            .map(
              (item) => {
                'productId': item.product.productId,
                'portion': item.portion,
                'quantity': item.quantity,
              },
            )
            .toList(),
      },
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return OrderModel.fromJson(data);
  }

  Future<List<OrderModel>> fetchMyOrders({
    String? status,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (status != null && status != 'All') 'status': status,
    };
    final res = await _apiService.get(
      'getMyOrders',
      params: params,
      requireAuth: true,
    );
    final list = (res['data'] as List<dynamic>? ?? [])
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return list;
  }

  Future<OrderModel> fetchOrderDetails(String orderId) async {
    final res = await _apiService.get(
      'getOrderDetails',
      params: {'orderId': orderId},
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return OrderModel.fromJson(data);
  }

  /// Marks WhatsAppConfirmationStatus as "Opened by Customer" only—never
  /// "Confirmed", because only the admin confirms orders.
  Future<void> markWhatsAppOpened(String orderId) async {
    await _apiService.post(
      'markWhatsAppOpened',
      body: {'orderId': orderId},
      requireAuth: true,
    );
  }
}
