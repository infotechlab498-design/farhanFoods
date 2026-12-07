import '../models/user_profile_model.dart';
import '../services/local_storage_service.dart';

class CustomerRepository {
  final LocalStorageService _localStorage;

  CustomerRepository({required LocalStorageService localStorage})
      : _localStorage = localStorage;

  Future<List<DeliveryAddressModel>> loadSavedAddresses(String uid) {
    return _localStorage.loadSavedAddresses(uid);
  }

  Future<void> saveAddress(String uid, DeliveryAddressModel address) async {
    final existing = await _localStorage.loadSavedAddresses(uid);
    final updated = [
      address,
      ...existing.where((a) => a.id != address.id),
    ];
    await _localStorage.saveAddresses(uid, updated);
  }

  Future<void> deleteAddress(String uid, String addressId) async {
    final existing = await _localStorage.loadSavedAddresses(uid);
    final updated = existing.where((a) => a.id != addressId).toList();
    await _localStorage.saveAddresses(uid, updated);
  }
}
