import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/menu_provider.dart';
import '../../providers/orders_provider.dart';

class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(myOrdersProvider.notifier).loadOrders());
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(myOrdersProvider);
    final currency = ref.watch(settingsProvider).currency;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(title: const Text('My Orders')),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.customerFilterStatuses.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final status = AppConstants.customerFilterStatuses[idx];
                final selected = ordersState.selectedStatus == status;
                return ChoiceChip(
                  label: Text(status),
                  selected: selected,
                  selectedColor: AppColors.deepBurgundy,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.white : AppColors.darkText,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => ref
                      .read(myOrdersProvider.notifier)
                      .setStatusFilter(status),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.deepBurgundy,
              onRefresh: () => ref.read(myOrdersProvider.notifier).loadOrders(),
              child: ordersState.isLoading && ordersState.orders.isEmpty
                  ? const LoadingView(message: 'Loading your orders...')
                  : ordersState.errorMessage != null &&
                          ordersState.orders.isEmpty
                      ? ErrorStateView(
                          message: ordersState.errorMessage!,
                          onRetry: () =>
                              ref.read(myOrdersProvider.notifier).loadOrders(),
                        )
                      : ordersState.filteredOrders.isEmpty
                          ? EmptyStateView(
                              icon: Icons.receipt_long_outlined,
                              title: 'No Orders Yet',
                              subtitle: ordersState.selectedStatus == 'All'
                                  ? 'Place your first Farhan Foods order today!'
                                  : 'No ${ordersState.selectedStatus} orders found.',
                              actionLabel: 'Browse Menu',
                              onAction: () => context.go(AppRoutes.home),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: ordersState.filteredOrders.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final order = ordersState.filteredOrders[idx];
                                return Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => context.push(
                                      '${AppRoutes.orderDetails}/${order.orderId}',
                                      extra: order,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '#${order.orderId}',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              StatusBadge(status: order.status),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            CurrencyFormatter.formatDateTime(
                                              order.createdAt,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppColors.mutedText,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                CurrencyFormatter.format(
                                                  order.total,
                                                  currency: currency,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.deepBurgundy,
                                                ),
                                              ),
                                              const Row(
                                                children: [
                                                  Text(
                                                    'View Details',
                                                    style: TextStyle(
                                                      color:
                                                          AppColors.deepBurgundy,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  SizedBox(width: 4),
                                                  Icon(
                                                    Icons.arrow_forward_ios_rounded,
                                                    size: 13,
                                                    color:
                                                        AppColors.deepBurgundy,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}
