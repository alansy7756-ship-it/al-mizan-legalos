import 'environment.dart';

class AppConstants {
  static String _customHost = '';
  static String get customHost => _customHost;
  static void setCustomHost(String host) {
    _customHost = host;
  }

  static String get apiBaseUrl {
    if (_customHost.isNotEmpty) {
      return 'http://$_customHost:8000/api/v1';
    }
    return Environment.apiBaseUrl;
  }

  static String get wsBaseUrl {
    if (_customHost.isNotEmpty) {
      return 'ws://$_customHost:8000/ws';
    }
    return Environment.wsBaseUrl;
  }

  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUser = 'user';
  static const String keyFirm = 'firm';
  static const String keyTheme = 'theme_mode';
  static const String keyLocale = 'locale';
  static const String keyBookmarks = 'bookmarks';
  static const String keyServerHost = 'server_host';

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;

  static String get appName => Environment.appName;
  static String get appVersion => Environment.appVersion;
}

class ApiEndpoints {
  static const String login = '/auth/login/';
  static const String register = '/auth/register/';
  static const String refresh = '/auth/refresh/';
  static const String logout = '/auth/logout/';

  static const String users = '/auth/users/';
  static const String firms = '/firms/';
  static const String myFirm = '/firms/my/';

  static const String laws = '/laws/';
  static const String articles = '/articles/';
  static const String search = '/search/';

  static const String clientLogin = '/clients/login/';
  static const String clientRegister = '/clients/register/';
  static const String clientPortal = '/clients/portal/';
  static const String visitorLookup = '/clients/visitor/lookup/';
  static const String publicLaws = '/clients/public/laws/';
  static const String publicFirms = '/clients/public/firms/';

  static const String cases = '/cases/';
  static const String clients = '/clients/';
  static const String tasks = '/tasks/';
  static const String invoices = '/invoices/';
  static const String documents = '/documents/';
  static const String firmStats = '/statistics/firm/';
  static const String systemStats = '/statistics/system/';
  static const String chatConversations = '/chat/conversations/';
  static const String chatMessages = '/chat/messages/';
  static const String auditLogs = '/audit/logs/';
  static const String calendar = '/calendar/';
  static const String sessions = '/cases/sessions/';
}

class ErrorMessages {
  static const String networkError = 'حدث خطأ في الاتصال بالشبكة';
  static const String serverError = 'حدث خطأ في الخادم';
  static const String unauthorized = 'جلسة غير صالحة. الرجاء تسجيل الدخول مرة أخرى';
  static const String notFound = 'المورد غير موجود';
  static const String badRequest = 'طلب غير صالح';
  static const String unknownError = 'حدث خطأ غير متوقع';

  static const String emailRequired = 'البريد الإلكتروني مطلوب';
  static const String emailInvalid = 'البريد الإلكتروني غير صالح';
  static const String passwordRequired = 'كلمة المرور مطلوبة';
  static const String passwordMinLength = 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
  static const String passwordsDoNotMatch = 'كلمة المرور غير متطابقة';
}
