import 'package:flutter/foundation.dart' show kReleaseMode, kIsWeb, defaultTargetPlatform, TargetPlatform;

class Environment {
  Environment._();

  static const String apiBaseUrlEnv = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static bool get isProduction => kReleaseMode;

  static bool get isDevelopment => !kReleaseMode;

  static const String _productionHost = 'almizanlawl.pythonanywhere.com';

  static String get _developmentHost {
    if (kIsWeb) return '127.0.0.1';
    try {
      if (defaultTargetPlatform == TargetPlatform.android) return '10.0.2.2';
    } catch (_) {}
    return '127.0.0.1';
  }

  static String get apiHost {
    if (apiBaseUrlEnv.isNotEmpty) {
      try {
        final uri = Uri.parse(apiBaseUrlEnv);
        return uri.host;
      } catch (_) {}
    }
    return isProduction ? _productionHost : _developmentHost;
  }

  static String get apiBaseUrl {
    if (apiBaseUrlEnv.isNotEmpty) {
      return apiBaseUrlEnv;
    }
    return isProduction
        ? 'https://$apiHost/api/v1'
        : 'http://$apiHost:8000/api/v1';
  }

  static String get wsBaseUrl => isProduction
      ? 'wss://$apiHost/ws'
      : 'ws://$apiHost:8000/ws';

  static String get appName => 'ميزان القانوني';

  static String get appVersion => '1.0.0';

  static bool get useHttps => isProduction || apiBaseUrl.startsWith('https');
}
