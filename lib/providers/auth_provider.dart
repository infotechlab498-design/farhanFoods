import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/app_exceptions.dart';
import '../models/user_profile_model.dart';
import '../services/notification_service.dart';
import 'service_providers.dart';

enum AuthStatus {
  initializing,
  unauthenticated,
  authenticated,
}

class AuthState {
  final AuthStatus status;
  final UserProfileModel? user;
  final bool isBusy;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initializing,
    this.user,
    this.isBusy = false,
    this.errorMessage,
  });

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
  bool get isAdmin => user?.isAdmin ?? false;

  AuthState copyWith({
    AuthStatus? status,
    UserProfileModel? user,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;
  NotificationService? _notificationService;

  AuthNotifier(this._ref) : super(const AuthState()) {
    bootstrapSession();
  }

  Future<void> bootstrapSession() async {
    state = state.copyWith(status: AuthStatus.initializing, clearError: true);
    try {
      // Allow SplashScreen to paint and display briefly before transitioning
      await Future<void>.delayed(const Duration(milliseconds: 550));

      final repo = _ref.read(authRepositoryProvider);
      if (repo.currentUid == null) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
        );
        return;
      }

      final profile = await repo
          .fetchCurrentUserProfile()
          .timeout(const Duration(seconds: 12));
      if (!profile.isActive) {
        await repo.signOut();
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          errorMessage:
              'Your account has been disabled. Please contact Farhan Foods support.',
        );
        return;
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: profile,
        clearError: true,
      );

      if (profile.isAdmin) {
        await _registerAdminNotifications();
      }
    } catch (e) {
      // Keep user signed out if token/profile check fails cleanly
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final profile = await _ref.read(authRepositoryProvider).signIn(
            email: email,
            password: password,
          );
      if (!profile.isActive) {
        await _ref.read(authRepositoryProvider).signOut();
        state = state.copyWith(
          isBusy: false,
          status: AuthStatus.unauthenticated,
          clearUser: true,
          errorMessage:
              'Your account has been disabled. Please contact Farhan Foods.',
        );
        return false;
      }

      state = state.copyWith(
        isBusy: false,
        status: AuthStatus.authenticated,
        user: profile,
      );

      if (profile.isAdmin) {
        await _registerAdminNotifications();
      }
      return true;
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final profile = await _ref.read(authRepositoryProvider).signUp(
            fullName: fullName,
            email: email,
            phone: phone,
            password: password,
          );
      state = state.copyWith(
        isBusy: false,
        status: AuthStatus.authenticated,
        user: profile,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
      return false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String defaultAddress,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final updated = await _ref.read(authRepositoryProvider).updateProfile(
            name: name,
            phone: phone,
            defaultAddress: defaultAddress,
          );
      state = state.copyWith(isBusy: false, user: updated);
      return true;
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await _ref.read(authRepositoryProvider).sendPasswordReset(email);
      state = state.copyWith(isBusy: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: ErrorMapper.toUserMessage(e),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await _ref.read(authRepositoryProvider).signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> _registerAdminNotifications() async {
    try {
      _notificationService ??= NotificationService();
      final token = await _notificationService!.initializeForAdmin();
      if (token != null && token.isNotEmpty) {
        await _ref.read(adminRepositoryProvider).registerAdminFcmToken(token);
      }
    } catch (_) {
      // FCM registration failure should never block admin login.
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);
