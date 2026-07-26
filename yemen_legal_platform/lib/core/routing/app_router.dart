import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../shared/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/client_login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/firm_selection_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/activation_screen.dart';
import '../../features/client/presentation/screens/client_case_detail_screen.dart';
import '../../features/public/presentation/screens/visitor_entry_screen.dart';
import '../../features/public/presentation/screens/visitor_browse_screen.dart';
import '../../features/engineer/presentation/screens/subscriptions_screen.dart';
import '../../features/lead_lawyer/presentation/screens/reports_screen.dart';
import '../../features/lead_lawyer/presentation/screens/invitations_screen.dart';
import '../../features/lead_lawyer/presentation/screens/procedures_screen.dart';
import '../../features/lead_lawyer/presentation/screens/performance_dashboard_screen.dart';
import '../../features/lead_lawyer/presentation/screens/legal_advisor_screen.dart';
import '../../features/lead_lawyer/presentation/screens/clients_database_screen.dart';
import '../../features/lead_lawyer/presentation/screens/calendar_view_screen.dart';
import '../../features/lead_lawyer/presentation/screens/settings_screen.dart';
import '../../features/trainee/presentation/screens/trainee_case_detail_screen.dart';
import '../../features/tasks/presentation/screens/task_detail_screen.dart';
import '../../features/invoices/presentation/screens/invoice_detail_screen.dart';
import '../../features/invoices/presentation/screens/invoice_form_screen.dart';
import '../../features/documents/presentation/screens/document_view_screen.dart';
import '../../features/engineer/presentation/screens/engineer_dashboard_screen.dart';
import '../../features/engineer/presentation/screens/firms_list_screen.dart';
import '../../features/engineer/presentation/screens/firm_detail_screen.dart';
import '../../features/engineer/presentation/screens/system_monitor_screen.dart';
import '../../features/engineer/presentation/screens/audit_log_screen.dart';
import '../../features/lead_lawyer/presentation/screens/lead_lawyer_dashboard_screen.dart';
import '../../features/lead_lawyer/presentation/screens/staff_management_screen.dart';
import '../../features/lead_lawyer/presentation/screens/firm_settings_screen.dart';
import '../../features/trainee/presentation/screens/trainee_dashboard_screen.dart';
import '../../features/trainee/presentation/screens/trainee_cases_screen.dart';
import '../../features/trainee/presentation/screens/trainee_tasks_screen.dart';
import '../../features/client/presentation/screens/client_dashboard_screen.dart';
import '../../features/client/presentation/screens/client_my_case_screen.dart';
import '../../features/client/presentation/screens/client_payments_screen.dart';
import '../../features/client/presentation/screens/client_appointments_screen.dart';
import '../../features/laws/presentation/screens/laws_list_screen.dart';
import '../../features/laws/presentation/screens/law_detail_screen.dart';
import '../../features/laws/presentation/screens/article_detail_screen.dart';
import '../../features/laws/presentation/screens/search_screen.dart';
import '../../features/laws/presentation/screens/bookmarks_screen.dart';
import '../../features/clients/presentation/screens/clients_list_screen.dart';
import '../../features/clients/presentation/screens/client_detail_screen.dart';
import '../../features/clients/presentation/screens/client_form_screen.dart';
import '../../features/cases/presentation/screens/cases_list_screen.dart';
import '../../features/cases/presentation/screens/case_detail_screen.dart';
import '../../features/cases/presentation/screens/case_form_screen.dart';
import '../../features/tasks/presentation/screens/tasks_kanban_screen.dart';
import '../../features/invoices/presentation/screens/invoices_list_screen.dart';
import '../../features/documents/presentation/screens/documents_list_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/conversations_list_screen.dart';
import '../../features/ai/presentation/screens/ai_assistant_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/library/presentation/screens/library_screen.dart';
import 'route_names.dart';
import 'guards/role_guard.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

