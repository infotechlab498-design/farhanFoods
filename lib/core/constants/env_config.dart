import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static const String _dartDefineAppsScriptUrl = String.fromEnvironment(
    'APPS_SCRIPT_BASE_URL',
    defaultValue: '',
  );

  static String get appsScriptBaseUrl {
    if (_dartDefineAppsScriptUrl.trim().isNotEmpty) {
      return _dartDefineAppsScriptUrl.trim();
    }
    final envValue = dotenv.maybeGet('APPS_SCRIPT_BASE_URL') ?? '';
    return envValue.trim();
  }

  static bool get isAppsScriptConfigured {
    final url = appsScriptBaseUrl;
    return url.isNotEmpty &&
        url.startsWith('https://') &&
        !url.contains('YOUR_DEPLOYMENT_ID');
  }
}
