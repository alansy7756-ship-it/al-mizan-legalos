import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_legal_platform/core/constants/environment.dart';

void main() {
  group('Environment', () {
    test('isDevelopment returns true in test mode', () {
      expect(Environment.isDevelopment, isTrue);
    });

    test('isProduction returns false in test mode', () {
      expect(Environment.isProduction, isFalse);
    });

    test('apiHost returns a non-empty host', () {
      expect(Environment.apiHost, isNotEmpty);
    });

    test('apiBaseUrl contains http://', () {
      expect(Environment.apiBaseUrl, contains('http://'));
      expect(Environment.apiBaseUrl, contains('/api/v1'));
    });

    test('wsBaseUrl contains ws://', () {
      expect(Environment.wsBaseUrl, contains('ws://'));
      expect(Environment.wsBaseUrl, contains('/ws'));
    });

    test('useHttps is false in development', () {
      expect(Environment.useHttps, isFalse);
    });

    test('appName is correct', () {
      expect(Environment.appName, 'ميزان القانوني');
    });

    test('appVersion is not empty', () {
      expect(Environment.appVersion, isNotEmpty);
    });
  });
}
