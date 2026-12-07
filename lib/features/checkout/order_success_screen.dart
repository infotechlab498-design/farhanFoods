import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/whatsapp_message_builder.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/order_model.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class OrderSuccessScreen extends ConsumerStatefulWidget {
  final OrderModel order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  ConsumerState<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends ConsumerState<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;
  bool _openingWhatsApp = false;
  bool _showCopyFallback = false;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _scaleAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String _buildMessage() {
    final settings = ref.read(settingsProvider);
    return WhatsAppMessageBuilder.buildOrderMessage(
      order: widget.order,
      restaurantName: settings.restaurantName,
      currency: settings.currency,
    );
  }

  Future<void> _openWhatsApp() async {
    final settings = ref.read(settingsProvider);
    if (settings.whatsappNumber.trim().isEmpty) {
      setState(() => _showCopyFallback = true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Restaurant WhatsApp number is not set yet. You can copy your order message below.',
          ),
        ),
      );
      return;
    }

    setState(() => _openingWhatsApp = true);
    final launched = await ref.read(whatsappServiceProvider).openOrderInWhatsApp(
          order: widget.order,
          restaurantPhone: settings.whatsappNumber,
          restaurantName: settings.restaurantName,
          currency: settings.currency,
        );

    if (launched) {
      // Only marks WhatsAppConfirmationStatus as "Opened by Customer",
      // never "Confirmed" until admin confirms manually.
      ref
          .read(orderRepositoryProvider)
          .markWhatsAppOpened(widget.order.orderId)
          .catchError((_) {});
    } else {
      setState(() => _showCopyFallback = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'WhatsApp could not be opened. You can copy the order message below.',
            ),
          ),
        );
      }
    }

    if (mounted) setState(() => _openingWhatsApp = false);
  }

  Future<void> _copyOrderMessage() async {
    await Clipboard.setData(ClipboardData(text: _buildMessage()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order message copied to clipboard.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(settingsProvider).currency;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.white,
                        size: 56,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Order Placed!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your order has been saved. Send it on WhatsApp for quick restaurant communication.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedText, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Order ID',
                                style: TextStyle(color: AppColors.mutedText),
                              ),
                              Text(
                                '#${widget.order.orderId}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Order Total',
                                style: TextStyle(color: AppColors.mutedText),
                              ),
                              Text(
                                CurrencyFormatter.format(
                                  widget.order.total,
                                  currency: currency,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AppColors.deepBurgundy,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Status',
                                style: TextStyle(color: AppColors.mutedText),
                              ),
                              StatusBadge(status: widget.order.status),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: 'Open WhatsApp',
                    icon: Icons.chat_rounded,
                    backgroundColor: AppColors.whatsAppGreen,
                    isLoading: _openingWhatsApp,
                    onPressed: _openWhatsApp,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _copyOrderMessage,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(
                      _showCopyFallback
                          ? 'Copy Order Message (WhatsApp Fallback)'
                          : 'Copy Order Message',
                    ),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'View Order Details',
                    onPressed: () => context.push(
                      '${AppRoutes.orderDetails}/${widget.order.orderId}',
                      extra: widget.order,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.home),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        color: AppColors.deepBurgundy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
