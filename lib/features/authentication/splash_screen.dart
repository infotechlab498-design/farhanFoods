import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/farhan_brand_logo.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3E0F0E),
              AppColors.deepBurgundy,
              Color(0xFF24120D),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Subtle decorative food-inspired radial glow
              Positioned(
                top: -80,
                right: -60,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.goldenAccent.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -50,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.restaurantRed.withValues(alpha: 0.28),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FarhanBrandLogo(
                      lightOnDark: true,
                      iconSize: 48,
                      titleSize: 36,
                      showTagline: true,
                    ),
                    const SizedBox(height: 48),
                    if (authState.status == AuthStatus.initializing)
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.8,
                          color: AppColors.goldenAccent,
                        ),
                      ),
                  ],
                ),
              ),
              const Positioned(
                bottom: 28,
                left: 0,
                right: 0,
                child: Text(
                  'Authentic Pakistani Cuisine',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
