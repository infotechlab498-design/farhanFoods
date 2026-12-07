import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env if present (falls back gracefully to .env.example or --dart-define)
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    try {
      await dotenv.load(fileName: '.env.example');
    } catch (_) {}
  }

  String? firebaseInitError;
  try {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      AuthService.markFirebaseInitialized(true);
    } else {
      // Attempt native platform config (e.g. android/app/google-services.json)
      await Firebase.initializeApp();
      AuthService.markFirebaseInitialized(true);
    }
  } catch (_) {
    AuthService.markFirebaseInitialized(false);
    firebaseInitError =
        'Firebase is not configured yet. Run flutterfire configure and add google-services.json to enable authentication.';
  }

  runApp(
    ProviderScope(
      overrides: [
        firebaseInitErrorProvider.overrideWithValue(firebaseInitError),
      ],
      child: const FarhanFoodsApp(),
    ),
  );
}
