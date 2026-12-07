import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/map_preview_card.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/order_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class AdminOrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;
  final OrderModel? initialOrder;

  const AdminOrderDetailsScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  ConsumerState<AdminOrderDetailsScreen> createState() =>
      _AdminOrderDetailsScreenState();
}

class _AdminOrderDetailsScreenState
    extends ConsumerState<AdminOrderDetailsScreen> {
  OrderModel? _order;
  bool _loading = false;
  bool _updating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
    _fetchOrder();
  }

  Future<void> _fetchOrder() async {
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

  Future<void> _updateStatus(
    String newStatus, {
    String? adminNote,
    String? whatsappConfirmationStatus,
  }) async {
    setState(() => _updating = true);
    try {
      final updated =
          await ref.read(adminDashboardProvider.notifier).updateOrderStatus(
                orderId: widget.orderId,
                status: newStatus,
                adminNote: adminNote,
                whatsappConfirmationStatus: whatsappConfirmationStatus,
              );
      if (!mounted) return;
      setState(() {
        _order = updated;
        _updating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order #${updated.orderId} updated to $newStatus.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _updating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _rejectWithReason() async {
    final reasonCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Order'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reasonCtrl,
            maxLines: 2,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Rejection reason is required' : null,
            decoration: const InputDecoration(
              labelText: 'Rejection Reason',
              hintText: 'e.g. Out of stock or outside delivery zone',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              minimumSize: const Size(110, 42),
            ),
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx, reasonCtrl.text.trim());
            },
            child: const Text('Reject Order'),
          ),
        ],
      ),
    );

    if (reason != null && reason.isNotEmpty) {
      await _updateStatus(AppConstants.statusCancelled, adminNote: reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(settingsProvider).currency;

    if (_loading && _order == null) {
      return const LoadingView(message: 'Loading order details...');
    }
    if (_error != null && _order == null) {
      return ErrorStateView(message: _error!, onRetry: _fetchOrder);
    }

    if (_order == null) {
      return const EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: 'Order Not Found',
        subtitle: 'This order could not be loaded.',
      );
    }

    final order = _order!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      StatusBadge(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Customer: ${order.customerName}'),
                  Text('Phone: ${order.customerPhone}'),
                  Text(
                    'Placed: ${CurrencyFormatter.formatDateTime(order.createdAt)}',
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        'WhatsApp Status: ',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(order.whatsappConfirmationStatus),
                      const Spacer(),
                      if (order.whatsappConfirmationStatus !=
                          AppConstants.whatsappConfirmedByAdmin)
                        TextButton(
                          onPressed: _updating
                              ? null
                              : () => _updateStatus(
                                    order.status,
                                    whatsappConfirmationStatus:
                                        AppConstants.whatsappConfirmedByAdmin,
                                  ),
                          child: const Text('Mark Confirmed'),
                        ),
                    ],
                  ),
                  if (order.adminNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Note: ${order.adminNote}',
                        style: const TextStyle(
                          color: AppColors.errorRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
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
                    'Order Items',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...order.items.map(
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${i.productNameSnapshot} (${i.portion}) × ${i.quantity}',
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(
                              i.itemTotal,
                              currency: currency,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w600),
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
          const Text(
            'Admin Order Actions',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (_updating)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: AppColors.deepBurgundy),
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (order.status == AppConstants.statusPending) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.successGreen,
                      minimumSize: const Size(150, 44),
                    ),
                    onPressed: () => _updateStatus(AppConstants.statusAccepted),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Accept Order'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.errorRed,
                      minimumSize: const Size(150, 44),
                    ),
                    onPressed: _rejectWithReason,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Reject Order'),
                  ),
                ],
                _StatusActionBtn(
                  label: 'Mark Preparing',
                  color: AppColors.purplePreparing,
                  onTap: order.status == AppConstants.statusPreparing
                      ? null
                      : () => _updateStatus(AppConstants.statusPreparing),
                ),
                _StatusActionBtn(
                  label: 'Mark Ready',
                  color: AppColors.warningAmber,
                  onTap: order.status == AppConstants.statusReady
                      ? null
                      : () => _updateStatus(AppConstants.statusReady),
                ),
                _StatusActionBtn(
                  label: 'Out for Delivery',
                  color: AppColors.infoBlue,
                  onTap: order.status == AppConstants.statusOutForDelivery
                      ? null
                      : () => _updateStatus(AppConstants.statusOutForDelivery),
                ),
                _StatusActionBtn(
                  label: 'Mark Delivered',
                  color: AppColors.successGreen,
                  onTap: order.status == AppConstants.statusDelivered
                      ? null
                      : () => _updateStatus(AppConstants.statusDelivered),
                ),
                if (order.status != AppConstants.statusCancelled &&
                    order.status != AppConstants.statusDelivered)
                  _StatusActionBtn(
                    label: 'Cancel Order',
                    color: AppColors.errorRed,
                    onTap: _rejectWithReason,
                  ),
              ],
            ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _StatusActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _StatusActionBtn({
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(140, 42),
        side: BorderSide(color: onTap == null ? Colors.grey.shade300 : color),
        foregroundColor: onTap == null ? Colors.grey : color,
      ),
      child: Text(label),
    );
  }
}
