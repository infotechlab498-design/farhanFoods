import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class FoodImageView extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit fit;
  final String? fallbackLabel;

  const FoodImageView({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.fallbackLabel,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(12);
    final cleaned = imageUrl.trim();

    Widget placeholder() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.softSand,
              AppColors.goldenAccent.withValues(alpha: 0.28),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.soup_kitchen_rounded,
                size: (height != null && height! < 70) ? 24 : 36,
                color: AppColors.deepBurgundy.withValues(alpha: 0.7),
              ),
              if (fallbackLabel != null &&
                  (height == null || height! >= 95)) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    fallbackLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepBurgundy,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: cleaned.isEmpty
          ? placeholder()
          : CachedNetworkImage(
              imageUrl: cleaned,
              width: width,
              height: height,
              fit: fit,
              placeholder: (_, __) => Container(
                width: width,
                height: height,
                color: AppColors.softSand,
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepBurgundy,
                    ),
                  ),
                ),
              ),
              errorWidget: (_, __, ___) => placeholder(),
            ),
    );
  }
}
