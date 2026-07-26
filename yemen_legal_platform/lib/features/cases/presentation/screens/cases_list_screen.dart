import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/dialogs/export_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/cases_provider.dart';
import 'case_detail_screen.dart';
import 'case_form_screen.dart';

class CasesListScreen extends StatefulWidget {
  const CasesListScreen({super.key});

  @override
  State<CasesListScreen> createState() => _CasesListScreenState();
}

class _CasesListScreenState extends State<CasesListScreen> {
  String _statusFilter = '';
  String _stageFilter = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CasesProvider>().fetchCases();
    });
  }

  String _dashboardForRole(String? role) => switch (role) {
    'engineer' => '/engineer',
    'lead_lawyer' => '/lead-lawyer',
    'trainee' => '/trainee',
    'client' => '/client',
    _ => '/',
  };

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.user?['role'] as String?;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(fallbackRoute: _dashboardForRole(role)),
        title: Text(context.l10n.casesListTitle),
        actions: [
          const AppHomeButton(),
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppTheme.goldColor),
            tooltip: 'تصدير',
            onPressed: () => ExportDialog.show(
              context: context,
              title: 'تصدير القضايا',
              exportPath: '/exports/cases/',
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.goldColor),
            tooltip: 'إضافة قضية',
            onPressed: () async {
              final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const CaseFormScreen()));
              if (created == true && context.mounted) {
                context.read<CasesProvider>().fetchCases();
              }
            },
          ),
        ],
      ),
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
        child: Column(
          children: [
            // --- Filters Row ---
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      context.l10n.casesStatus,
                      _statusFilter,
                      ['', 'open', 'closed', 'archived'],
                      [context.l10n.commonAll, context.l10n.casesStatusOpen, context.l10n.casesStatusClosed, context.l10n.casesStatusArchived],
                      (val) {
                        setState(() => _statusFilter = val ?? '');
                        context.read<CasesProvider>().fetchCases(status: _statusFilter, stage: _stageFilter);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdown(
                      context.l10n.casesStage,
                      _stageFilter,
                      ['', 'investigation', 'trial', 'appeal', 'execution'],
                      [context.l10n.commonAll, context.l10n.casesStageInvestigation, context.l10n.casesStageTrial, context.l10n.casesStageAppeal, context.l10n.casesStageExecution],
                      (val) {
                        setState(() => _stageFilter = val ?? '');
                        context.read<CasesProvider>().fetchCases(status: _statusFilter, stage: _stageFilter);
                      },
                    ),
                  ),
                ],
              ),
            ),

            // --- Cases List ---
            Expanded(
              child: Consumer<CasesProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.cases.isEmpty) return const LoadingWidget();
                  if (provider.error != null && provider.cases.isEmpty) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchCases());
                  if (provider.cases.isEmpty) return EmptyState(title: context.l10n.casesNoCases, actionLabel: context.l10n.casesAddTitle);

                  return RefreshIndicator(
                    onRefresh: () => provider.fetchCases(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      physics: const BouncingScrollPhysics(),
                      itemCount: provider.cases.length,
                      itemBuilder: (context, index) {
                        final c = provider.cases[index];
                        return FadeIn(
                          delayMs: index * 50,
                          slideOffset: const Offset(0, 0.05),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              onTap: () async {
                                await Navigator.push(context, MaterialPageRoute(
                                  builder: (_) => CaseDetailScreen(caseId: c.id),
                                ));
                                if (context.mounted) provider.fetchCases();
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [AppTheme.primaryDark, Color(0xFF1B223D)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 1),
                                        ),
                                        child: const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 24),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    c.titleAr,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Cairo'),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                _statusBadgeWidget(c.status),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                _infoChip(Icons.tag_rounded, 'رقم القضية: ${c.caseNumber}'),
                                                const SizedBox(width: 12),
                                                _infoChip(Icons.person_rounded, c.clientName ?? '---'),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (c.courtName != null && c.courtName!.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        const Icon(Icons.account_balance_rounded, size: 14, color: Colors.grey),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            c.courtName!,
                                            style: TextStyle(color: Colors.grey[400], fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  const Divider(color: Colors.white10),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        'المرحلة: ${_stageLabel(context, c.stage)}',
                                        style: const TextStyle(fontSize: 11, color: AppTheme.goldColor, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                                      ),
                                      const Spacer(),
                                      if (c.nextSession != null)
                                        Row(
                                          children: [
                                            const Icon(Icons.event_rounded, size: 13, color: AppTheme.goldColor),
                                            const SizedBox(width: 4),
                                            Text(
                                              'الجلسة: ${c.nextSession.toString().substring(0, 10)}',
                                              style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, List<String> labels, void Function(String?) onChanged) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DropdownButtonFormField<String>(
      value: value,
      items: List.generate(
        items.length,
        (i) => DropdownMenuItem(
          value: items[i],
          child: Text(labels[i], style: const TextStyle(fontSize: 12, fontFamily: 'Cairo')),
        ),
      ),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(40) : Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(25) : Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.goldColor, width: 1.5),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey[400]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: Colors.grey[300], fontSize: 12)),
      ],
    );
  }

  Widget _statusBadgeWidget(String status) {
    return switch (status) {
      'open' || 'active' => const StatusBadge.green('نشطة'),
      'closed' => const StatusBadge.grey('مغلقة'),
      'archived' => const StatusBadge.amber('مؤرشفة'),
      _ => StatusBadge.grey(status),
    };
  }

  String _stageLabel(BuildContext context, String stage) {
    return switch (stage) {
      'investigation' => context.l10n.casesStageInvestigation,
      'trial' => context.l10n.casesStageTrial,
      'appeal' => context.l10n.casesStageAppeal,
      'execution' => context.l10n.casesStageExecution,
      _ => stage,
    };
  }
}
