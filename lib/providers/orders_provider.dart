import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/app_exceptions.dart';
import '../models/order_model.dart';
import 'service_providers.dart';

class MyOrdersState {
  final List<OrderModel> orders;
  final String selectedStatus;
  final bool isLoading;
  final String? errorMessage;

  const MyOrdersState({
    this.orders = const [],
    this.selectedStatus = 'All',
    this.isLoading = false,
    this.errorMessage,
  });

  List<OrderModel> get filteredOrders {
    if (selectedStatus == 'All') return orders;
    return orders
        .where((o) => o.status.toLowerCase() == selectedStatus.toLowerCase())
        .toList();
  }

  MyOrdersState copyWith({
    List<OrderModel>? orders,
    String? selectedStatus,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MyOrdersState(
      orders: orders ?? this.orders,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class MyOrdersNotifier extends StateNotifier<MyOrdersState> {
  final Ref _ref;

  MyOrdersNotifier(this._ref) : super(const MyOrdersState());

  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _ref.read(orderRepositoryProvider).fetchMyOrders();
      state = state.copyWith(orders: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
    }
  }

  void setStatusFilter(String status) {
    state = state.copyWith(selectedStatus: status);
  }

  void prependOrder(OrderModel order) {
    state = state.copyWith(
      orders: [order, ...state.orders.where((o) => o.orderId != order.orderId)],
    );
  }
}

final myOrdersProvider = StateNotifierProvider<MyOrdersNotifier, MyOrdersState>(
  (ref) => MyOrdersNotifier(ref),
);
