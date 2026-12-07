import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../constants/app_colors.dart';
import '../utils/currency_formatter.dart';
import 'food_image_view.dart';

class ProductGridCard extends StatelessWidget {
  final ProductModel product;
  final String currency;
  final VoidCallback onTap;

  const ProductGridCard({
    super.key,
    required this.product,
    this.currency = 'Rs.',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final available = product.isOrderable;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                FoodImageView(
                  imageUrl: product.imageUrl,
                  height: 118,
                  width: double.infinity,
                  borderRadius: BorderRadius.zero,
                  fallbackLabel: product.name,
                ),
                if (!available)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.45),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Unavailable',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (product.isFeatured && available)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldenAccent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Popular',
                        style: TextStyle(
                          color: AppColors.darkText,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.formatRange(
                      product.halfPrice,
                      product.fullPrice,
                      currency: currency,
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBurgundy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductListCard extends StatelessWidget {
  final ProductModel product;
  final String currency;
  final VoidCallback onTap;

  const ProductListCard({
    super.key,
    required this.product,
    this.currency = 'Rs.',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final available = product.isOrderable;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              FoodImageView(
                imageUrl: product.imageUrl,
                width: 82,
                height: 82,
                borderRadius: BorderRadius.circular(12),
                fallbackLabel: product.name,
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
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!available)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorRed.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Unavailable',
                              style: TextStyle(
                                color: AppColors.errorRed,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      product.description.isNotEmpty
                          ? product.description
                          : product.category,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.halfPrice > 0 && product.fullPrice > 0
                                ? 'Half ${CurrencyFormatter.format(product.halfPrice, currency: currency)} · Full ${CurrencyFormatter.format(product.fullPrice, currency: currency)}'
                                : CurrencyFormatter.formatRange(
                                    product.halfPrice,
                                    product.fullPrice,
                                    currency: currency,
                                  ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepBurgundy,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: available
                                ? AppColors.deepBurgundy
                                : AppColors.mutedText.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            available ? 'Details' : 'View',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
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
      ),
    );
  }
}
