# ⚖️ الميزان — المنصة القانونية اليمنية المتكاملة

**Yemen Legal Platform (Meezan)**

تطبيق متعدد المنصات (Android · iOS · Web · Windows · macOS · Linux) لإدارة المكاتب القانونية في اليمن، مبني بـ Flutter 3.32+ و Dart 3.8.

---

## 🚀 المميزات

### 🌐 عامة (بدون تسجيل)
- تصفح القوانين اليمنية والمواد مع بحث نصي متقدم
- المكتبة القانونية العامة (قوانين، عقود، أحكام)
- المساعد القانوني الذكي بتقنية OpenAI GPT
- دعم كامل للغة العربية (RTL)

### 🔐 خاصة (تتطلب تسجيل دخول)
- **لوحة المهندس**: إدارة المكاتب، مراقبة النظام، سجل التدقيق
- **لوحة المحامي الرئيسي**: إدارة العملاء والقضايا والموظفين والفواتير
- **لوحة المتدرّب**: عرض القضايا وإدارة المهام
- **لوحة العميل**: متابعة القضية والمحادثة والفواتير

### ⚙️ إدارة متكاملة
- **القضايا**: إدارة كاملة مع إضافة جلسات وتتبع زمني
- **العملاء**: سجل كامل مع إضافة/تعديل/حذف
- **المهام**: لوحة كانبان مع سحب وإفلات
- **الفواتير**: إنشاء وعرض مع تتبع المدفوعات
- **المستندات**: إدارة الملفات والمستندات
- **المحادثات**: مراسلة فورية عبر WebSocket
- **الصلاحيات**: 5 أدوار محددة بـ صلاحيات دقيقة (Engineer, Lead Lawyer, Trainee, Client, Visitor)

---

## 🧱 التقنيات المستخدمة

| الطبقة | التقنية |
|--------|---------|
| **Frontend** | Flutter 3.32 + Dart 3.8 |
| **State Management** | Provider (ChangeNotifier) |
| **Routing** | GoRouter 14.x مع Guards (Auth, Role) |
| **Network** | http package + HttpClient مخصص مع Interceptors |
| **Storage** | flutter_secure_storage (JWT) + SharedPreferences |
| **i18n** | flutter_localizations + intl (عربي/إنجليزي) |
| **AI** | OpenAI API (GPT-3.5/4) |
| **Charts** | fl_chart |
| **WebSocket** | web_socket_channel |
| **Backend** | Django REST Framework (منفصل) |

---

## 📸 لقطات الشاشة

> *سيتم إضافة لقطات الشاشة قريباً*

---

## 📁 هيكل المشروع

```
lib/
├── main.dart                     # نقطة الدخول
├── core/                         # الطبقة الأساسية
│   ├── constants/                # ثوابت التطبيق
│   ├── network/                  # طبقة HTTP
│   ├── routing/                  # GoRouter + Guards
│   ├── storage/                  # تخزين آمن
│   ├── services/                 # خدمات (OpenAI)
│   └── theme/                    # الثيم (فاتح/داكن)
├── features/                     # الميزات (كل ميزة مستقلة)
│   ├── auth/                     # المصادقة
│   ├── laws/                     # القوانين والبحث
│   ├── clients/                  # العملاء
│   ├── cases/                    # القضايا
│   ├── tasks/                    # لوحة المهام
│   ├── invoices/                 # الفواتير
│   ├── documents/                # المستندات
│   ├── chat/                     # المحادثات
│   ├── ai/                       # المساعد الذكي
│   ├── engineer/                 # لوحة المهندس
│   ├── lead_lawyer/              # لوحة المحامي الرئيسي
│   ├── trainee/                  # لوحة المتدرّب
│   ├── client/                   # لوحة العميل
│   ├── public/                   # صفحات عامة
│   └── library/                  # المكتبة القانونية
└── shared/                       # مكونات مشتركة
    ├── providers/                # Providers عامة
    ├── widgets/                  # Widgets قابلة لإعادة الاستخدام
    ├── extensions/               # Extension methods
    └── services/                 # خدمات عامة
```

---

## 🛠️ التثبيت والتشغيل

### المتطلبات
- Flutter SDK >=3.2.0 <4.0.0
- Dart SDK >=3.2.0
- Android Studio / VS Code
- Git

### الخطوات

```bash
# 1. استنساخ المشروع
git clone https://github.com/your-org/yemen_legal_platform.git
cd yemen_legal_platform

# 2. تثبيت الاعتماديات
flutter pub get

# 3. توليد ملفات الترجمة
flutter gen-l10n

# 4. تشغيل التطبيق
flutter run
```

### متغيرات البيئة

| المتغير | الوصف |
|---------|-------|
| `ANDROID_HOME` | مسار Android SDK (مثال: `D:\Android\Sdk`) |
| `OPENAI_API_KEY` | مفتاح API للمساعد الذكي (اختياري — يُضبط من داخل التطبيق) |

---

## 🏗️ البنية المعمارية

```
UI Layer (Screens/Widgets)
       ↕
Provider Layer (ChangeNotifier) ← State Management
       ↕
HttpClient Layer (API Calls) ← Network
       ↕
Backend (Django REST Framework)
```

- **Single Source of Truth**: الـ Provider هو المصدر الوحيد للبيانات
- **Unidirectional Data Flow**: UI ← Provider ← API ← Server
- **Feature-based Architecture**: كل ميزة مستقلة بذاتها
- **Role-based Routing**: 5 أدوار مع Guards攔截 غير المصرح لهم

---

## 📜 الترخيص

جميع الحقوق محفوظة © 2026 — المنصة القانونية اليمنية المتكاملة (ميزان)

---

## 📞 التواصل

للاستفسارات والدعم الفني، يرجى التواصل عبر البريد الإلكتروني أو فتح Issue في المستودع.
