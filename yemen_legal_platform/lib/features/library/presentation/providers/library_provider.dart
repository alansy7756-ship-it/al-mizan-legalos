import 'package:flutter/foundation.dart';
import '../../data/models/legal_document_model.dart';

class LibraryProvider extends ChangeNotifier {
  List<LegalDocument> _documents = [];
  String? _selectedCategory;
  String _searchQuery = '';
  LegalDocument? _selectedDocument;
  bool _isLoading = false;

  List<LegalDocument> get documents {
    var result = _documents;
    if (_selectedCategory != null) {
      result = result.where((d) => d.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((d) =>
        d.titleAr.toLowerCase().contains(q) ||
        (d.titleEn?.toLowerCase().contains(q) ?? false)
      ).toList();
    }
    return result;
  }

  List<LegalDocument> get allDocuments => _documents;
  String? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  LegalDocument? get selectedDocument => _selectedDocument;
  bool get isLoading => _isLoading;
  List<String> get categories => _documents.map((d) => d.category).toSet().toList()..sort();

  void loadMockDocuments() {
    _isLoading = true;
    notifyListeners();

    _documents = [
      LegalDocument(
        id: 1, titleAr: 'نظام مكافحة الجرائم الإلكترونية', category: 'قوانين جزائية',
        descriptionAr: 'قانون رقم 12 لسنة 2020 بشأن مكافحة الجرائم الإلكترونية في الجمهورية اليمنية',
        contentAr: '''الفصل الأول - تعريفات وأحكام عامة

المادة (1): يُقصد بالعبارات التالية في هذا القانون المعاني الموضحة أمام كل منها:
1- الجريمة الإلكترونية: كل فعل يرتكب باستخدام وسائل التقنية الحديثة.
2- النظام المعلوماتي: مجموعة من البرامج والأجهزة الإلكترونية.
3- البيانات: المعلومات التي يتم معالجتها إلكترونياً.

المادة (2): يسري هذا القانون على كل شخص يرتكب جريمة إلكترونية في الجمهورية اليمنية.

الفصل الثاني - الجرائم والعقوبات

المادة (3): يعاقب بالسجن مدة لا تزيد على 5 سنوات كل من دخل إلى نظام معلوماتي دون حق.
المادة (4): يعاقب بالحبس مدة لا تقل عن سنة كل من اعترض بيانات إلكترونية دون حق.''',
        isFeatured: true,
      ),
      LegalDocument(
        id: 2, titleAr: 'قانون الأحوال الشخصية', category: 'قوانين مدنية',
        descriptionAr: 'القانون الموحد للأحوال الشخصية للأسرة اليمنية',
        contentAr: '''الباب الأول - الزواج

المادة (1): الزواج عقد شرعي بين رجل وامرأة يحل به الاستمتاع.
المادة (2): يتكون عقد الزواج من الإيجاب والقبول.
المادة (3): يشترط لصحة الزواج حضور الشهود.

الباب الثاني - الطلاق

المادة (20): الطلاق حل عقد الزواج الصحيح.
المادة (21): لا يقع الطلاق إلا أمام القضاء.
المادة (22): للزوجة حق طلب التطليق للضرر.''',
        isFeatured: true,
      ),
      LegalDocument(
        id: 3, titleAr: 'قانون التجارة اليمني', category: 'قوانين تجارية',
        descriptionAr: 'القانون التجاري رقم 32 لسنة 1991 وتعديلاته',
        contentAr: '''الكتاب الأول - التجار والأعمال التجارية

المادة (1): يعد تاجراً كل من يزاول باسمه عملاً تجارياً.
المادة (2): الأعمال التجارية هي: شراء المنقولات بغرض بيعها، الصرافة، الوساطة.

الكتاب الثاني - الشركات التجارية

المادة (50): الشركة عقد بين شخصين أو أكثر للمشاركة في مشروع تجاري.
المادة (51): أنواع الشركات: التضامن، التوصية، المساهمة، ذات المسؤولية المحدودة.''',
        isFeatured: false,
      ),
      LegalDocument(
        id: 4, titleAr: 'صيغة عقد إيجار', category: 'صيغ عقود',
        descriptionAr: 'نموذج موحد لعقد إيجار العقارات في اليمن',
        contentAr: '''عقد إيجار

المؤجر: ___________________________________
المستأجر: ___________________________________
المأجور: ___________________________________

المادة الأولى: مدة الإيجار سنة قابلة للتجديد.
المادة الثانية: الأجرة الشهرية _______ ريال يمني تدفع مقدماً.
المادة الثالثة: يلتزم المستأجر بالمحافظة على العين المؤجرة.

التوقيعات:
المؤجر: ___________
المستأجر: ___________''',
        isFeatured: true,
      ),
      LegalDocument(
        id: 5, titleAr: 'صيغة وكالة قانونية', category: 'صيغ عقود',
        descriptionAr: 'نموذج وكالة عامة لإدارة الأعمال القانونية',
        contentAr: '''الوكالة العامة

أنا الموقع أدناه ___________________________________ (الموكل)
أوكل أنا المذكور أعلاه السيد/ة ___________________________________ (الوكيل)
لإدارة ومباشرة كافة أعمالي القانونية.

نطاق الوكالة:
1. التقاضي أمام جميع المحاكم.
2. التوقيع على العقود والاتفاقيات.
3. التعاقد مع المحامين والمستشارين.

حرر في: ___ / ___ / 202__

الموكل: ___________
الوكيل: ___________''',
        isFeatured: false,
      ),
      LegalDocument(
        id: 6, titleAr: 'أحكام النقض المدني', category: 'أحكام قضائية',
        descriptionAr: 'مجموعة مختارة من أحكام المحكمة العليا في المواد المدنية',
        contentAr: '''الطعن رقم 12 لسنة 2024 - مدني

الأساس: خطأ في تطبيق القانون.
الحكم: نقض الحكم المطعون فيه وإعادة الدعوى.

المبدأ: لا يصح الحكم ببطلان العقد إلا بعد سماع دفاع الطرفين.

الطعن رقم 45 لسنة 2023 - تجاري

الأساس: مخالفة قواعد الإثبات.
الحكم: نقض الحكم.

المبدأ: الدفاتر التجارية المنتظمة حجة على التاجر.''',
        isFeatured: true,
      ),
    ];

    _isLoading = false;
    notifyListeners();
  }

  void selectDocument(LegalDocument doc) {
    _selectedDocument = doc;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSelection() {
    _selectedDocument = null;
    notifyListeners();
  }
}
