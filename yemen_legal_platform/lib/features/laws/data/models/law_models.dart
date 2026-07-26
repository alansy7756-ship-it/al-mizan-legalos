class Law {
  final int id;
  final String titleAr;
  final String? titleEn;
  final String number;
  final int year;
  final String status;
  final String? categoryName;
  final String? descriptionAr;
  final bool isPublished;
  final List<Chapter>? chapters;

  const Law({
    required this.id,
    required this.titleAr,
    this.titleEn,
    required this.number,
    required this.year,
    this.status = 'draft',
    this.categoryName,
    this.descriptionAr,
    this.isPublished = false,
    this.chapters,
  });

  factory Law.fromJson(Map<String, dynamic> json) {
    final articlesJson = json['articles'] as List? ?? [];
    final articles = articlesJson.map((a) => Article.fromJson(a as Map<String, dynamic>)).toList();

    final chapterMap = <String, List<Article>>{};
    for (final a in articles) {
      final ch = a.chapterTitle ?? 'عام';
      chapterMap.putIfAbsent(ch, () => []);
      chapterMap[ch]!.add(a);
    }

    final chapters = chapterMap.entries.map((e) => Chapter(
      id: 0,
      titleAr: e.key,
      order: 0,
      articles: e.value,
    )).toList();

    return Law(
      id: json['id'] as int,
      titleAr: json['title'] as String? ?? json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      number: json['law_number'] as String? ?? json['number'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      status: json['status'] as String? ?? 'draft',
      categoryName: json['category'] as String? ?? json['category_name'] as String?,
      descriptionAr: json['description'] as String? ?? json['description_ar'] as String?,
      isPublished: json['is_active'] as bool? ?? json['is_published'] as bool? ?? false,
      chapters: chapters,
    );
  }
}

class Chapter {
  final int id;
  final String titleAr;
  final String? titleEn;
  final int order;
  final List<Article>? articles;

  const Chapter({
    required this.id,
    required this.titleAr,
    this.titleEn,
    required this.order,
    this.articles,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as int,
      titleAr: json['title_ar'] as String? ?? json['title'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      order: json['order'] as int? ?? 0,
      articles: json['articles'] != null
          ? (json['articles'] as List).map((a) => Article.fromJson(a as Map<String, dynamic>)).toList()
          : null,
    );
  }
}

class Article {
  final int id;
  final String number;
  final String contentAr;
  final String? contentEn;
  final String? lawTitle;
  final String? chapterTitle;
  final String? notesAr;

  const Article({
    required this.id,
    required this.number,
    required this.contentAr,
    this.contentEn,
    this.lawTitle,
    this.chapterTitle,
    this.notesAr,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as int,
      number: json['number'] as String? ?? '',
      contentAr: json['content'] as String? ?? json['content_ar'] as String? ?? '',
      contentEn: json['content_en'] as String?,
      lawTitle: json['law__title'] as String? ?? json['law_title'] as String?,
      chapterTitle: json['chapter'] as String? ?? json['chapter_title'] as String?,
      notesAr: json['notes_ar'] as String?,
    );
  }
}
