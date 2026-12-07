import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  String _selectedTab = 'New Orders';

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminDashboardProvider);
    final currency = ref.watch(settingsProvider).currency;

    final filtered = adminState.orders.where((o) {
      if (_selectedTab == 'New Orders') {
        return o.status.toLowerCase() == AppConstants.statusPending.toLowerCase();
      }
      return o.status.toLowerCase() == _selectedTab.toLowerCase();
    }).toList();

    return Column(
      children: [
        Container(
          color: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.adminOrderFilterTabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final tab = AppConstants.adminOrderFilterTabs[idx];
                final selected = _selectedTab == tab;
                return ChoiceChip(
                  label: Text(tab),
                  selected: selected,
                  selectedColor: AppColors.deepBurgundy,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.white : AppColors.darkText,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) => setState(() => _selectedTab = tab),
                );
              },
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.deepBurgundy,
            onRefresh: () => ref
                .read(adminDashboardProvider.notifier)
                .refreshOrdersAndNotifications(),
            child: adminState.isLoading && adminState.orders.isEmpty
                ? const LoadingView(message: 'Loading orders...')
                : filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.inbox_outlined,
                        title: 'No $_selectedTab',
                        subtitle:
                            'Orders matching "$_selectedTab" will appear here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final order = filtered[idx];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '#${order.orderId}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            StatusBadge(status: order.status),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          '${order.customerName} · ${order.customerPhone}',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${CurrencyFormatter.formatShortTime(order.createdAt)} · ${order.items.length} item(s)',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.format(
                                          order.total,
                                          currency: currency,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15.5,
                                          color: AppColors.deepBurgundy,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          minimumSize: const Size(76, 34),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                        ),
                                        onPressed: () => context.push(
                                          '${AppRoutes.adminOrderDetails}/${order.orderId}',
                                          extra: order,
                                        ),
                                        child: const Text('View'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ),
      ],
    );
  }
}
