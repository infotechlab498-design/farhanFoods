import '../models/user_profile_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;
  final ApiService _apiService;

  AuthRepository({
    required AuthService authService,
    required ApiService apiService,
  })  : _authService = authService,
        _apiService = apiService;

  Stream<String?> authUidChanges() {
    return _authService.authStateChanges().map((user) => user?.uid);
  }

  String? get currentUid => _authService.currentUser?.uid;

  Future<UserProfileModel> signIn({
    required String email,
    required String password,
  }) async {
    await _authService.signInWithEmail(email: email, password: password);
    return fetchCurrentUserProfile();
  }

  Future<UserProfileModel> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cred = await _authService.registerWithEmail(
      email: email,
      password: password,
      displayName: fullName,
    );
    final uid = cred.user!.uid;

    // Never send password to Google Sheets; never send isAdmin from client.
    final res = await _apiService.post(
      'registerProfile',
      body: {
        'firebaseUid': uid,
        'name': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
      },
      requireAuth: true,
    );

    final data = Map<String, dynamic>.from(res['data'] as Map);
    return UserProfileModel.fromJson(data);
  }

  Future<UserProfileModel> fetchCurrentUserProfile() async {
    final res = await _apiService.get(
      'getUserProfile',
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return UserProfileModel.fromJson(data);
  }

  Future<UserProfileModel> updateProfile({
    required String name,
    required String phone,
    required String defaultAddress,
  }) async {
    final res = await _apiService.post(
      'updateProfile',
      body: {
        'name': name.trim(),
        'phone': phone.trim(),
        'defaultAddress': defaultAddress.trim(),
      },
      requireAuth: true,
    );
    final data = Map<String, dynamic>.from(res['data'] as Map);
    return UserProfileModel.fromJson(data);
  }

  Future<void> sendPasswordReset(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() {
    return _authService.signOut();
  }
}
