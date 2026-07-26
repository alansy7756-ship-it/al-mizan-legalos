import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/client_portal_provider.dart';

class ClientMyCaseScreen extends StatefulWidget {
  const ClientMyCaseScreen({super.key});

  @override
  State<ClientMyCaseScreen> createState() => _ClientMyCaseScreenState();
}

class _ClientMyCaseScreenState extends State<ClientMyCaseScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientPortalProvider>().fetchMyCases();
    });
  }

  @override
  Widget build(BuildContext context) {
    final portal = context.watch<ClientPortalProvider>();

    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.clientMyCase)),
      body: portal.isLoading
          ? const LoadingWidget()
          : portal.myCases.isEmpty
              ? const EmptyState(icon: Icons.gavel_rounded, title: 'لا توجد قضايا مسجلة', subtitle: 'سيتم إضافة قضاياك هنا عند تسجيلها')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: portal.myCases.length,
                  itemBuilder: (context, i) {
                    final c = portal.myCases[i];
                    return FadeIn(
                      delayMs: i * 80,
                      child: GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        onTap: () => context.push('/client/case/${c.id}'),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [AppTheme.goldColor.withAlpha(20), AppTheme.goldColor.withAlpha(8)]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 24),
                          ),
                          title: Text(c.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (c.caseNumber.isNotEmpty)
                                Text('رقم: ${c.caseNumber}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                              if (c.courtName != null)
                                Text(c.courtName!, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            ],
                          ),
                          trailing: _buildStatusBadge(c.status),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildStatusBadge(String status) {
    switch (status) {
      case 'open': return const StatusBadge.green('نشط');
      case 'active': return const StatusBadge.green('نشط');
      case 'pending': return const StatusBadge.amber('معلق');
      case 'closed': return const StatusBadge.red('مغلقة');
      case 'archived': return const StatusBadge.grey('مؤرشفة');
      default: return StatusBadge.grey(status);
    }
  }
}
