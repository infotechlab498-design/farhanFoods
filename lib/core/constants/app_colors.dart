import 'package:flutter/material.dart';

/// Farhan Foods brand palette aligned with Pakistani culinary heritage.
class AppColors {
  AppColors._();

  static const Color deepBurgundy = Color(0xFF6F1D1B);
  static const Color restaurantRed = Color(0xFF8F2D2D);
  static const Color warmCream = Color(0xFFFFF7EC);
  static const Color softSand = Color(0xFFF7EBDC);
  static const Color goldenAccent = Color(0xFFF4B942);
  static const Color darkText = Color(0xFF241F1C);
  static const Color mutedText = Color(0xFF6E625B);
  static const Color borderLight = Color(0xFFE8DDD0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color successGreen = Color(0xFF198754);
  static const Color whatsAppGreen = Color(0xFF25D366);
  static const Color errorRed = Color(0xFFDC3545);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color infoBlue = Color(0xFF0D6EFD);
  static const Color purplePreparing = Color(0xFF6F42C1);

  static Color statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return warningAmber.withValues(alpha: 0.14);
      case 'accepted':
        return infoBlue.withValues(alpha: 0.14);
      case 'preparing':
        return purplePreparing.withValues(alpha: 0.14);
      case 'ready':
        return goldenAccent.withValues(alpha: 0.22);
      case 'out for delivery':
        return const Color(0xFF0EA5E9).withValues(alpha: 0.15);
      case 'delivered':
        return successGreen.withValues(alpha: 0.14);
      case 'cancelled':
      case 'rejected':
        return errorRed.withValues(alpha: 0.14);
      default:
        return mutedText.withValues(alpha: 0.12);
    }
  }

  static Color statusForeground(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFB45309);
      case 'accepted':
        return infoBlue;
      case 'preparing':
        return purplePreparing;
      case 'ready':
        return const Color(0xFF9A6700);
      case 'out for delivery':
        return const Color(0xFF0369A1);
      case 'delivered':
        return successGreen;
      case 'cancelled':
      case 'rejected':
        return errorRed;
      default:
        return mutedText;
    }
  }
}
