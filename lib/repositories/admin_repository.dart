import '../models/category_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/restaurant_settings_model.dart';
import '../models/sales_report_model.dart';
import '../models/user_profile_model.dart';
import '../services/api_service.dart';

class AdminRepository {
  final ApiService _apiService;

  AdminRepository({required ApiService apiService}) : _apiService = apiService;

  Future<SalesReportModel> fetchSalesReports() async {
    final res = await _apiService.get('getSalesReports', requireAuth: true);
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return SalesReportModel.fromJson(data);
  }

  Future<List<OrderModel>> fetchAllOrders({
    String? status,
    int page = 1,
    int limit = 25,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (status != null && status.isNotEmpty) 'status': status,
    };
    final res = await _apiService.get(
      'getAdminOrders',
      params: params,
      requireAuth: true,
    );
    return (res['data'] as List<dynamic>? ?? [])
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required String status,
    String? adminNote,
    String? whatsappConfirmationStatus,
  }) async {
    final res = await _apiService.post(
      'updateOrderStatus',
      body: {
        'orderId': orderId,
        'status': status,
        if (adminNote != null) 'adminNote': adminNote.trim(),
        if (whatsappConfirmationStatus != null)
          'whatsappConfirmationStatus': whatsappConfirmationStatus,
      },
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return OrderModel.fromJson(data);
  }

  Future<ProductModel> saveProduct({
    String? productId,
    required String name,
    required String description,
    required String category,
    required String imageUrl,
    required double halfPrice,
    required double fullPrice,
    required bool isAvailable,
    required bool isFeatured,
    bool isActive = true,
  }) async {
    final action = (productId == null || productId.isEmpty)
        ? 'createProduct'
        : 'updateProduct';
    final res = await _apiService.post(
      action,
      body: {
        if (productId != null && productId.isNotEmpty) 'productId': productId,
        'name': name.trim(),
        'description': description.trim(),
        'category': category.trim(),
        'imageUrl': imageUrl.trim(),
        'halfPrice': halfPrice,
        'fullPrice': fullPrice,
        'isAvailable': isAvailable,
        'isFeatured': isFeatured,
        'isActive': isActive,
      },
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return ProductModel.fromJson(data);
  }

  Future<String> uploadProductImage({
    required String fileName,
    required String base64Data,
    required String mimeType,
  }) async {
    final res = await _apiService.post(
      'uploadProductImage',
      body: {
        'fileName': fileName,
        'base64Data': base64Data,
        'mimeType': mimeType,
      },
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return (data['imageUrl'] ?? '').toString();
  }

  Future<void> toggleProductAvailability({
    required String productId,
    bool? isAvailable,
    bool? isActive,
  }) async {
    await _apiService.post(
      'updateProductAvailability',
      body: {
        'productId': productId,
        if (isAvailable != null) 'isAvailable': isAvailable,
        if (isActive != null) 'isActive': isActive,
      },
      requireAuth: true,
    );
  }

  /// Soft deletes a product (sets IsActive = false) so historical orders
  /// continue to preserve integrity.
  Future<void> softDeleteProduct(String productId) async {
    await _apiService.post(
      'softDeleteProduct',
      body: {'productId': productId},
      requireAuth: true,
    );
  }

  Future<List<UserProfileModel>> fetchCustomers({String? search}) async {
    final res = await _apiService.get(
      'getCustomers',
      params: search != null && search.isNotEmpty ? {'search': search} : null,
      requireAuth: true,
    );
    return (res['data'] as List<dynamic>? ?? [])
        .map(
          (e) => UserProfileModel.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<List<OrderModel>> fetchCustomerOrderHistory(String customerId) async {
    final res = await _apiService.get(
      'getCustomerOrders',
      params: {'customerId': customerId},
      requireAuth: true,
    );
    return (res['data'] as List<dynamic>? ?? [])
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> setCustomerActive({
    required String customerId,
    required bool isActive,
  }) async {
    await _apiService.post(
      'setCustomerActive',
      body: {'customerId': customerId, 'isActive': isActive},
      requireAuth: true,
    );
  }

  Future<List<AdminNotificationModel>> fetchNotifications() async {
    final res = await _apiService.get('getNotifications', requireAuth: true);
    return (res['data'] as List<dynamic>? ?? [])
        .map(
          (e) => AdminNotificationModel.fromJson(
            Map<String, dynamic>.from(e as Map),
          ),
        )
        .toList();
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _apiService.post(
      'markNotificationRead',
      body: {'notificationId': notificationId},
      requireAuth: true,
    );
  }

  Future<void> markAllNotificationsRead() async {
    await _apiService.post(
      'markAllNotificationsRead',
      body: {},
      requireAuth: true,
    );
  }

  Future<void> registerAdminFcmToken(String fcmToken) async {
    await _apiService.post(
      'registerAdminFcmToken',
      body: {'fcmToken': fcmToken},
      requireAuth: true,
    );
  }

  Future<RestaurantSettingsModel> updateSettings(
    RestaurantSettingsModel settings,
  ) async {
    final res = await _apiService.post(
      'updateSettings',
      body: settings.toJson(),
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return RestaurantSettingsModel.fromJson(data);
  }

  Future<CategoryModel> saveCategory({
    String? categoryId,
    required String categoryName,
    String imageUrl = '',
    bool isActive = true,
    int sortOrder = 0,
  }) async {
    final res = await _apiService.post(
      'saveCategory',
      body: {
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
        'categoryName': categoryName.trim(),
        'imageUrl': imageUrl.trim(),
        'isActive': isActive,
        'sortOrder': sortOrder,
      },
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return CategoryModel.fromJson(data);
  }

  Future<void> seedInitialProducts() async {
    await _apiService.post('seedInitialData', body: {}, requireAuth: true);
  }
}
