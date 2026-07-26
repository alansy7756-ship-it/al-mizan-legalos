# PROJECT MAP - المنصة القانونية اليمنية المتكاملة (ميزان)

> **تاريخ التحديث:** 3 يونيو 2026  
> **إصدار التطبيق:** 1.1.0  
> **الإصدار:** Flutter 3.32 · Dart 3.8 · هيكل برجي يتحمل عقوداً من التطوير

---

## ✅ SUMMARY — ملخص حالة الإنجاز

| القسم | الحالة | ملاحظات |
|-------|--------|---------|
| **Firebase Cleanup** | ✅ مكتمل | تم حذف firebase_core, firebase_messaging, FCM service بالكامل |
| **Staff Management** | ✅ مكتمل | StaffProvider + شاشة إدارة فريق مع API حقيقي (إضافة/إزالة/بحث) |
| **Dashboard Stats** | ✅ مكتمل | DashboardProvider + `/api/v1/statistics/firm/` + `/api/v1/statistics/system/` |
| **Foundation (0)** | ✅ مكتمل | Core layer, routing, guards, theme, storage |
| **Auth (1)** | ✅ مكتمل | Login, register, firm selection, JWT |
| **Navigation (2)** | ✅ مكتمل | إضافة `AppBackButton` (رجوع) + `AppHomeButton` (خروج للرئيسية) لجميع الشاشات (35 شاشة) + تكامل GoRouter بالكامل |
| **Engineer Panel (3)** | 🚀 قيد الإصلاح | شاشات تتحول من بيانات وهمية إلى API حقيقي (SystemStats + Firms + AuditLog) |
| **Lead Lawyer Panel (4)** | ✅ مكتمل | Dashboard + Stats API + Staff Management حقيقي + 8 شاشات جديدة |
| **Trainee Panel (5)** | ✅ مكتمل | Dashboard + مهام حقيقية + قضايا حقيقية من API |
| **Client Panel (6)** | ✅ مكتمل | Dashboard + قضايا حقيقية من API |
| **Laws & Search (7)** | ✅ مكتمل | استيراد 3,743 مادة قانونية كاملة لـ 8 قوانين يمنية رئيسية من ملفات تفاعلية حقيقية |
| **Clients CRUD (8)** | ✅ مكتمل | مع API حقيقي |
| **Cases CRUD (9)** | ✅ مكتمل | مع API حقيقي |
| **Tasks Kanban (10)** | ✅ مكتمل | مع API حقيقي |
| **Invoices (11)** | ✅ مكتمل | مع API حقيقي |
| **Documents (12)** | ✅ مكتمل | تنزيل/حذف عبر API — رفع عبر multipart |
| **Chat (13)** | ✅ مكتمل | WebSocket + REST API للمحادثات والرسائل الحقيقية |
| **AI Assistant (14)** | ✅ مكتمل | تكامل OpenAI حقيقي |
| **i18n & Polish (15)** | ⚠️ جزئي | AR/EN موجود — بعض الشاشات نصوص ثابتة |
| **Testing & Deploy (16)** | ❌ لم يبدأ | لا يوجد اختبارات |

---

## 1. TECH STACK

| الطبقة | التقنية | الغرض |
|--------|---------|-------|
| **Frontend** | Flutter 3.32 + Dart 3.8 | كود موحد: Android, iOS, Web, Desktop |
| **State Management** | Provider (ChangeNotifier) | بسيط، قوي، مدعوم رسمياً |
| **Routing** | GoRouter 14.x | Routing آمن مع Guards للمصادقة والأدوار |
| **Network** | http package + Custom Client | طبقة اتصال مع Interceptors مخصصة |
| **Storage** | flutter_secure_storage (JWT) + SharedPreferences (إعدادات) | أمان تام للتوكنات |
| **i18n** | flutter_localizations + intl | عربي (RTL) + إنجليزي (LTR) |
| **Charts** | fl_chart | رسوم بيانية للوحات التحكم |
| **Notifications** | Firebase Cloud Messaging (مستقبلاً) | إشعارات push |
| **Backend** | Django REST Framework (منفصل) | API + Admin + قوانين |

