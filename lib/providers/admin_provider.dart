import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/app_exceptions.dart';
import '../models/category_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/sales_report_model.dart';
import '../models/user_profile_model.dart';
import 'service_providers.dart';

class AdminDashboardState {
  final SalesReportModel report;
  final List<OrderModel> orders;
  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final List<UserProfileModel> customers;
  final List<AdminNotificationModel> notifications;
  final bool isLoading;
  final String? errorMessage;

  const AdminDashboardState({
    this.report = const SalesReportModel(),
    this.orders = const [],
    this.products = const [],
    this.categories = const [],
    this.customers = const [],
    this.notifications = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  int get newOrdersCount =>
      orders.where((o) => o.status.toLowerCase() == 'pending').length;

  AdminDashboardState copyWith({
    SalesReportModel? report,
    List<OrderModel>? orders,
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    List<UserProfileModel>? customers,
    List<AdminNotificationModel>? notifications,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminDashboardState(
      report: report ?? this.report,
      orders: orders ?? this.orders,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      customers: customers ?? this.customers,
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AdminDashboardNotifier extends StateNotifier<AdminDashboardState> {
  final Ref _ref;

  AdminDashboardNotifier(this._ref) : super(const AdminDashboardState());

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final adminRepo = _ref.read(adminRepositoryProvider);
      final productRepo = _ref.read(productRepositoryProvider);

      final results = await Future.wait([
        adminRepo.fetchSalesReports(),
        adminRepo.fetchAllOrders(limit: 100),
        productRepo.fetchProducts(includeInactive: true),
        productRepo.fetchCategories(includeInactive: true),
        adminRepo.fetchCustomers(),
        adminRepo.fetchNotifications(),
      ]);

      state = state.copyWith(
        report: results[0] as SalesReportModel,
        orders: results[1] as List<OrderModel>,
        products: results[2] as List<ProductModel>,
        categories: results[3] as List<CategoryModel>,
        customers: results[4] as List<UserProfileModel>,
        notifications: results[5] as List<AdminNotificationModel>,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
    }
  }

  Future<void> refreshOrdersAndNotifications() async {
    try {
      final adminRepo = _ref.read(adminRepositoryProvider);
      final results = await Future.wait([
        adminRepo.fetchAllOrders(limit: 100),
        adminRepo.fetchNotifications(),
        adminRepo.fetchSalesReports(),
      ]);
      state = state.copyWith(
        orders: results[0] as List<OrderModel>,
        notifications: results[1] as List<AdminNotificationModel>,
        report: results[2] as SalesReportModel,
      );
    } catch (_) {}
  }

  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required String status,
    String? adminNote,
    String? whatsappConfirmationStatus,
  }) async {
    final updated = await _ref.read(adminRepositoryProvider).updateOrderStatus(
          orderId: orderId,
          status: status,
          adminNote: adminNote,
          whatsappConfirmationStatus: whatsappConfirmationStatus,
        );
    final updatedList = state.orders
        .map((o) => o.orderId == orderId ? updated : o)
        .toList();
    state = state.copyWith(orders: updatedList);
    // Refresh sales KPIs in background
    _ref.read(adminRepositoryProvider).fetchSalesReports().then((report) {
      state = state.copyWith(report: report);
    }).catchError((_) {});
    return updated;
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _ref
        .read(adminRepositoryProvider)
        .markNotificationRead(notificationId);
    state = state.copyWith(
      notifications: state.notifications
          .map(
            (n) => n.notificationId == notificationId
                ? n.copyWith(isRead: true)
                : n,
          )
          .toList(),
    );
  }

  Future<void> markAllNotificationsRead() async {
    await _ref.read(adminRepositoryProvider).markAllNotificationsRead();
    state = state.copyWith(
      notifications:
          state.notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
  }

  Future<void> refreshProducts() async {
    final productRepo = _ref.read(productRepositoryProvider);
    final products = await productRepo.fetchProducts(includeInactive: true);
    final categories = await productRepo.fetchCategories(includeInactive: true);
    state = state.copyWith(products: products, categories: categories);
  }

  Future<void> refreshCustomers() async {
    final customers = await _ref.read(adminRepositoryProvider).fetchCustomers();
    state = state.copyWith(customers: customers);
  }
}

final adminDashboardProvider =
    StateNotifierProvider<AdminDashboardNotifier, AdminDashboardState>(
  (ref) => AdminDashboardNotifier(ref),
);
