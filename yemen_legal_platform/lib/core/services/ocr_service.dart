import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

class OcrResult {
  final bool success;
  final String? text;
  final String? error;
  final String? warning;

  OcrResult({required this.success, this.text, this.error, this.warning});
}

class OcrService {
  final ImagePicker _picker = ImagePicker();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<XFile?> pickImage({bool useCamera = true}) async {
    try {
      final source = useCamera ? ImageSource.camera : ImageSource.gallery;
      final xfile = await _picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );
      return xfile;
    } catch (e) {
      return null;
    }
  }

  Future<OcrResult> processImage(XFile image) async {
    try {
      final file = File(image.path);
      if (!file.existsSync()) {
        return OcrResult(success: false, error: 'ملف الصورة غير موجود');
      }

      final uri = Uri.parse('${AppConstants.apiBaseUrl}/documents/ocr/');
      final request = http.MultipartRequest('POST', uri);
      final token = await _storage.read(key: AppConstants.keyAccessToken);
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
      final streamed = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamed);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode != 200) {
        return OcrResult(
          success: false,
          error: body['error'] as String? ?? 'فشلت عملية التعرف على النص',
        );
      }

      return OcrResult(
        success: true,
        text: body['text'] as String?,
        warning: body['warning'] as String?,
      );
    } on SocketException {
      return OcrResult(success: false, error: 'لا يمكن الاتصال بالخادم');
    } catch (e) {
      return OcrResult(success: false, error: 'حدث خطأ غير متوقع: $e');
    }
  }
}
