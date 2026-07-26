class LegalDocument {
  final int id;
  final String titleAr;
  final String? titleEn;
  final String? descriptionAr;
  final String category;
  final String type;
  final String? contentAr;
  final String? sourceUrl;
  final bool isFeatured;

  const LegalDocument({
    required this.id,
    required this.titleAr,
    this.titleEn,
    this.descriptionAr,
    required this.category,
    this.type = 'pdf',
    this.contentAr,
    this.sourceUrl,
    this.isFeatured = false,
  });

  factory LegalDocument.fromJson(Map<String, dynamic> json) {
    return LegalDocument(
      id: json['id'] as int,
      titleAr: json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      descriptionAr: json['description_ar'] as String?,
      category: json['category'] as String? ?? 'general',
      type: json['type'] as String? ?? 'pdf',
      contentAr: json['content_ar'] as String?,
      sourceUrl: json['source_url'] as String?,
      isFeatured: json['is_featured'] as bool? ?? false,
    );
  }
}
