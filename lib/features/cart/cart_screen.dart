import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/food_image_view.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final settings = ref.watch(settingsProvider);
    final grandTotal = ref.watch(cartGrandTotalProvider);
    final currency = settings.currency;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Clear Cart',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear Cart?'),
                    content: const Text(
                      'Remove all items from your cart?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Clear',
                          style: TextStyle(color: AppColors.errorRed),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(cartProvider.notifier).clearCart();
                }
              },
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyStateView(
              icon: Icons.shopping_cart_outlined,
              title: 'Your Cart is Empty',
              subtitle:
                  'Explore Farhan Foods menu and add fresh Pakistani dishes to your cart.',
              actionLabel: 'Browse Menu',
              onAction: () => context.push(AppRoutes.menu),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = cart.items[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              FoodImageView(
                                imageUrl: item.product.imageUrl,
                                width: 68,
                                height: 68,
                                borderRadius: BorderRadius.circular(12),
                                fallbackLabel: item.product.name,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.product.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: AppColors.errorRed,
                                            size: 20,
                                          ),
                                          onPressed: () => ref
                                              .read(cartProvider.notifier)
                                              .removeItem(item.uniqueKey),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${item.portion} · ${CurrencyFormatter.format(item.unitPrice, currency: currency)} each',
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
                                        Row(
                                          children: [
                                            _MiniQtyBtn(
                                              icon: Icons.remove_rounded,
                                              onTap: () => ref
                                                  .read(cartProvider.notifier)
                                                  .updateQuantity(
                                                    item.uniqueKey,
                                                    item.quantity - 1,
                                                  ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                              ),
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            _MiniQtyBtn(
                                              icon: Icons.add_rounded,
                                              onTap: () => ref
                                                  .read(cartProvider.notifier)
                                                  .updateQuantity(
                                                    item.uniqueKey,
                                                    item.quantity + 1,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          CurrencyFormatter.format(
                                            item.itemTotal,
                                            currency: currency,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.deepBurgundy,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    MediaQuery.of(context).padding.bottom + 16,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    border: Border(
                      top: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Subtotal',
                        value: CurrencyFormatter.format(
                          cart.subtotal,
                          currency: currency,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'Delivery Fee',
                        value: CurrencyFormatter.format(
                          settings.deliveryFee,
                          currency: currency,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(),
                      ),
                      _SummaryRow(
                        label: 'Total',
                        value: CurrencyFormatter.format(
                          grandTotal,
                          currency: currency,
                        ),
                        isBold: true,
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Proceed to Order',
                        onPressed: () =>
                            context.push(AppRoutes.deliveryAddress),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _MiniQtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniQtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderLight),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.deepBurgundy),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isBold ? AppColors.darkText : AppColors.mutedText,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14.5,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: isBold ? AppColors.deepBurgundy : AppColors.darkText,
          ),
        ),
      ],
    );
  }
}
