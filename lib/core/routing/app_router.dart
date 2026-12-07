import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin_customers/admin_customers_screen.dart';
import '../../features/admin_dashboard/admin_dashboard_screen.dart';
import '../../features/admin_dashboard/admin_shell.dart';
import '../../features/admin_orders/admin_order_details_screen.dart';
import '../../features/admin_orders/admin_orders_screen.dart';
import '../../features/admin_products/add_edit_product_screen.dart';
import '../../features/admin_products/admin_products_screen.dart';
import '../../features/admin_reports/admin_reports_screen.dart';
import '../../features/admin_settings/admin_settings_screen.dart';
import '../../features/authentication/forgot_password_screen.dart';
import '../../features/authentication/sign_in_screen.dart';
import '../../features/authentication/sign_up_screen.dart';
import '../../features/authentication/splash_screen.dart';
import '../../features/authentication/welcome_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/delivery_address_screen.dart';
import '../../features/checkout/order_confirmation_screen.dart';
import '../../features/checkout/order_success_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/orders/my_orders_screen.dart';
import '../../features/orders/order_details_screen.dart';
import '../../features/products/product_details_screen.dart';
import '../../features/products/product_listing_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String forgotPassword = '/forgot-password';

  static const String home = '/home';
  static const String menu = '/menu';
  static const String productDetails = '/product';
  static const String cart = '/cart';
  static const String deliveryAddress = '/checkout/address';
  static const String orderConfirmation = '/checkout/confirm';
  static const String orderSuccess = '/checkout/success';
  static const String myOrders = '/orders';
  static const String orderDetails = '/orders/details';
  static const String profile = '/profile';

  static const String adminDashboard = '/admin';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetails = '/admin/orders/details';
  static const String adminProducts = '/admin/products';
  static const String adminAddProduct = '/admin/products/new';
  static const String adminEditProduct = '/admin/products/edit';
  static const String adminCustomers = '/admin/customers';
  static const String adminReports = '/admin/reports';
  static const String adminSettings = '/admin/settings';
}

class _AuthRouterRefreshNotifier extends ChangeNotifier {
  _AuthRouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (prev, next) {
      // Only trigger route re-evaluation when auth status or role changes
      if (prev?.status != next.status ||
          prev?.isAuthenticated != next.isAuthenticated ||
          prev?.isAdmin != next.isAdmin) {
        notifyListeners();
      }
    });
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final authState = ref.read(authProvider);
      final loc = state.matchedLocation;

      if (authState.status == AuthStatus.initializing) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      const publicRoutes = {
        AppRoutes.splash,
        AppRoutes.welcome,
        AppRoutes.signIn,
        AppRoutes.signUp,
        AppRoutes.forgotPassword,
      };

      if (!authState.isAuthenticated) {
        if (loc == AppRoutes.splash) return AppRoutes.welcome;
        return publicRoutes.contains(loc) ? null : AppRoutes.welcome;
      }

      // Authenticated user role-based routing guard
      final isAdmin = authState.isAdmin;

      if (publicRoutes.contains(loc)) {
        return isAdmin ? AppRoutes.adminDashboard : AppRoutes.home;
      }

      // Never allow non-admin customers to open any /admin route
      if (loc.startsWith('/admin') && !isAdmin) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, __) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (_, __) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),

      // Customer Experience
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.menu,
        builder: (_, state) {
          final category = state.uri.queryParameters['category'] ?? 'All';
          return ProductListingScreen(initialCategory: category);
        },
      ),
      GoRoute(
        path: '${AppRoutes.productDetails}/:id',
        builder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          final product = state.extra is ProductModel
              ? state.extra as ProductModel
              : null;
          return ProductDetailsScreen(productId: id, initialProduct: product);
        },
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.deliveryAddress,
        builder: (_, __) => const DeliveryAddressScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderConfirmation,
        builder: (_, __) => const OrderConfirmationScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderSuccess,
        builder: (_, state) {
          if (state.extra is OrderModel) {
            return OrderSuccessScreen(order: state.extra as OrderModel);
          }
          return const MyOrdersScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.myOrders,
        builder: (_, __) => const MyOrdersScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.orderDetails}/:orderId',
        builder: (_, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          final order =
              state.extra is OrderModel ? state.extra as OrderModel : null;
          return OrderDetailsScreen(orderId: orderId, initialOrder: order);
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (_, __) => const ProfileScreen(),
      ),

      // Admin Experience (Protected by Role-Based Redirect + Backend Verification)
      ShellRoute(
        builder: (_, state, child) => AdminShell(
          currentLocation: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.adminDashboard,
            builder: (_, __) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminOrders,
            builder: (_, __) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: '${AppRoutes.adminOrderDetails}/:orderId',
            builder: (_, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              final order = state.extra is OrderModel
                  ? state.extra as OrderModel
                  : null;
              return AdminOrderDetailsScreen(
                orderId: orderId,
                initialOrder: order,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.adminProducts,
            builder: (_, __) => const AdminProductsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminAddProduct,
            builder: (_, __) => const AddEditProductScreen(),
          ),
          GoRoute(
            path: '${AppRoutes.adminEditProduct}/:id',
            builder: (_, state) {
              final product = state.extra is ProductModel
                  ? state.extra as ProductModel
                  : null;
              return AddEditProductScreen(existingProduct: product);
            },
          ),
          GoRoute(
            path: AppRoutes.adminCustomers,
            builder: (_, __) => const AdminCustomersScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminReports,
            builder: (_, __) => const AdminReportsScreen(),
          ),
          GoRoute(
            path: AppRoutes.adminSettings,
            builder: (_, __) => const AdminSettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
