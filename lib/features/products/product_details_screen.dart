import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/food_image_view.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/state_views.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;
  final ProductModel? initialProduct;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  ProductModel? _product;
  bool _isLoading = false;
  String? _error;

  String? _selectedPortion;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _product = widget.initialProduct;
    if (_product == null) {
      _loadDetails();
    } else {
      _initDefaultPortion(_product!);
    }
  }

  void _initDefaultPortion(ProductModel product) {
    if (product.hasPortion(AppConstants.portionHalf)) {
      _selectedPortion = AppConstants.portionHalf;
    } else if (product.hasPortion(AppConstants.portionFull)) {
      _selectedPortion = AppConstants.portionFull;
    }
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final fetched = await ref
          .read(productRepositoryProvider)
          .fetchProductDetails(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = fetched;
        _initDefaultPortion(fetched);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ErrorMapper.toUserMessage(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _addToCart(ProductModel product) async {
    if (!product.isOrderable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This dish is currently unavailable.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }
    if (_selectedPortion == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Half or Full portion first.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    await ref.read(cartProvider.notifier).addItem(
          product: product,
          portion: _selectedPortion!,
          quantity: _quantity,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added $_quantity × ${product.name} ($_selectedPortion) to cart',
        ),
        action: SnackBarAction(
          label: 'View Cart',
          textColor: AppColors.goldenAccent,
          onPressed: () => context.push(AppRoutes.cart),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(settingsProvider).currency;

    if (_isLoading && _product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const LoadingView(message: 'Loading dish details...'),
      );
    }

    if (_error != null && _product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorStateView(message: _error!, onRetry: _loadDetails),
      );
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateView(
          icon: Icons.no_food_rounded,
          title: 'Product Unavailable',
          subtitle: 'This dish could not be found.',
        ),
      );
    }

    final product = _product!;
    final unitPrice = _selectedPortion != null
        ? product.priceForPortion(_selectedPortion!)
        : 0.0;
    final totalPrice = unitPrice * _quantity;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.deepBurgundy,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.45),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.white,
                    size: 18,
                  ),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FoodImageView(
                    imageUrl: product.imageUrl,
                    borderRadius: BorderRadius.zero,
                    fallbackLabel: product.name,
                  ),
                  if (!product.isOrderable)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Currently Unavailable',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.warmCream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.deepBurgundy.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(
                            color: AppColors.deepBurgundy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: product.isOrderable
                              ? AppColors.successGreen.withOpacity(0.12)
                              : AppColors.errorRed.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          product.isOrderable ? 'Available' : 'Unavailable',
                          style: TextStyle(
                            color: product.isOrderable
                                ? AppColors.successGreen
                                : AppColors.errorRed,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description.isNotEmpty
                        ? product.description
                        : 'Traditional Pakistani taste prepared fresh with authentic spices.',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Select Portion',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (product.hasPortion(AppConstants.portionHalf))
                        Expanded(
                          child: _PortionCard(
                            label: AppConstants.portionHalf,
                            priceText: CurrencyFormatter.format(
                              product.halfPrice,
                              currency: currency,
                            ),
                            isSelected:
                                _selectedPortion == AppConstants.portionHalf,
                            onTap: () => setState(
                              () =>
                                  _selectedPortion = AppConstants.portionHalf,
                            ),
                          ),
                        ),
                      if (product.hasPortion(AppConstants.portionHalf) &&
                          product.hasPortion(AppConstants.portionFull))
                        const SizedBox(width: 12),
                      if (product.hasPortion(AppConstants.portionFull))
                        Expanded(
                          child: _PortionCard(
                            label: AppConstants.portionFull,
                            priceText: CurrencyFormatter.format(
                              product.fullPrice,
                              currency: currency,
                            ),
                            isSelected:
                                _selectedPortion == AppConstants.portionFull,
                            onTap: () => setState(
                              () =>
                                  _selectedPortion = AppConstants.portionFull,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _QtyStepButton(
                        icon: Icons.remove_rounded,
                        onTap: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _QtyStepButton(
                        icon: Icons.add_rounded,
                        onTap: () => setState(() => _quantity++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: Text(
                      'Total: ${CurrencyFormatter.format(totalPrice, currency: currency)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepBurgundy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: product.isOrderable
                        ? 'Add to Cart'
                        : 'Currently Unavailable',
                    icon: Icons.shopping_bag_outlined,
                    onPressed: product.isOrderable
                        ? () => _addToCart(product)
                        : null,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PortionCard extends StatelessWidget {
  final String label;
  final String priceText;
  final bool isSelected;
  final VoidCallback onTap;

  const _PortionCard({
    required this.label,
    required this.priceText,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.deepBurgundy.withOpacity(0.08)
              : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.deepBurgundy : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.deepBurgundy : AppColors.darkText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              priceText,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.deepBurgundy : AppColors.darkText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyStepButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: onTap == null ? Colors.grey.shade400 : AppColors.deepBurgundy,
          ),
        ),
      ),
    );
  }
}