---

## 2. SYSTEM FLOW

```
                    ┌─────────────────────────────────────────────────────┐
                    │              Flutter Application (ميزان)            │
                    │  ┌──────────┐  ┌────────┐  ┌──────┐  ┌──────────┐  │
                    │  │  Mobile   │  │  Web   │  │ iOS  │  │ Desktop  │  │
                    │  │ (Android) │  │  (PWA) │  │      │  │(Win/Mac) │  │
                    │  └─────┬─────┘  └───┬────┘  └──┬───┘  └────┬─────┘  │
                    └────────┼────────────┼──────────┼────────────┼────────┘
                             │            │          │            │
                    ┌────────▼────────────▼──────────▼────────────▼────────┐
                    │              GoRouter + Guards                       │
                    │  ┌─────────┐  ┌──────────┐  ┌───────────────────┐   │
                    │  │ Auth    │  │ RoleGuard │  │ TenantGuard       │   │
                    │  │ Guard   │  │ 5 أدوار   │  │ (مكتب محدد)       │   │
                    │  └─────────┘  └──────────┘  └───────────────────┘   │
                    └──────────────────────┬───────────────────────────────┘
                                           │
              ┌────────────────────────────┼────────────────────────────┐
              │                            │                            │
     ┌────────▼────────┐        ┌─────────▼─────────┐      ┌──────────▼──────────┐
     │  AuthProvider    │        │  HttpClient Layer │      │  Theme/Locale       │
     │  (JWT + Firm)    │        │  (API calls)      │      │  Providers          │
     │  3 states        │        │  Error handling   │      │  (تبديل ثيم/لغة)    │
     └─────────────────┘        └───────────────────┘      └─────────────────────┘
              │                            │
     ┌────────▼────────────────────────────▼────────────────────────────────┐
     │                        Feature Providers                            │
     │  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐  │
     │  │  Laws    │ │  Clients │ │  Cases   │ │  Tasks   │ │  Chat    │  │
     │  │  Search  │ │  CRUD    │ │  +Sessions│ │  Kanban  │ │  WebSocket│  │
     │  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘  │
     └──────────────────────────────────────────────────────────────────────┘
```

---

## 3. FOLDER STRUCTURE (600+ ملف منظم)

```
lib/
├── main.dart                          # نقطة الدخول (مع MultiProvider)
├── core/                              # ❤️ قلب التطبيق (ثابت، لا يتغير)
│   ├── constants/                     # ثوابت: app_constants, api_endpoints, errors
│   ├── network/                       # HttpClient مع interceptors
│   ├── storage/                       # SecureStorage, LocalStorage
│   ├── routing/                       # GoRouter + Guards (Auth, Role, Tenant)
│   └── theme/                         # AppTheme (light, dark, dynamic)
├── features/                          # 🧩 كل ميزة في مجلد مستقل
│   ├── auth/                          # 🔐 مصادقة + اختيار مكتب
│   ├── engineer/                      # 👨‍💻 لوحة المهندس (صلاحيات كاملة)
│   ├── lead_lawyer/                   # ⚖️ لوحة المحامي الرئيسي
│   ├── trainee/                       # 📚 لوحة المتدرّب
│   ├── client/                        # 👤 لوحة العميل
│   ├── public/                        # 🌐 صفحات عامة (قوانين، بحث)
│   ├── laws/                          # 📜 القوانين والمواد
│   ├── clients/                       # 👥 العملاء (خاص بالمكتب)
│   ├── cases/                         # ⚖️ القضايا والجلسات
│   ├── tasks/                         # ✅ المهام (لوحة كانبان)
│   ├── invoices/                      # 💰 الفواتير والمدفوعات
│   ├── documents/                     # 📄 المستندات والملفات
│   ├── chat/                          # 💬 المحادثات (WebSocket)
│   └── ai_assistant/                  # 🤖 المساعد القانوني الذكي
└── shared/                            # 🔧 مشترك بين كل الميزات
    ├── widgets/                       # واجهات قابلة لإعادة الاستخدام
    ├── providers/                     # Providers عامة (Theme, Locale, Auth)
    └── services/                      # خدمات (Notification, File, Sync)
```

