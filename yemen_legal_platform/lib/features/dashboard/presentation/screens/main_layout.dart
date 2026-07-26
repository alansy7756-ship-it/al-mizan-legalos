import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/providers/auth_provider.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  bool _isRailExtended = true;

  final List<_NavigationItem> _navItems = [
    _NavigationItem(label: 'الرئيسية', icon: Icons.dashboard_rounded, route: '/engineer'),
    _NavigationItem(label: 'القضايا', icon: Icons.gavel_rounded, route: '/cases'),
    _NavigationItem(label: 'المالية والفواتير', icon: Icons.receipt_long_rounded, route: '/lawyer/invoices'),
    _NavigationItem(label: 'العملاء', icon: Icons.people_rounded, route: '/clients'),
    _NavigationItem(label: 'المهام', icon: Icons.task_alt_rounded, route: '/tasks'),
    _NavigationItem(label: 'المساعد الذكي', icon: Icons.psychology_rounded, route: '/ai'),
    _NavigationItem(label: 'مراقبة النظام', icon: Icons.monitor_rounded, route: '/engineer/monitor'),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;

    return Scaffold(
      body: isDesktop ? _buildDesktopLayout(context) : _buildMobileLayout(context),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      children: [
        // Collapsible Navigation Rail
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: _isRailExtended ? 240 : 80,
          color: AppTheme.bgSecondary,
          child: Column(
            children: [
              // Header / Logo
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.account_balance_rounded, color: AppTheme.bgPrimary, size: 24),
                    ),
                    if (_isRailExtended) ...[
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'ميزان القانوني',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textHeading,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(color: AppTheme.goldBorder, height: 1),
              // Navigation Links
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: _navItems.length,
                  itemBuilder: (context, index) {
                    final item = _navItems[index];
                    final isSelected = _selectedIndex == index;
                    return InkWell(
                      onTap: () {
                        setState(() => _selectedIndex = index);
                        context.go(item.route);
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.goldGradient : null,
                          color: isSelected ? null : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              color: isSelected ? AppTheme.bgPrimary : AppTheme.textSubtitle,
                              size: 22,
                            ),
                            if (_isRailExtended) ...[
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    color: isSelected ? AppTheme.bgPrimary : AppTheme.textBody,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Toggle Rail Button
              IconButton(
                icon: Icon(_isRailExtended ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded, color: AppTheme.textSubtitle),
                onPressed: () => setState(() => _isRailExtended = !_isRailExtended),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        // Main Content Area & Universal Header
        Expanded(
          child: Column(
            children: [
              _buildUniversalHeader(context),
              Expanded(
                child: Container(
                  color: AppTheme.bgPrimary,
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        _buildUniversalHeader(context),
        Expanded(
          child: Container(
            color: AppTheme.bgPrimary,
            child: widget.child,
          ),
        ),
      ],
    );
  }

  Widget _buildUniversalHeader(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppTheme.bgSecondary,
        border: Border(bottom: BorderSide(color: AppTheme.goldBorder)),
      ),
      child: Row(
        children: [
          // Breadcrumb or Title
          const Text(
            'لوحة التحكم الهندسية والمالية',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textHeading),
          ),
          const Spacer(),
          // Global Search Bar Trigger (Cmd/Ctrl + K)
          Container(
            width: 240,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.bgPrimary,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.goldBorder),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, size: 18, color: AppTheme.textSubtitle),
                const SizedBox(width: 8),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'بحث عام (Cmd + K)...',
                      hintStyle: TextStyle(fontSize: 12, color: AppTheme.textSubtitle),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Quick Add Menu (+)
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_rounded, color: AppTheme.bgPrimary, size: 20),
            ),
            onSelected: (value) {
              if (value == 'case') context.push('/cases/new');
              if (value == 'invoice') context.push('/lawyer/invoices');
              if (value == 'client') context.push('/clients/new');
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'case', child: Text('جديد: قضية')),
              const PopupMenuItem(value: 'client', child: Text('جديد: عميل')),
              const PopupMenuItem(value: 'invoice', child: Text('جديد: فاتورة')),
            ],
          ),
          const SizedBox(width: 16),
          // Role Switcher / Profile
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: AppTheme.textBody),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          Consumer<AuthProvider>(
            builder: (context, auth, _) => CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.goldPrimary,
              child: Text(
                auth.user?['first_name'] != null ? auth.user!['first_name'][0].toUpperCase() : 'M',
                style: const TextStyle(color: AppTheme.bgPrimary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationItem {
  final String label;
  final IconData icon;
  final String route;

  _NavigationItem({required this.label, required this.icon, required this.route});
}
