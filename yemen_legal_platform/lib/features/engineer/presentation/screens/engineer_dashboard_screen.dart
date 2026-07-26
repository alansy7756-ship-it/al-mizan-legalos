import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/dashboard_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/section_header.dart';

class EngineerDashboardScreen extends StatefulWidget {
  const EngineerDashboardScreen({super.key});

  @override
  State<EngineerDashboardScreen> createState() => _EngineerDashboardScreenState();
}

class _EngineerDashboardScreenState extends State<EngineerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchSystemStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.watch<AuthProvider>();
    final dashboard = context.watch<DashboardProvider>();
    final stats = dashboard.systemStats;

    return MainScaffold(
      title: l10n.engineerDashboard,
      body: dashboard.isLoading && stats == null
          ? const LoadingWidget()
          : dashboard.error != null && stats == null
              ? ErrorDisplay(message: dashboard.error!, onRetry: () => dashboard.fetchSystemStats())
              : RefreshIndicator(
                  onRefresh: () => dashboard.fetchSystemStats(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeIn(slideOffset: const Offset(0, 0.06), child: _buildHeader(context, auth)),
                        const SizedBox(height: 24),
                        _buildStatsGrid(context, stats, auth.userFirms.length),
                        const SizedBox(height: 24),
                        FadeIn(delayMs: 150, slideOffset: const Offset(0, 0.06), child: _buildQuickActions(context)),
                        const SizedBox(height: 24),
                        FadeIn(delayMs: 250, slideOffset: const Offset(0, 0.06), child: _buildSystemHealth(context)),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.goldColor, AppTheme.goldLight],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppTheme.goldColor.withAlpha(50), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: const Icon(Icons.admin_panel_settings_rounded, color: AppTheme.primaryDark, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مرحباً بك يا مهندس', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(auth.user?['email'] as String? ?? '',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded, color: AppTheme.goldColor),
              onPressed: () => context.read<DashboardProvider>().fetchSystemStats(),
              tooltip: 'تحديث',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, SystemStats? stats, int firmsCount) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'إحصائيات النظام'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            FadeIn(delayMs: 50, child: _StatCard(
              icon: Icons.business_rounded,
              label: l10n.engineerTotalFirms,
              value: '${stats?.totalFirms ?? firmsCount}',
              color: AppTheme.goldColor,
            )),
            FadeIn(delayMs: 100, child: _StatCard(
              icon: Icons.people_rounded,
              label: l10n.engineerTotalUsers,
              value: '${stats?.totalUsers ?? '--'}',
              color: AppTheme.teal,
            )),
            FadeIn(delayMs: 150, child: _StatCard(
              icon: Icons.gavel_rounded,
              label: l10n.engineerActiveCases,
              value: '${stats?.activeCases ?? '--'}',
              color: const Color(0xFFE65100),
            )),
            FadeIn(delayMs: 200, child: _StatCard(
              icon: Icons.savings_rounded,
              label: 'الإيرادات',
              value: stats != null ? '${stats.totalRevenue.toStringAsFixed(0)} ريال' : '--',
              color: const Color(0xFF1565C0),
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.engineerQuickActions),
        Row(
          children: [
            Expanded(child: _ActionButton(
              icon: Icons.add_business_rounded,
              label: l10n.engineerAddFirm,
              onTap: () {},
            )),
            const SizedBox(width: 10),
            Expanded(child: _ActionButton(
              icon: Icons.people_outline_rounded,
              label: l10n.engineerFirmManagement,
              onTap: () => context.push('/engineer/firms'),
            )),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _ActionButton(
              icon: Icons.monitor_heart_rounded,
              label: l10n.engineerMonitorTitle,
              onTap: () => context.push('/engineer/monitor'),
            )),
            const SizedBox(width: 10),
            Expanded(child: _ActionButton(
              icon: Icons.receipt_long_rounded,
              label: l10n.engineerAuditLogTitle,
              onTap: () => context.push('/engineer/audit'),
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildSystemHealth(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.engineerSystemHealth),
        GlassCard(
          child: Column(
            children: [
              _HealthIndicator(label: l10n.monitorServerStatus, status: l10n.commonActive, isGood: true),
              const Divider(height: 1),
              _HealthIndicator(label: 'قاعدة البيانات', status: 'متصل', isGood: true),
              const Divider(height: 1),
              _HealthIndicator(label: 'Redis', status: 'غير مثبت', isGood: false),
              const Divider(height: 1),
              _HealthIndicator(label: l10n.monitorStorage, status: 'غير متاح', isGood: false),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color.withAlpha(25), color.withAlpha(10)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.goldColor.withAlpha(20), AppTheme.goldColor.withAlpha(8)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: AppTheme.goldColor),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12)),
        ],
      ),
    );
  }
}

class _HealthIndicator extends StatelessWidget {
  final String label;
  final String status;
  final bool isGood;

  const _HealthIndicator({required this.label, required this.status, required this.isGood});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            isGood ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            color: isGood ? AppTheme.emerald : AppTheme.rose,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 14)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isGood ? AppTheme.emerald.withAlpha(20) : AppTheme.rose.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(fontSize: 12, color: isGood ? AppTheme.emerald : AppTheme.rose, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
