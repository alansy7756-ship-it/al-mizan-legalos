import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../common/app_home_button.dart';
import '../common/role_switcher_dialog.dart';

class MainScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Widget>? actions;

  const MainScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userRole = auth.user?['role'] as String?;
    final t = AppLocalizations.of(context)!;
    final router = GoRouterState.of(context);
    final canPop = router.uri.toString() != '/login' &&
        router.uri.toString() != '/' &&
        !_isDashboardRoute(router.uri.toString(), userRole);

    return Scaffold(
      appBar: AppBar(
        leading: canPop
            ? IconButton(
                icon: Icon(Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_forward_ios_rounded
                    : Icons.arrow_back_ios_rounded),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    _goToDashboard(context, userRole);
                  }
                },
              )
            : null,
        title: Text(title ?? t.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horizontal_circle_rounded, color: AppTheme.goldColor),
            tooltip: 'تبديل الأدوار التجريبية',
            onPressed: () => RoleSwitcherDialog.show(context),
          ),
          const AppHomeButton(),
          ...?actions,
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              auth.logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: _buildBottomNav(context, userRole, t),
      drawer: _buildDrawer(context, userRole, auth, t),
    );
  }

  Widget? _buildBottomNav(BuildContext context, String? role, AppLocalizations t) {
    switch (role) {
      case 'engineer':
        return _modernBottomNav(context, [
          _NavItem(Icons.dashboard_rounded, t.navDashboard, '/engineer'),
          _NavItem(Icons.business_rounded, t.navFirms, '/engineer/firms'),
          _NavItem(Icons.monitor_heart_rounded, t.navMonitor, '/engineer/monitor'),
          _NavItem(Icons.assignment_rounded, t.navAuditLog, '/engineer/audit'),
        ]);
      case 'lead_lawyer':
        return _modernBottomNav(context, [
          _NavItem(Icons.dashboard_rounded, t.navDashboard, '/lead-lawyer'),
          _NavItem(Icons.group_rounded, t.navStaff, '/lead-lawyer/staff'),
          _NavItem(Icons.tune_rounded, t.navSettings, '/lead-lawyer/settings'),
        ]);
      case 'trainee':
        return _modernBottomNav(context, [
          _NavItem(Icons.dashboard_rounded, t.navDashboard, '/trainee'),
          _NavItem(Icons.folder_rounded, t.navCases, '/trainee/cases'),
          _NavItem(Icons.checklist_rounded, t.navTasks, '/trainee/tasks'),
          _NavItem(Icons.description_rounded, t.navDocuments, '/trainee/documents'),
        ]);
      case 'client':
        return _modernBottomNav(context, [
          _NavItem(Icons.dashboard_rounded, t.navDashboard, '/client'),
          _NavItem(Icons.folder_rounded, t.clientMyCase, '/client/my-case'),
          _NavItem(Icons.chat_rounded, t.navChat, '/client/chat'),
          _NavItem(Icons.payment_rounded, t.clientPayments, '/client/payments'),
        ]);
      default:
        return null;
    }
  }

  Widget _modernBottomNav(BuildContext context, List<_NavItem> items) {
    final currentPath = GoRouterState.of(context).uri.toString();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.primaryDarker : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final isActive = currentPath == item.route;
              return Expanded(
                child: GestureDetector(
                  onTap: () => context.go(item.route),
                  child: AnimatedContainer(
                    duration: AppTheme.fastDuration,
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.goldColor.withAlpha(15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: 22,
                          color: isActive
                              ? AppTheme.goldColor
                              : (isDark ? Colors.white54 : Colors.grey),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: isActive ? 11 : 10,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                            color: isActive
                                ? AppTheme.goldColor
                                : (isDark ? Colors.white54 : Colors.grey),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget? _buildDrawer(BuildContext context, String? role, AuthProvider auth, AppLocalizations t) {
    final firmName = auth.currentFirm?['name'] as String? ?? 'المكتب';
    final userEmail = auth.user?['email'] as String? ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (role == 'lead_lawyer') {
      return _leadLawyerDrawer(context, firmName, userEmail, auth, isDark);
    }

    final currentPath = GoRouterState.of(context).uri.toString();
    final genericItems = <_DrawerItem>[
      _DrawerItem(Icons.gavel_rounded, t.navLaws, '/laws'),
      _DrawerItem(Icons.search_rounded, t.navSearch, '/search'),
      _DrawerItem(Icons.auto_awesome_rounded, t.navAiAssistant, '/ai'),
    ];

    return Drawer(
      child: Column(
        children: [
          _drawerHeader(firmName, userEmail, isDark, showFirm: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: genericItems.map((item) {
                final active = currentPath == item.route;
                return _drawerItemTile(item, active, context);
              }).toList(),
            ),
          ),
          _drawerFooter(auth, isDark, context),
        ],
      ),
    );
  }

  Widget _drawerHeader(String firmName, String userEmail, bool isDark, {bool showFirm = true}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A1428), Color(0xFF1A2A4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.goldColor, AppTheme.goldLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.goldColor.withAlpha(60),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              showFirm ? Icons.account_balance_rounded : Icons.person_rounded,
              color: AppTheme.primaryDark,
              size: 26,
            ),
          ),
          const SizedBox(height: 16),
          if (showFirm) ...[
            Text(firmName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.emerald, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text('نشط', style: TextStyle(color: Colors.white.withAlpha(160), fontSize: 11)),
                const Spacer(),
                Text('LAW', style: TextStyle(color: AppTheme.goldColor.withAlpha(120), fontSize: 10, letterSpacing: 2)),
              ],
            ),
          ] else ...[
            Text(userEmail, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ],
      ),
    );
  }

  Widget _drawerItemTile(_DrawerItem item, bool active, BuildContext c) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: active ? AppTheme.goldColor.withAlpha(15) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: active ? Border.all(color: AppTheme.goldColor.withAlpha(30)) : null,
      ),
      child: ListTile(
        dense: true,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: active ? AppTheme.goldColor.withAlpha(25) : const Color(0xFF1A2A4A).withAlpha(40),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(item.icon, color: active ? AppTheme.goldColor : Colors.white54, size: 18),
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppTheme.goldColor : Colors.white70,
          ),
        ),
        trailing: active
            ? Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.goldColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null,
        onTap: () { Navigator.pop(c); c.go(item.route); },
      ),
    );
  }

  Widget _drawerFooter(AuthProvider auth, bool isDark, BuildContext c) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, color: Color(0xFF2A2A4E)),
        Consumer<LocaleProvider>(
          builder: (context, localeProvider, _) {
            final isAr = localeProvider.isArabic;
            return ListTile(
              dense: true,
              leading: Icon(Icons.language_rounded, color: Colors.white54, size: 18),
              title: Text(isAr ? 'English' : 'العربية', style: const TextStyle(fontSize: 13, color: Colors.white70)),
              trailing: const Icon(Icons.swap_horiz_rounded, color: Colors.white38, size: 18),
              onTap: () { localeProvider.toggleLanguage(); Navigator.pop(context); },
            );
          },
        ),
        ListTile(
          dense: true,
          leading: const Icon(Icons.logout_rounded, color: AppTheme.rose, size: 18),
          title: const Text('تسجيل الخروج', style: TextStyle(fontSize: 13, color: AppTheme.rose)),
          onTap: () { Navigator.pop(c); auth.logout(); c.go('/login'); },
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  bool _isDashboardRoute(String path, String? role) {
    if (path == '/') return true;
    if (path == '/login' || path == '/register' || path == '/firm-selection') return true;
    if (path == '/laws' || path == '/search' || path == '/ai' || path == '/library' || path == '/bookmarks') return true;
    switch (role) {
      case 'engineer':
        if (path == '/engineer' || path == '/engineer/firms' || path == '/engineer/monitor' || path == '/engineer/audit') return true;
      case 'lead_lawyer':
        if (path == '/lead-lawyer' || path == '/lead-lawyer/staff' || path == '/lead-lawyer/settings') return true;
      case 'trainee':
        if (path == '/trainee' || path == '/trainee/cases' || path == '/trainee/tasks' || path == '/trainee/documents') return true;
      case 'client':
        if (path == '/client' || path == '/client/my-case' || path == '/client/chat' || path == '/client/payments') return true;
    }
    return false;
  }

  void _goToDashboard(BuildContext context, String? role) {
    switch (role) {
      case 'engineer': context.go('/engineer'); break;
      case 'lead_lawyer': context.go('/lead-lawyer'); break;
      case 'trainee': context.go('/trainee'); break;
      case 'client': context.go('/client'); break;
      default: context.go('/');
    }
  }

  Widget _leadLawyerDrawer(BuildContext context, String firmName, String userEmail, AuthProvider auth, bool isDark) {
    final currentPath = GoRouterState.of(context).uri.toString();
    final items = <_DrawerItem>[
      _DrawerItem(Icons.dashboard_rounded, 'لوحة القيادة', '/lead-lawyer'),
      _DrawerItem(Icons.folder_rounded, 'ملفات القضايا', '/cases'),
      _DrawerItem(Icons.auto_awesome_rounded, 'المستشار الذكي', '/lead-lawyer/legal-advisor'),
      _DrawerItem(Icons.people_rounded, 'قاعدة الموكليين', '/clients'),
      _DrawerItem(Icons.calendar_month_rounded, 'الجدول والجلسات', '/lead-lawyer/calendar'),
      _DrawerItem(Icons.group_rounded, 'إدارة الفريق', '/lead-lawyer/staff'),
      _DrawerItem(Icons.receipt_long_rounded, 'المالية والتقارير', '/lead-lawyer/reports'),
      _DrawerItem(Icons.description_rounded, 'القوالب القانونية', '/lead-lawyer/procedures'),
      _DrawerItem(Icons.tune_rounded, 'إعدادات النظام', '/lead-lawyer/settings'),
    ];

    return Drawer(
      child: Column(
        children: [
          _drawerHeader(firmName, userEmail, isDark, showFirm: true),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: items.map((item) {
                final active = currentPath == item.route;
                return _drawerItemTile(item, active, context);
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Text('مؤشر الإنجاز العام', style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(100))),
                    const Spacer(),
                    Text('89%', style: TextStyle(fontSize: 10, color: AppTheme.goldColor.withAlpha(150))),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: 0.89,
                    backgroundColor: Colors.white.withAlpha(15),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.goldColor),
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          _drawerFooter(auth, isDark, context),
        ],
      ),
    );
  }
}

class _DrawerItem {
  final IconData icon;
  final String label;
  final String route;
  _DrawerItem(this.icon, this.label, this.route);
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  _NavItem(this.icon, this.label, this.route);
}
