import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class FarhanBrandLogo extends StatelessWidget {
  final bool lightOnDark;
  final double iconSize;
  final double titleSize;
  final bool showTagline;

  const FarhanBrandLogo({
    super.key,
    this.lightOnDark = false,
    this.iconSize = 38,
    this.titleSize = 28,
    this.showTagline = false,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor =
        lightOnDark ? AppColors.goldenAccent : AppColors.deepBurgundy;
    final crestColor = lightOnDark ? AppColors.white : AppColors.deepBurgundy;
    final subtitleColor = lightOnDark
        ? AppColors.white.withValues(alpha: 0.9)
        : AppColors.mutedText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(iconSize * 0.24),
          decoration: BoxDecoration(
            color: lightOnDark
                ? AppColors.white.withValues(alpha: 0.14)
                : AppColors.deepBurgundy.withValues(alpha: 0.08),
            shape: BoxShape.circle,
            border: Border.all(
              color: crestColor.withValues(alpha: 0.25),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.restaurant_menu_rounded,
            size: iconSize,
            color: crestColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Farhan Foods',
          style: GoogleFonts.playfairDisplay(
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
            color: primaryColor,
            letterSpacing: 0.4,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 4),
          Text(
            'Good Food · Good Mood',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: subtitleColor,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ],
    );
  }
}
