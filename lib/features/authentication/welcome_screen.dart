import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/env_config.dart';
import '../../core/routing/app_router.dart';
import '../../core/widgets/farhan_brand_logo.dart';
import '../../core/widgets/primary_button.dart';
import '../../services/auth_service.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firebaseError = ref.watch(firebaseInitErrorProvider);
    final isSetupComplete =
        AuthService.isFirebaseAvailable && EnvConfig.isAppsScriptConfigured;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 40,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const Spacer(flex: 1),
                    const FarhanBrandLogo(
                      iconSize: 44,
                      titleSize: 34,
                      showTagline: true,
                    ),
                    const SizedBox(height: 28),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.deepBurgundy,
                            AppColors.restaurantRed,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.deepBurgundy.withOpacity(0.22),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.goldenAccent.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.rice_bowl_rounded,
                              size: 56,
                              color: AppColors.goldenAccent,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Fresh Desi Food, Delivered Hot',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Paya, Nehari, Kofta Chany, Daal Chawal & more — cooked fresh every day at Farhan Foods.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.white.withOpacity(0.88),
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isSetupComplete || firebaseError != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warningAmber.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.warningAmber.withOpacity(0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.warningAmber,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                firebaseError ??
                                    'Complete Firebase (flutterfire configure) and APPS_SCRIPT_BASE_URL in .env to enable live authentication and ordering.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.darkText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(flex: 2),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Sign In',
                      onPressed: () => context.push(AppRoutes.signIn),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => context.push(AppRoutes.signUp),
                      child: const Text('Create Account'),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