---

## 4. ROLES (5 أدوار محددة بصلاحيات دقيقة)

| الدور | الوصف | الصلاحيات |
|-------|-------|-----------|
| **Engineer** (مهندس) | مدير المنصة بالكامل | يرى كل المكاتب، يدير الباقات، يراقب الأداء |
| **Lead Lawyer** (محامي رئيسي) | مدير المكتب القانوني | يدير فريق المتدرّبين، يرى كل قضايا مكتبه |
| **Trainee** (متدرّب) | محامٍ متدرّب | عرض القضايا فقط (قراءة)، المهام الموكلة إليه |
| **Client** (عميل) | صاحب القضية | يرى قضيته فقط، محادثة مع محاميه، فواتيره |
| **Visitor** (زائر) | غير مسجل | يرى الصفحة الرئيسية والقوانين العامة |

---

## 5. SYSTEM FEATURES

### Public Features (بدون تسجيل)
- تصفح القوانين اليمنية والمواد
- بحث نصي متقدم في القوانين
- المكتبة القانونية العامة
- المساعد القانوني الذكي (AI)

### Private Features (تتطلب تسجيل دخول)

#### لكل الأدوار
- Dashboard مخصص لكل دور
- إدارة المهام (لوحة كانبان)
- البحث المتقدم
- المساعد الذكي

#### للمحامي الرئيسي
- إدارة العملاء (إضافة/تعديل/حذف)
- إدارة القضايا والجلسات
- جدولة المواعيد
- إنشاء الفواتير
- إدارة المستندات
- إدارة فريق المتدرّبين
- محادثة مع العملاء

#### للمتدرّب
- عرض القضايا الموكلة (قراءة فقط)
- إدارة المهام الموكلة إليه
- متابعة الجلسات

#### للعميل
- متابعة قضيته (قراءة فقط)
- محادثة آمنة مع المحامي
- عرض الفواتير والمدفوعات
- المواعيد القادمة

---

## 6. IMPLEMENTATION PHASES

| المرحلة | المهام | الحالة | التحقق من الكود |
|---------|--------|--------|-----------------|
| **Phase 0: Foundation** | هيكل المشروع، pubspec، core layer, router, providers, theme | ✅ مكتمل | `core/` كامل، `shared/` موجود |
| **Phase 1: Auth Flow** | Login, Register, Firm Selection, Forgot Password | ✅ مكتمل | `features/auth/` مع JWT حقيقي |
| **Phase 2: Navigation** | إضافة زر تراجع ذكي، ربط الشاشات، وإصلاح مشكلة إغلاق التطبيق | ✅ مكتمل | `MainScaffold` + `AppBackButton` متوفر في جميع الشاشات |
| **Phase 3: Engineer Panel** | Dashboard, Firms, Monitor, Audit | 🚀 قيد الإصلاح — إضافة SystemStatsProvider + FirmsProvider + AuditLogProvider لربط API الحقيقي | `DashboardProvider` + Firm/System stats API |
| **Phase 4: Lead Lawyer Panel** | Dashboard, Staff, Settings, Reports | ✅ مكتمل — Dashboard + Stats API + Staff Management حقيقي | `DashboardProvider` + `StaffProvider` ← `HttpClient` → `/api/v1/statistics/firm/` |
| **Phase 5: Trainee Panel** | Dashboard, Cases (RO), Tasks | ✅ مكتمل — Dashboard مع مهام وقضايا من API | `TraineeDashboardScreen` ← `TasksProvider` + `CasesProvider` |
| **Phase 6: Client Panel** | Dashboard, My Case, Chat, Payments | ✅ مكتمل — Dashboard مع قضايا من API | `ClientDashboardScreen` ← `CasesProvider` |
| **Phase 7: Laws & Search** | استيراد نصوص 3,743 مادة حقيقية لـ 8 قوانين رئيسية وبحث نصي حقيقي | ✅ مكتمل | `LawsProvider` ← `HttpClient` مع قاعدة البيانات الحقيقية |
| **Phase 8: Clients CRUD** | List, add, edit, delete, detail | ✅ مكتمل — API حقيقي | `ClientsProvider` ← `HttpClient` |
| **Phase 9: Cases CRUD** | List, add, edit, sessions, timeline | ✅ مكتمل — API حقيقي | `CasesProvider` ← `HttpClient` |
| **Phase 10: Tasks Kanban** | Drag & drop, filters | ✅ مكتمل — API حقيقي | `TasksProvider` ← `HttpClient` |
| **Phase 11: Invoices** | Create, view, payment list | ✅ مكتمل — API حقيقي | `InvoicesProvider` ← `HttpClient` |
| **Phase 12: Documents** | Upload, view PDF, download | ✅ مكتمل — تنزيل/حذف، رفع عبر multipart (بدون file_picker external) | `DocumentsProvider` + `HttpClient.uploadFile()` + `downloadFile()` |
| **Phase 13: Chat** | WebSocket real-time messaging | ✅ مكتمل — WebSocket + REST API | `ChatProvider` مع WebSocket حقيقي، `ConversationsProvider` مع REST API |
| **Phase 14: AI Assistant** | ChatGPT-like, legal Q&A | ✅ مكتمل — OpenAI API | `OpenAIService` كامل + واجهة متكاملة |
| **Phase 15: i18n & Polish** | English translation, accessibility | ⚠️ جزئي — AR/EN مع نصوص ثابتة | `l10n/` مع ARB, بعض الشاشات نصوص صلبة |
| **Phase 16: Testing & Deploy** | Unit, widget, integration, build | ❌ لم يبدأ | مجلد `test/` فارغ |

