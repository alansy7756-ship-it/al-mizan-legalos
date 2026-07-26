import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/client_portal_provider.dart';

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ClientPortalProvider>();
      provider.fetchProfile();
      provider.fetchMyCases();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final portal = context.watch<ClientPortalProvider>();

    return MainScaffold(
      title: context.l10n.clientDashboard,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeIn(slideOffset: const Offset(0, 0.06), child: _buildHeader(context, auth, portal)),
            const SizedBox(height: 20),
            FadeIn(delayMs: 100, slideOffset: const Offset(0, 0.06), child: _buildMyCase(context, portal)),
            const SizedBox(height: 20),
            FadeIn(delayMs: 200, slideOffset: const Offset(0, 0.06), child: _buildQuickLinks(context)),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth, ClientPortalProvider portal) {
    final name = portal.profile?['name'] as String? ?? auth.user?['name'] as String? ?? auth.user?['first_name'] as String? ?? 'عميلنا العزيز';
    final firmName = portal.profile?['firm_name'] as String? ?? auth.currentFirm?['name'] as String? ?? 'المكتب القانوني';
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: const Color(0xFF1565C0).withAlpha(50), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مرحباً، $name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(firmName, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyCase(BuildContext context, ClientPortalProvider portal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: context.l10n.clientMyCase,
          actionLabel: 'تفاصيل',
          actionIcon: Icons.arrow_forward_ios_rounded,
          onAction: () => context.push('/client/my-case'),
        ),
        GlassCard(
          padding: const EdgeInsets.all(4),
          child: portal.isLoading
              ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
              : portal.myCases.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.gavel_rounded, size: 40, color: Colors.grey[300]),
                            const SizedBox(height: 8),
                            Text('لا توجد قضايا مسجلة', style: TextStyle(color: Colors.grey[500])),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: portal.myCases.take(3).map((c) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        onTap: () => context.push('/client/case/${c.id}'),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [AppTheme.goldColor.withAlpha(20), AppTheme.goldColor.withAlpha(8)],
                              begin: Alignment.topLeft, end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 22),
                        ),
                        title: Text(c.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (c.caseNumber.isNotEmpty)
                              Text('رقم: ${c.caseNumber}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.status == 'open' ? AppTheme.emerald.withAlpha(20) : Colors.grey.withAlpha(20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            c.status == 'open' ? 'نشط' : c.status == 'closed' ? 'مغلقة' : c.status,
                            style: TextStyle(color: c.status == 'open' ? AppTheme.emerald : Colors.grey[600],
                              fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      )).toList(),
                    ),
        ),
      ],
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'روابط سريعة'),
        Row(
          children: [
            Expanded(child: _QuickLinkCard(icon: Icons.chat_rounded, label: 'محادثة',
              onTap: () => context.push('/client/chat'), color: Colors.blue)),
            const SizedBox(width: 10),
            Expanded(child: _QuickLinkCard(icon: Icons.description_rounded, label: context.l10n.documentsTitle,
              onTap: () => context.push('/client/documents'), color: Colors.orange)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _QuickLinkCard(icon: Icons.receipt_rounded, label: context.l10n.invoicesTitle,
              onTap: () => context.push('/client/payments'), color: Colors.purple)),
            const SizedBox(width: 10),
            Expanded(child: _QuickLinkCard(icon: Icons.calendar_month_rounded, label: 'المواعيد',
              onTap: () => context.push('/client/appointments'), color: Colors.teal)),
          ],
        ),
      ],
    );
  }
}

class _QuickLinkCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _QuickLinkCard({required this.icon, required this.label, required this.onTap, required this.color});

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
              gradient: LinearGradient(colors: [color.withAlpha(20), color.withAlpha(8)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 24, color: color),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
