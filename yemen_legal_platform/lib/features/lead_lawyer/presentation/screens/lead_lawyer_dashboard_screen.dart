import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/dashboard_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/staff_provider.dart';

class LeadLawyerDashboardScreen extends StatefulWidget {
  const LeadLawyerDashboardScreen({super.key});

  @override
  State<LeadLawyerDashboardScreen> createState() => _LeadLawyerDashboardScreenState();
}

class _LeadLawyerDashboardScreenState extends State<LeadLawyerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentFirm?['id'] != null) {
        context.read<DashboardProvider>().fetchFirmStats();
        context.read<StaffProvider>().fetchStaff(firmId: auth.currentFirm?['id'] as int?);
      }
    });
  }

  int _calculateRemainingDays(String? dateStr) {
    if (dateStr == null) return 0;
    try {
      final endDate = DateTime.parse(dateStr);
      final difference = endDate.difference(DateTime.now()).inDays;
      return difference > 0 ? difference : 0;
    } catch (_) {
      return 0;
    }
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} ر.ي';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MainScaffold(
      title: l10n.leadLawyerDashboard,
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryDarker],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              )
            : null,
        child: Consumer<DashboardProvider>(
          builder: (context, dp, _) {
            if (dp.isLoading) return const LoadingWidget();
            if (dp.error != null) {
              return ErrorDisplay(
                message: dp.error!,
                onRetry: dp.fetchFirmStats,
              );
            }

            final stats = dp.firmStats;
            final remainingDays = _calculateRemainingDays(auth.currentFirm?['subscription_end_date'] as String?);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Header ---
                  FadeIn(
                    slideOffset: const Offset(0, 0.04),
                    child: _buildHeader(context, auth, remainingDays),
                  ),
                  const SizedBox(height: 20),

                  // --- Subscription Card ---
                  if (auth.currentFirm?['is_activated'] == true) ...[
                    FadeIn(
                      delayMs: 50,
                      child: _buildSubscriptionStatus(context, remainingDays),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // --- Stats Grid ---
                  _buildStatsGrid(context, stats),
                  const SizedBox(height: 24),

                  // --- AI Smart Assistant ---
                  FadeIn(
                    delayMs: 150,
                    slideOffset: const Offset(0, 0.04),
                    child: _buildAiBanner(context),
                  ),
                  const SizedBox(height: 24),

                  // --- Quick Action Grid ---
                  FadeIn(
                    delayMs: 200,
                    slideOffset: const Offset(0, 0.04),
                    child: _buildQuickActions(context),
                  ),
                  const SizedBox(height: 24),

                  // --- Financial Summary Card ---
                  FadeIn(
                    delayMs: 250,
                    slideOffset: const Offset(0, 0.04),
                    child: _buildFinancialSummary(context, stats),
                  ),
                  const SizedBox(height: 24),

                  // --- Team Card ---
                  FadeIn(
                    delayMs: 300,
                    slideOffset: const Offset(0, 0.04),
                    child: _buildTeamSection(context),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth, int remainingDays) {
    final name = auth.user?['first_name'] != null 
        ? '${auth.user?['first_name']} ${auth.user?['last_name'] ?? ''}' 
        : auth.user?['username'] ?? 'محام رئيسي';

    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.goldColor, AppTheme.goldLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.goldColor.withAlpha(60),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.gavel_rounded, color: AppTheme.primaryDarker, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً بك، سيادة المحامي',
                  style: TextStyle(
                    color: AppTheme.goldColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, fontFamily: 'Cairo'),
                ),
                const SizedBox(height: 2),
                Text(
                  auth.currentFirm?['name'] as String? ?? 'المكتب القانوني',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.goldColor.withAlpha(50), width: 1),
            ),
            child: IconButton(
              icon: const Icon(Icons.sync_rounded, color: AppTheme.goldColor, size: 22),
              onPressed: () {
                final auth = context.read<AuthProvider>();
                context.read<DashboardProvider>().fetchFirmStats();
                context.read<StaffProvider>().fetchStaff(firmId: auth.currentFirm?['id'] as int?);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionStatus(BuildContext context, int remainingDays) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(25),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.withAlpha(60), width: 1),
            ),
            child: const Icon(Icons.verified_rounded, color: Colors.green, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الترخيص نشط ومفعّل بكود ذهبي ميزان',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green),
                ),
                const SizedBox(height: 3),
                Text(
                  remainingDays > 0 
                      ? 'متبقي على تاريخ صلاحية اشتراكك: $remainingDays يوم'
                      : 'ينتهي اشتراكك اليوم. يرجى التجديد قريباً.',
                  style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(20),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppTheme.goldColor.withAlpha(50)),
            ),
            child: const Text(
              'نشط',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.goldColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, FirmStats? stats) {
    if (stats == null) return const SizedBox.shrink();
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.45,
      children: [
        FadeIn(
          delayMs: 50,
          slideOffset: const Offset(0, 0.05),
          child: _buildStatCard(context, Icons.gavel_rounded, 'القضايا', stats.activeCases, stats.totalCases, 'نشط / إجمالي', AppTheme.goldColor),
        ),
        FadeIn(
          delayMs: 100,
          slideOffset: const Offset(0, 0.05),
          child: _buildStatCard(context, Icons.people_rounded, 'العملاء', stats.totalClients, stats.newClients30d, 'جديد (30 يوم)', AppTheme.emerald),
        ),
        FadeIn(
          delayMs: 150,
          slideOffset: const Offset(0, 0.05),
          child: _buildStatCard(context, Icons.checklist_rounded, 'المهام', stats.completedTasks, stats.totalTasks, 'مكتمل / إجمالي', AppTheme.steelBlue),
        ),
        FadeIn(
          delayMs: 200,
          slideOffset: const Offset(0, 0.05),
          child: _buildStatCard(context, Icons.receipt_rounded, 'الفواتير', stats.paidInvoices, stats.totalInvoices, 'مدفوع / إجمالي', AppTheme.teal),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, IconData icon, String label, int value, int total, String subtitle, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white70)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withAlpha(40)),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$value',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: color,
                      fontFamily: 'Cairo',
                      height: 1,
                    ),
                  ),
                  if (total > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '/ $total',
                      style: TextStyle(fontSize: 14, color: Colors.grey[400], height: 1.4),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAiBanner(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryDarker, Color(0xFF1B223D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.goldColor.withAlpha(15),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.goldColor, AppTheme.goldLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.psychology_rounded, color: AppTheme.primaryDarker, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المستشار القانوني الذكي (AI)',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'صياغة الدفاع، تحليل الدعاوى ومراجعة القوانين بدقة الذكاء الاصطناعي',
                  style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 11, height: 1.3),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => context.push('/ai'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.goldColor,
              foregroundColor: AppTheme.primaryDarker,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('استشارة', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'إجراءات سريعة',
          actionLabel: 'عرض الكل',
          actionIcon: Icons.arrow_forward_ios_rounded,
          onAction: () => context.push('/cases'),
        ),
        Row(
          children: [
            Expanded(child: _ActionCard(icon: Icons.person_add_rounded, label: 'إضافة عميل', onTap: () => context.push('/clients/add'))),
            const SizedBox(width: 12),
            Expanded(child: _ActionCard(icon: Icons.gavel_rounded, label: 'قضية جديدة', onTap: () => context.push('/cases/add'))),
            const SizedBox(width: 12),
            Expanded(child: _ActionCard(icon: Icons.checklist_rounded, label: 'لوحة المهام', onTap: () => context.push('/tasks'))),
            const SizedBox(width: 12),
            Expanded(child: _ActionCard(icon: Icons.receipt_rounded, label: 'الفواتير', onTap: () => context.push('/invoices'))),
          ],
        ),
      ],
    );
  }

  Widget _buildTeamSection(BuildContext context) {
    final l = context.l10n;
    return Consumer<StaffProvider>(
      builder: (context, sp, _) {
        final team = sp.staff.where((m) => m.role != 'lead_lawyer').toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'أعضاء الفريق ومساعديك',
              actionLabel: l.commonEdit,
              actionIcon: Icons.arrow_forward_ios_rounded,
              onAction: () => context.push('/lead-lawyer/staff'),
            ),
            GlassCard(
              padding: const EdgeInsets.all(6),
              child: Column(
                children: [
                  if (team.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'لا يوجد أعضاء في فريقك حتى الآن',
                          style: TextStyle(color: Colors.grey[500], fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                    )
                  else
                    ...team.map((m) => Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.white.withAlpha(10), width: 0.5)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppTheme.primaryDark, Color(0xFF1B223D)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 1),
                          ),
                          child: Center(
                            child: Text(
                              m.fullName.isNotEmpty ? m.fullName[0] : '؟',
                              style: const TextStyle(color: AppTheme.goldColor, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ),
                        title: Text(m.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text(m.roleName, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.goldColor.withAlpha(12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.goldColor.withAlpha(30)),
                          ),
                          child: const Text('متصل', style: TextStyle(color: AppTheme.goldColor, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFinancialSummary(BuildContext context, FirmStats? stats) {
    if (stats == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'الملخص المالي والتمويل'),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _financeItem(
                      _formatCurrency(stats.totalRevenue),
                      'إيرادات محصلة',
                      AppTheme.emerald,
                      Icons.trending_up_rounded,
                    ),
                  ),
                  Container(width: 1, height: 52, color: Colors.white.withAlpha(15)),
                  Expanded(
                    child: _financeItem(
                      _formatCurrency(stats.pendingRevenue),
                      'مستحقات مطلوبة',
                      AppTheme.goldColor,
                      Icons.schedule_rounded,
                    ),
                  ),
                  Container(width: 1, height: 52, color: Colors.white.withAlpha(15)),
                  Expanded(
                    child: _financeItem(
                      '${stats.totalUsers}',
                      'إجمالي المحامين',
                      AppTheme.steelBlue,
                      Icons.people_alt_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _financeItem(String value, String label, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color, fontFamily: 'Cairo'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[400], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.goldColor.withAlpha(25), AppTheme.goldColor.withAlpha(10)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.goldColor.withAlpha(35), width: 1),
            ),
            child: Icon(icon, size: 28, color: AppTheme.goldColor),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: -0.1),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