Widget _roleGuard(List<String> roles, Widget child) => RoleGuard(allowedRoles: roles, child: child);

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.home,
    refreshListenable: auth,
    redirect: (BuildContext context, GoRouterState state) {
      final authStatus = auth.status;
      final location = state.matchedLocation;
      final isAuthRoute = location == RouteNames.login ||
          location == RouteNames.register;
      final isFirmRoute = location == RouteNames.firmSelection;
      final isVisitorRoute = location == RouteNames.visitorEntry ||
          location == RouteNames.visitorBrowse ||
          location == RouteNames.clientLogin;
      final isActivationRoute = location == RouteNames.activation;

      if (authStatus == AuthStatus.uninitialized) return null;
      if (authStatus == AuthStatus.loading) return null;

      if (authStatus == AuthStatus.unauthenticated && !isAuthRoute && !isVisitorRoute) {
        return RouteNames.login;
      }
      if (authStatus == AuthStatus.firmRequired && !isFirmRoute && !isAuthRoute) {
        return RouteNames.firmSelection;
      }
      
      if (authStatus == AuthStatus.authenticated) {
        final role = auth.user?['role'] as String?;
        final isLawyerOrTrainee = role == 'lead_lawyer' || role == 'trainee';
        final isActivated = auth.currentFirm?['is_activated'] as bool? ?? false;

        if (isLawyerOrTrainee && !isActivated && !isActivationRoute) {
          return RouteNames.activation;
        }
        if (isLawyerOrTrainee && isActivated && isActivationRoute) {
          return _dashboardRoute(auth);
        }
        if (isAuthRoute) {
          return _dashboardRoute(auth);
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const _DashboardRedirect(),
      ),
      GoRoute(
        path: RouteNames.login,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.register,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.firmSelection,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const FirmSelectionScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.activation,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const ActivationScreen(),
        ),
      ),
      // Client login (phone-based)
      GoRoute(
        path: RouteNames.clientLogin,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const ClientLoginScreen(),
        ),
      ),
      // Visitor routes (no auth required)
      GoRoute(
        path: RouteNames.visitorEntry,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const VisitorEntryScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.visitorBrowse,
        pageBuilder: (context, state) => NoTransitionPage(
          child: const VisitorBrowseScreen(),
        ),
      ),
      // Engineer routes
      GoRoute(
        path: '/engineer',
        builder: (context, state) => _roleGuard(['engineer'], const EngineerDashboardScreen()),
        routes: [
          GoRoute(path: 'firms', builder: (context, state) => _roleGuard(['engineer'], const FirmsListScreen())),
          GoRoute(
            path: 'firms/:id',
            builder: (context, state) => _roleGuard(['engineer'], FirmDetailScreen(firmId: int.parse(state.pathParameters['id']!))),
          ),
          GoRoute(path: 'monitor', builder: (context, state) => _roleGuard(['engineer'], const SystemMonitorScreen())),
          GoRoute(path: 'audit', builder: (context, state) => _roleGuard(['engineer'], const AuditLogScreen())),
          GoRoute(path: 'subscriptions', builder: (context, state) => _roleGuard(['engineer'], const SubscriptionsScreen())),
        ],
      ),
      // Lead Lawyer routes
      GoRoute(
        path: '/lead-lawyer',
        builder: (context, state) => _roleGuard(['lead_lawyer'], const LeadLawyerDashboardScreen()),
        routes: [
          GoRoute(path: 'staff', builder: (context, state) => _roleGuard(['lead_lawyer'], const StaffManagementScreen())),
          GoRoute(path: 'settings', builder: (context, state) => _roleGuard(['lead_lawyer'], const FirmSettingsScreen())),
          GoRoute(path: 'reports', builder: (context, state) => _roleGuard(['lead_lawyer'], const ReportsScreen())),
          GoRoute(path: 'invitations', builder: (context, state) => _roleGuard(['lead_lawyer'], const InvitationsScreen())),
          GoRoute(path: 'procedures', builder: (context, state) => _roleGuard(['lead_lawyer'], const ProceduresScreen())),
          GoRoute(path: 'performance', builder: (context, state) => _roleGuard(['lead_lawyer'], const PerformanceDashboardScreen())),
          GoRoute(path: 'legal-advisor', builder: (context, state) => _roleGuard(['lead_lawyer'], const LegalAdvisorScreen())),
          GoRoute(path: 'clients-db', builder: (context, state) => _roleGuard(['lead_lawyer'], const ClientsDatabaseScreen())),
          GoRoute(path: 'calendar', builder: (context, state) => _roleGuard(['lead_lawyer'], const CalendarViewScreen())),
          GoRoute(path: 'settings', builder: (context, state) => _roleGuard(['lead_lawyer'], const SettingsScreen())),
        ],
      ),
      // Trainee routes
      GoRoute(
        path: '/trainee',
        builder: (context, state) => _roleGuard(['trainee'], const TraineeDashboardScreen()),
        routes: [
          GoRoute(path: 'cases', builder: (context, state) => _roleGuard(['trainee'], const TraineeCasesScreen())),
          GoRoute(
            path: 'cases/:id',
            builder: (context, state) => _roleGuard(['trainee'], TraineeCaseDetailScreen(caseId: int.parse(state.pathParameters['id']!))),
          ),
          GoRoute(path: 'tasks', builder: (context, state) => _roleGuard(['trainee'], const TraineeTasksScreen())),
          GoRoute(path: 'documents', builder: (context, state) => _roleGuard(['trainee'], const DocumentsListScreen())),
        ],
      ),
      // Client routes
      GoRoute(
        path: '/client',
        builder: (context, state) => _roleGuard(['client'], const ClientDashboardScreen()),
        routes: [
          GoRoute(path: 'my-case', builder: (context, state) => _roleGuard(['client'], const ClientMyCaseScreen())),
          GoRoute(path: 'case/:id', builder: (context, state) => _roleGuard(['client'], ClientCaseDetailScreen(caseId: int.parse(state.pathParameters['id']!)))),
          GoRoute(path: 'chat', builder: (context, state) => _roleGuard(['client'], const ConversationsListScreen())),
          GoRoute(path: 'documents', builder: (context, state) => _roleGuard(['client'], const DocumentsListScreen())),
          GoRoute(path: 'payments', builder: (context, state) => _roleGuard(['client'], const ClientPaymentsScreen())),
          GoRoute(path: 'appointments', builder: (context, state) => _roleGuard(['client'], const ClientAppointmentsScreen())),
        ],
      ),
      // Laws routes
      GoRoute(path: '/laws', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], const LawsListScreen())),
      GoRoute(path: '/laws/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], LawDetailScreen(lawId: int.parse(state.pathParameters['id']!)))),
      GoRoute(path: '/articles/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], ArticleDetailScreen(articleId: int.parse(state.pathParameters['id']!)))),
      GoRoute(
        path: '/laws/:lawId/articles/:articleId',
        builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], ArticleDetailScreen(articleId: int.parse(state.pathParameters['articleId']!))),
      ),
      GoRoute(path: '/search', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], const SearchScreen())),
      GoRoute(path: '/bookmarks', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], const BookmarksScreen())),
      // Clients routes
      GoRoute(path: '/clients', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const ClientsListScreen())),
      GoRoute(path: '/clients/add', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const ClientFormScreen())),
      GoRoute(path: '/clients/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], ClientDetailScreen(clientId: int.parse(state.pathParameters['id']!)))),
      GoRoute(path: '/clients/:id/edit', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], ClientFormScreen(client: null))),
      GoRoute(path: '/cases', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const CasesListScreen())),
      GoRoute(path: '/cases/add', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const CaseFormScreen())),
      GoRoute(path: '/cases/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], CaseDetailScreen(caseId: int.parse(state.pathParameters['id']!)))),
      // Tasks routes
      GoRoute(path: '/tasks', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const TasksKanbanScreen())),
      GoRoute(path: '/tasks/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], TaskDetailScreen(taskId: int.parse(state.pathParameters['id']!)))),
      // Invoices routes
      GoRoute(path: '/invoices', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const InvoicesListScreen())),
      GoRoute(path: '/invoices/add', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const InvoiceFormScreen())),
      GoRoute(path: '/invoices/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], InvoiceDetailScreen(invoiceId: int.parse(state.pathParameters['id']!)))),
      // Documents routes
      GoRoute(path: '/documents', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const DocumentsListScreen())),
      GoRoute(path: '/documents/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], DocumentViewScreen(documentId: int.parse(state.pathParameters['id']!)))),
      // Chat routes
      GoRoute(path: '/chat', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], const ConversationsListScreen())),
      GoRoute(path: '/chat/:id', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client'], ChatScreen(conversationId: int.parse(state.pathParameters['id']!)))),
      // AI routes
      GoRoute(path: '/ai', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee', 'client', 'engineer'], const AiAssistantScreen())),
      // Calendar routes
      GoRoute(path: '/calendar', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const CalendarScreen())),
      // Library routes
      GoRoute(path: '/library', builder: (context, state) => _roleGuard(['lead_lawyer', 'trainee'], const LibraryScreen())),
    ],
  );
}

String _dashboardRoute(AuthProvider auth) {
  final role = auth.user?['role'] as String?;
  switch (role) {
    case 'engineer': return '/engineer';
    case 'lead_lawyer': return '/lead-lawyer';
    case 'trainee': return '/trainee';
    case 'client': return '/client';
    default: return '/';
  }
}

class _DashboardRedirect extends StatelessWidget {
  const _DashboardRedirect();
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.status == AuthStatus.uninitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (auth.status == AuthStatus.authenticated) {
      final role = auth.user?['role'] as String?;
      switch (role) {
        case 'engineer': return const EngineerDashboardScreen();
        case 'lead_lawyer': return const LeadLawyerDashboardScreen();
        case 'trainee': return const TraineeDashboardScreen();
        case 'client': return const ClientDashboardScreen();
        default: return const LoginScreen();
      }
    }
    return const LoginScreen();
  }
}
