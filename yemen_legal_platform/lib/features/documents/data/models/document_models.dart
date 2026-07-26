import 'package:flutter/material.dart';

class Document {
  final int id;
  final String title;
  final String? file;
  final String fileType;
  final String? notes;
  final int? caseId;
  final int? clientId;
  final String uploadedBy;
  final DateTime createdAt;

  const Document({
    required this.id,
    required this.title,
    this.file,
    this.fileType = 'pdf',
    this.notes,
    this.caseId,
    this.clientId,
    this.uploadedBy = '',
    required this.createdAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      file: json['file'] as String?,
      fileType: json['file_type'] as String? ?? 'pdf',
      notes: json['notes'] as String?,
      caseId: json['case'] as int?,
      clientId: json['client'] as int?,
      uploadedBy: json['uploaded_by_name'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  String get fileSizeFormatted {
    return '';
  }

  IconData get fileIcon {
    return switch (fileType) {
      'pdf' => Icons.picture_as_pdf,
      'doc' || 'docx' => Icons.description,
      'xls' || 'xlsx' => Icons.table_chart,
      'jpg' || 'jpeg' || 'png' => Icons.image,
      _ => Icons.insert_drive_file,
    };
  }
}
