import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_legal_platform/core/constants/app_constants.dart';

void main() {
  testWidgets('AppConstants values are accessible', (WidgetTester tester) async {
    expect(AppConstants.appName, isNotEmpty);
    expect(AppConstants.appVersion, isNotEmpty);
    expect(AppConstants.apiBaseUrl, isNotEmpty);
    expect(AppConstants.wsBaseUrl, isNotEmpty);
    expect(AppConstants.connectionTimeout, greaterThan(0));
    expect(AppConstants.defaultPageSize, greaterThan(0));
  });
}