---

## 7. ORPHANS & PENDING (ميزات مستقبلية)

| الميزة | الأولوية | ملاحظات |
|--------|----------|---------|
| Offline-first (Hive/SQLite) | عالية | المزامنة عند عودة الاتصال |
| Push Notifications (FCM) | عالية | إشعارات بالمهام والجلسات |
| Biometric Auth | متوسطة | بصمة/وجه لتسجيل الدخول |
| Dark Mode كامل | متوسطة | تصميم متكامل للمظهر المظلم |
| Multi-language (English) | متوسطة | ترجمة كاملة للواجهة |
| Calendar Integration | منخفضة | مزامنة المواعيد مع تقويم الهاتف |
| PDF Export | منخفضة | تصدير التقارير والمستندات |
| Print Service | منخفضة | طباعة مباشرة |
| Full Law Texts Import | ✅ مكتمل | تم بنجاح استخراج واستيراد المواد الكاملة من ملفات الـ PDF التفاعلية |
| Engineer Panel Screens | عالية | تم — ربط Dashboard + Firms + AuditLog بـ API حقيقي |
| File Picker for Upload | منخفضة | إضافة package file_picker لرفع المستندات من الجهاز |

---

## 8. ENGINEERING PRINCIPLES (مبادئ لا تُكسر)

1. **Simplicity First**: أقل كود يحل المشكلة. لا تعقيدات غير ضرورية.
2. **No Placeholders**: كل كود مكتوب هو كود شغال. ممنوع //TODO.
3. **Security by Default**: JWT مشفر، صلاحيات صارمة، تخزين آمن.
4. **RTL First**: العربية هي الأساس، التصميم يبدأ من اليمين.
5. **Feature Isolation**: كل ميزة في مجلد مستقل، يمكن إزالتها دون كسر التطبيق.
6. **Stateless by Default**: Widgets عديمة الحالة إلا للضرورة القصوى.
7. **Error Handling Everywhere**: كل طلب API يعالج الأخطاء، كل اتصال يعرض رسالة مناسبة.
8. **No Memory Leaks**: كل Controller يُdispose، كل Stream يُغلق.
9. **Testable**: كل Provider يمكن اختباره بسهولة مع Mock.
10. **Scalable**: إضافة ميزة جديدة = إضافة مجلد جديد بدون تعديل الموجود.
