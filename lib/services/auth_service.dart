import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  static bool _firebaseInitialized = false;

  static void markFirebaseInitialized(bool value) {
    _firebaseInitialized = value;
  }

  static bool get isFirebaseAvailable {
    if (_firebaseInitialized) return true;
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseAuth? get _authOrNull {
    if (!isFirebaseAvailable) return null;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> authStateChanges() {
    final auth = _authOrNull;
    if (auth == null) {
      return Stream<User?>.value(null);
    }
    return auth.authStateChanges();
  }

  User? get currentUser => _authOrNull?.currentUser;

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _authOrNull;
    if (auth == null) {
      throw StateError(
        'Firebase is not configured yet. Run flutterfire configure to enable sign in.',
      );
    }
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final auth = _authOrNull;
    if (auth == null) {
      throw StateError(
        'Firebase is not configured yet. Run flutterfire configure to enable sign up.',
      );
    }
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(displayName.trim());
    return credential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final auth = _authOrNull;
    if (auth == null) {
      throw StateError('Firebase is not configured yet.');
    }
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _authOrNull?.signOut();
  }
}
