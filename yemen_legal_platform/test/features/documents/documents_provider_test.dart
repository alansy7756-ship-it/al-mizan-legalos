import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yemen_legal_platform/features/documents/data/models/document_models.dart';

void main() {
  group('Document Model', () {
    test('fromJson creates valid Document', () {
      final json = {
        'id': 1,
        'title': 'مستند تجريبي',
        'file': '/media/documents/test.pdf',
        'file_type': 'pdf',
        'notes': 'ملاحظات تجريبية',
        'case': 5,
        'client': null,
        'uploaded_by_name': 'محمد أحمد',
        'created_at': '2026-07-20T10:30:00Z',
      };

      final doc = Document.fromJson(json);

      expect(doc.id, 1);
      expect(doc.title, 'مستند تجريبي');
      expect(doc.file, '/media/documents/test.pdf');
      expect(doc.fileType, 'pdf');
      expect(doc.notes, 'ملاحظات تجريبية');
      expect(doc.caseId, 5);
      expect(doc.clientId, isNull);
      expect(doc.uploadedBy, 'محمد أحمد');
    });

    test('fromJson handles null values', () {
      final json = {
        'id': 0,
        'title': '',
        'file_type': null,
        'uploaded_by_name': null,
        'created_at': null,
      };

      final doc = Document.fromJson(json);

      expect(doc.id, 0);
      expect(doc.title, '');
      expect(doc.fileType, 'pdf');
      expect(doc.uploadedBy, '');
      expect(doc.file, isNull);
    });

    test('fileIcon returns correct icon for file types', () {
      final pdfDoc = Document(
        id: 1,
        title: 'test.pdf',
        file: 'test.pdf',
        fileType: 'pdf',
        createdAt: DateTime.now(),
      );
      expect(pdfDoc.fileIcon, Icons.picture_as_pdf);

      final imgDoc = Document(
        id: 2,
        title: 'test.png',
        file: 'test.png',
        fileType: 'jpg',
        createdAt: DateTime.now(),
      );
      expect(imgDoc.fileIcon, Icons.image);
    });

    test('createDocument with OCR text sets correct fields', () {
      final doc = Document(
        id: 0,
        title: 'نص ممسوح ضوئياً',
        notes: 'هذا نص تم استخراجه من صورة عبر OCR',
        fileType: 'ocr_text',
        createdAt: DateTime.now(),
      );

      expect(doc.id, 0);
      expect(doc.title, 'نص ممسوح ضوئياً');
      expect(doc.notes, 'هذا نص تم استخراجه من صورة عبر OCR');
      expect(doc.fileType, 'ocr_text');
      expect(doc.file, isNull);
    });
  });
}
