import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/admin_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/customer_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/product_repository.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../services/whatsapp_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final localStorageServiceProvider =
    Provider<LocalStorageService>((ref) => LocalStorageService());

final locationServiceProvider =
    Provider<LocationService>((ref) => LocationService());

final whatsappServiceProvider =
    Provider<WhatsAppService>((ref) => WhatsAppService());

final apiServiceProvider = Provider<ApiService>(
  (ref) => ApiService(authService: ref.watch(authServiceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    authService: ref.watch(authServiceProvider),
    apiService: ref.watch(apiServiceProvider),
  ),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(
    apiService: ref.watch(apiServiceProvider),
    localStorage: ref.watch(localStorageServiceProvider),
  ),
);

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(apiService: ref.watch(apiServiceProvider)),
);

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(
    localStorage: ref.watch(localStorageServiceProvider),
  ),
);

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(apiService: ref.watch(apiServiceProvider)),
);
