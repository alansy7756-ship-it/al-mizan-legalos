import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_legal_platform/core/services/ocr_service.dart';

void main() {
  group('OcrResult', () {
    test('creates success result with text', () {
      final result = OcrResult(success: true, text: 'نص تجريبي');
      expect(result.success, isTrue);
      expect(result.text, 'نص تجريبي');
      expect(result.error, isNull);
    });

    test('creates failure result with error', () {
      final result = OcrResult(success: false, error: 'خطأ في المعالجة');
      expect(result.success, isFalse);
      expect(result.error, 'خطأ في المعالجة');
      expect(result.text, isNull);
    });

    test('creates success result with warning', () {
      final result = OcrResult(success: true, text: '', warning: 'لا يوجد نص');
      expect(result.success, isTrue);
      expect(result.text, '');
      expect(result.warning, 'لا يوجد نص');
    });
  });
}
