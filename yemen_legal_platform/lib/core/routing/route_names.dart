class RouteNames {
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String firmSelection = '/firm-selection';
  static const String forgotPassword = '/forgot-password';
  static const String activation = '/activation';

  static const String engineerDashboard = '/engineer';
  static const String engineerFirms = '/engineer/firms';
  static const String engineerFirmDetail = '/engineer/firms/:id';
  static const String engineerSubscriptions = '/engineer/subscriptions';
  static const String engineerMonitor = '/engineer/monitor';
  static const String engineerAuditLog = '/engineer/audit';

  static const String leadLawyerDashboard = '/lead-lawyer';
  static const String leadLawyerStaff = '/lead-lawyer/staff';
  static const String leadLawyerSettings = '/lead-lawyer/settings';
  static const String leadLawyerReports = '/lead-lawyer/reports';
  static const String leadLawyerInvitations = '/lead-lawyer/invitations';

  static const String traineeDashboard = '/trainee';
  static const String traineeCases = '/trainee/cases';
  static const String traineeCaseDetail = '/trainee/cases/:id';
  static const String traineeTasks = '/trainee/tasks';
  static const String traineeDocuments = '/trainee/documents';

  static const String clientDashboard = '/client';
  static const String clientMyCase = '/client/my-case';
  static const String clientCaseDetail = '/client/case/:id';
  static const String clientDocuments = '/client/documents';
  static const String clientChat = '/client/chat';
  static const String clientPayments = '/client/payments';
  static const String clientAppointments = '/client/appointments';

  static const String clientLogin = '/client-login';
  static const String visitorEntry = '/visitor';
  static const String visitorBrowse = '/visitor/browse';

  static const String publicLaws = '/laws';
  static const String publicLawDetail = '/laws/:id';
  static const String publicArticleDetail = '/laws/:lawId/articles/:articleId';
  static const String publicSearch = '/search';

  static const String clientsList = '/clients';
  static const String clientDetail = '/clients/:id';
  static const String clientEdit = '/clients/:id/edit';
  static const String addClient = '/clients/add';

  static const String casesList = '/cases';
  static const String caseDetail = '/cases/:id';
  static const String addCase = '/cases/add';

  static const String tasksKanban = '/tasks';
  static const String taskDetail = '/tasks/:id';

  static const String invoicesList = '/invoices';
  static const String invoiceDetail = '/invoices/:id';

  static const String documentsList = '/documents';
  static const String documentView = '/documents/:id';

  static const String chatConversations = '/chat';
  static const String chatDetail = '/chat/:conversationId';

  static const String aiAssistant = '/ai';

  static const String calendar = '/calendar';
}
