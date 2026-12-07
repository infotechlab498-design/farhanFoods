import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/whatsapp_message_builder.dart';
import '../../core/widgets/food_image_view.dart';
import '../../core/widgets/map_preview_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/service_providers.dart';

class OrderConfirmationScreen extends ConsumerStatefulWidget {
  const OrderConfirmationScreen({super.key});

  @override
  ConsumerState<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState
    extends ConsumerState<OrderConfirmationScreen> {
  // Stable per checkout screen instance so rapid repeated taps send the same
  // idempotencyKey and backend returns the single saved order instead of duplicates.
  late final String _idempotencyKey;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
  }

  Future<void> _placeOrder() async {
    if (_submitting) return;
    final cart = ref.read(cartProvider);
    final draft = cart.addressDraft;

    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty.')),
      );
      return;
    }

    if (draft == null || !draft.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid delivery address first.'),
        ),
      );
      context.pop();
      return;
    }

    setState(() => _submitting = true);
    try {
      final createdOrder = await ref.read(orderRepositoryProvider).createOrder(
            idempotencyKey: _idempotencyKey,
            customerName: draft.customerName,
            customerPhone: draft.phone,
            deliveryAddress: draft.fullAddress,
            latitude: draft.latitude,
            longitude: draft.longitude,
            items: cart.items,
          );

      // Order is verified & saved in Google Sheets; now update local history & clear cart.
      ref.read(myOrdersProvider.notifier).prependOrder(createdOrder);
      await ref.read(cartProvider.notifier).clearCart();

      if (!mounted) return;
      context.go(AppRoutes.orderSuccess, extra: createdOrder);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final settings = ref.watch(settingsProvider);
    final grandTotal = ref.watch(cartGrandTotalProvider);
    final draft = cart.addressDraft;
    final currency = settings.currency;

    final mapsUrl = WhatsAppMessageBuilder.googleMapsUrl(
      draft?.latitude,
      draft?.longitude,
      addressFallback: draft?.fullAddress,
    );

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(title: const Text('Confirm Order')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Items',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cart.items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, idx) {
                  final item = cart.items[idx];
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        FoodImageView(
                          imageUrl: item.product.imageUrl,
                          width: 48,
                          height: 48,
                          borderRadius: BorderRadius.circular(10),
                          fallbackLabel: item.product.name,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.product.name} (${item.portion})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Qty ${item.quantity} × ${CurrencyFormatter.format(item.unitPrice, currency: currency)}',
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                            item.itemTotal,
                            currency: currency,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _RowLine(
                      label: 'Subtotal',
                      value: CurrencyFormatter.format(
                        cart.subtotal,
                        currency: currency,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _RowLine(
                      label: 'Delivery Fee',
                      value: CurrencyFormatter.format(
                        settings.deliveryFee,
                        currency: currency,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(),
                    ),
                    _RowLine(
                      label: 'Grand Total',
                      value: CurrencyFormatter.format(
                        grandTotal,
                        currency: currency,
                      ),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Delivery Location',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text(
                    'Change',
                    style: TextStyle(
                      color: AppColors.deepBurgundy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (draft != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${draft.customerName} · ${draft.phone}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        draft.fullAddress,
                        style: const TextStyle(
                          color: AppColors.darkText,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Map link: $mapsUrl',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.infoBlue,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      MapPreviewCard(
                        latitude: draft.latitude,
                        longitude: draft.longitude,
                        addressText: '',
                        onOpenMap: () =>
                            ref.read(whatsappServiceProvider).openGoogleMaps(
                                  latitude: draft.latitude,
                                  longitude: draft.longitude,
                                  addressFallback: draft.fullAddress,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Place Order',
              isLoading: _submitting,
              onPressed: _placeOrder,
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Your order is saved securely before opening WhatsApp.',
                style: TextStyle(fontSize: 12, color: AppColors.mutedText),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _RowLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 15.5 : 13.5,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: bold ? AppColors.darkText : AppColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 17.5 : 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: bold ? AppColors.deepBurgundy : AppColors.darkText,
          ),
        ),
      ],
    );
  }
}
