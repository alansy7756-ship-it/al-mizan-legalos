import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'core/storage/local_cache_manager.dart';
import 'core/services/sync_service.dart';
import 'shared/providers/auth_provider.dart';
import 'shared/providers/theme_provider.dart';
import 'shared/providers/locale_provider.dart';
import 'shared/providers/dashboard_provider.dart';
import 'features/laws/presentation/providers/laws_provider.dart';
import 'features/clients/presentation/providers/clients_provider.dart';
import 'features/cases/presentation/providers/cases_provider.dart';
import 'features/tasks/presentation/providers/tasks_provider.dart';
import 'features/invoices/presentation/providers/invoices_provider.dart';
import 'features/documents/presentation/providers/documents_provider.dart';
import 'features/library/presentation/providers/library_provider.dart';
import 'features/lead_lawyer/presentation/providers/staff_provider.dart';
import 'features/client/presentation/providers/client_portal_provider.dart';
import 'features/lead_lawyer/presentation/providers/calendar_provider.dart';
import 'features/chat/presentation/providers/conversations_provider.dart';
import 'shared/providers/bookmarks_provider.dart';
import 'shared/providers/firms_provider.dart';
import 'shared/providers/audit_log_provider.dart';
import 'l10n/generated/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await LocalCacheManager.init();

  final prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatefulWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthProvider _authProvider;
  late final ThemeProvider _themeProvider;
  late final LocaleProvider _localeProvider;
  late final SyncService _syncService;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _themeProvider = ThemeProvider(prefs: widget.prefs);
    _localeProvider = LocaleProvider(prefs: widget.prefs);
    _syncService = SyncService()..startMonitoring();
  }

  @override
  void dispose() {
    _syncService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _themeProvider),
        ChangeNotifierProvider.value(value: _localeProvider),
        ChangeNotifierProvider.value(value: _syncService),
        ChangeNotifierProvider(create: (_) => LawsProvider()),
        ChangeNotifierProvider(create: (_) => ClientsProvider()),
        ChangeNotifierProvider(create: (_) => CasesProvider()),
        ChangeNotifierProvider(create: (_) => TasksProvider()),
        ChangeNotifierProvider(create: (_) => InvoicesProvider()),
        ChangeNotifierProvider(create: (_) => DocumentsProvider()),
        ChangeNotifierProvider(create: (_) => StaffProvider()),
        ChangeNotifierProvider(create: (_) => BookmarksProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ConversationsProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ChangeNotifierProvider(create: (_) => FirmsProvider()),
        ChangeNotifierProvider(create: (_) => AuditLogProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => ClientPortalProvider()),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, _) {
          return MaterialApp.router(
            title: AppLocalizations.of(context)?.appTitle ?? 'ميزان',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            routerConfig: createRouter(context.read<AuthProvider>()),
            locale: localeProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            localeResolutionCallback: (locale, supportedLocales) {
              for (final supported in supportedLocales) {
                if (supported.languageCode == locale?.languageCode) {
                  return supported;
                }
              }
              return supportedLocales.first;
            },
          );
        },
      ),
    );
  }
}
