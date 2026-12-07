import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/order_model.dart';
import '../../models/user_profile_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class AdminCustomersScreen extends ConsumerStatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  ConsumerState<AdminCustomersScreen> createState() =>
      _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends ConsumerState<AdminCustomersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleCustomerActive(UserProfileModel c, bool active) async {
    try {
      await ref.read(adminRepositoryProvider).setCustomerActive(
            customerId: c.customerId,
            isActive: active,
          );
      await ref.read(adminDashboardProvider.notifier).refreshCustomers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _viewCustomerDetails(UserProfileModel customer) async {
    final currency = ref.read(settingsProvider).currency;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => FutureBuilder<List<OrderModel>>(
        future: ref
            .read(adminRepositoryProvider)
            .fetchCustomerOrderHistory(customer.customerId),
        builder: (ctx, snapshot) {
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.7,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'ID: ${customer.customerId} · ${customer.email} · ${customer.phone}',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Total Orders: ${customer.totalOrders} · Total Spending: ${CurrencyFormatter.format(customer.totalSpending, currency: currency)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepBurgundy,
                    ),
                  ),
                  const Divider(height: 22),
                  const Text(
                    'Order History',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: snapshot.connectionState == ConnectionState.waiting
                        ? const LoadingView(message: 'Loading order history...')
                        : snapshot.hasError
                            ? ErrorStateView(
                                message: ErrorMapper.toUserMessage(
                                  snapshot.error!,
                                ),
                              )
                            : (snapshot.data ?? []).isEmpty
                                ? const Center(
                                    child: Text(
                                      'No orders placed by this customer yet.',
                                      style:
                                          TextStyle(color: AppColors.mutedText),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: snapshot.data!.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (_, idx) {
                                      final o = snapshot.data![idx];
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text('#${o.orderId}'),
                                        subtitle: Text(
                                          CurrencyFormatter.formatDateTime(
                                            o.createdAt,
                                          ),
                                        ),
                                        trailing: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              CurrencyFormatter.format(
                                                o.total,
                                                currency: currency,
                                              ),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            StatusBadge(
                                              status: o.status,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminDashboardProvider);
    final currency = ref.watch(settingsProvider).currency;
    final query = _searchCtrl.text.trim().toLowerCase();

    final customers = adminState.customers.where((c) {
      if (query.isEmpty) return true;
      return c.name.toLowerCase().contains(query) ||
          c.email.toLowerCase().contains(query) ||
          c.phone.toLowerCase().contains(query) ||
          c.customerId.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search customers by name, email, or phone...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: adminState.isLoading && adminState.customers.isEmpty
              ? const LoadingView(message: 'Loading customers...')
              : customers.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.people_outline_rounded,
                      title: 'No Customers Found',
                      subtitle:
                          'Registered customers will appear here once they sign up.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: customers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final c = customers[idx];
                        return Card(
                          child: ListTile(
                            onTap: () => _viewCustomerDetails(c),
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.deepBurgundy.withValues(alpha: 0.12),
                              child: Text(
                                c.name.isNotEmpty
                                    ? c.name[0].toUpperCase()
                                    : 'C',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepBurgundy,
                                ),
                              ),
                            ),
                            title: Text(
                              '${c.name} (${c.customerId})',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${c.email} · ${c.phone}\nJoined ${CurrencyFormatter.formatDateTime(c.createdAt)} · ${c.totalOrders} orders · ${CurrencyFormatter.format(c.totalSpending, currency: currency)}',
                            ),
                            isThreeLine: true,
                            trailing: Switch(
                              value: c.isActive,
                              activeThumbColor: AppColors.successGreen,
                              onChanged: (v) => _toggleCustomerActive(c, v),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
