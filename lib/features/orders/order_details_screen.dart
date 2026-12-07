import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/map_preview_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/order_model.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;
  final OrderModel? initialOrder;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  OrderModel? _order;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
    _fetchLatest();
  }

  Future<void> _fetchLatest() async {
    setState(() {
      _loading = _order == null;
      _error = null;
    });
    try {
      final fetched = await ref
          .read(orderRepositoryProvider)
          .fetchOrderDetails(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = fetched;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _order == null ? ErrorMapper.toUserMessage(e) : null;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final currency = settings.currency;

    if (_loading && _order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const LoadingView(message: 'Loading order details...'),
      );
    }

    if (_error != null && _order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: ErrorStateView(message: _error!, onRetry: _fetchLatest),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const EmptyStateView(
          icon: Icons.receipt_long_outlined,
          title: 'Order Not Found',
          subtitle: 'We could not load this order.',
        ),
      );
    }

    final order = _order!;
    const timelineSteps = [
      AppConstants.statusPending,
      AppConstants.statusAccepted,
      AppConstants.statusPreparing,
      AppConstants.statusReady,
      AppConstants.statusOutForDelivery,
      AppConstants.statusDelivered,
    ];
    final currentIndex = timelineSteps.indexWhere(
      (s) => s.toLowerCase() == order.status.toLowerCase(),
    );
    final isCancelled =
        order.status.toLowerCase() == AppConstants.statusCancelled.toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Order Details'),
        actions: [
          IconButton(
            tooltip: 'Refresh Status',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _fetchLatest,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.deepBurgundy,
        onRefresh: _fetchLatest,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Order #${order.orderId}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        StatusBadge(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      CurrencyFormatter.formatDateTime(order.createdAt),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedText,
                      ),
                    ),
                    if (order.adminNote.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.softSand,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Restaurant Note: ${order.adminNote}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Order Status Timeline
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Status Timeline',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (isCancelled)
                      const Row(
                        children: [
                          Icon(
                            Icons.cancel_rounded,
                            color: AppColors.errorRed,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'This order was cancelled.',
                            style: TextStyle(
                              color: AppColors.errorRed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    else
                      ...List.generate(timelineSteps.length, (i) {
                        final done = currentIndex >= i;
                        final step = timelineSteps[i];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 20,
                                  color: done
                                      ? AppColors.successGreen
                                      : Colors.grey.shade400,
                                ),
                                if (i < timelineSteps.length - 1)
                                  Container(
                                    width: 2,
                                    height: 20,
                                    color: done
                                        ? AppColors.successGreen
                                        : Colors.grey.shade300,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 10),
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Text(
                                step,
                                style: TextStyle(
                                  fontWeight:
                                      done ? FontWeight.w700 : FontWeight.w500,
                                  color: done
                                      ? AppColors.darkText
                                      : AppColors.mutedText,
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Items',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.productNameSnapshot} (${item.portion}) × ${item.quantity}',
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                            Text(
                              CurrencyFormatter.format(
                                item.itemTotal,
                                currency: currency,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text(
                          CurrencyFormatter.format(
                            order.subtotal,
                            currency: currency,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Delivery Fee'),
                        Text(
                          CurrencyFormatter.format(
                            order.deliveryFee,
                            currency: currency,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                            order.total,
                            currency: currency,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            color: AppColors.deepBurgundy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            MapPreviewCard(
              latitude: order.latitude,
              longitude: order.longitude,
              addressText: order.deliveryAddress,
              onOpenMap: () => ref.read(whatsappServiceProvider).openGoogleMaps(
                    latitude: order.latitude,
                    longitude: order.longitude,
                    addressFallback: order.deliveryAddress,
                  ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Contact Restaurant on WhatsApp',
              icon: Icons.chat_rounded,
              backgroundColor: AppColors.whatsAppGreen,
              onPressed: () async {
                if (settings.whatsappNumber.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Restaurant WhatsApp number is not configured yet.',
                      ),
                    ),
                  );
                  return;
                }
                final ok = await ref
                    .read(whatsappServiceProvider)
                    .openOrderInWhatsApp(
                      order: order,
                      restaurantPhone: settings.whatsappNumber,
                      restaurantName: settings.restaurantName,
                      currency: settings.currency,
                    );
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('WhatsApp is not available on this device.'),
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
