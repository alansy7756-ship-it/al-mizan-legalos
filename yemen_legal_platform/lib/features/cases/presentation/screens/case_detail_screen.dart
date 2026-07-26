import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/section_header.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/cases_provider.dart';

class CaseDetailScreen extends StatefulWidget {
  final int caseId;

  const CaseDetailScreen({super.key, required this.caseId});

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CasesProvider>().fetchCaseDetail(widget.caseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.casesDetailTitle),
        actions: [
          const AppHomeButton(),
          Consumer<CasesProvider>(
            builder: (context, provider, _) {
              if (provider.selectedCase == null) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.edit_rounded, color: AppTheme.goldColor),
                onPressed: () {},
              );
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
        child: Consumer<CasesProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.selectedCase == null) return const LoadingWidget();
            if (provider.error != null) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchCaseDetail(widget.caseId));

            final c = provider.selectedCase;
            if (c == null) return Center(child: Text(context.l10n.casesNotFound, style: const TextStyle(color: Colors.white54)));

            return RefreshIndicator(
              onRefresh: () => provider.fetchCaseDetail(widget.caseId),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Main Case Card ---
                    FadeIn(
                      slideOffset: const Offset(0, 0.05),
                      child: GlassCard(
                        padding: const EdgeInsets.all(20),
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
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 1.2),
                                  ),
                                  child: const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 28),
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
                                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          _statusBadgeWidget(c.status),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'رقم القضية: ${c.caseNumber}',
                                        style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _infoRow(Icons.person_outline_rounded, context.l10n.casesClient, c.clientName ?? '---'),
                            _infoRow(Icons.account_balance_outlined, context.l10n.casesCourt, c.courtName ?? '---'),
                            _infoRow(Icons.timeline_rounded, context.l10n.casesStage, _stageLabel(c.stage)),
                            if (c.filingDate != null)
                              _infoRow(Icons.calendar_today_outlined, context.l10n.casesFilingDate, c.filingDate!.toString().substring(0, 10)),
                            if (c.nextSession != null)
                              _infoRow(Icons.event_available_rounded, context.l10n.casesNextSession, c.nextSession!.toString().substring(0, 16)),
                            const SizedBox(height: 12),
                            const Divider(color: Colors.white10),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _infoRow(
                                    Icons.check_circle_outline_rounded,
                                    context.l10n.casesFeesPaid,
                                    '${c.feesPaid.toStringAsFixed(0)} ر.ي',
                                    valueColor: AppTheme.emerald,
                                  ),
                                ),
                                Container(width: 1, height: 28, color: Colors.white10),
                                Expanded(
                                  child: _infoRow(
                                    Icons.pending_actions_rounded,
                                    context.l10n.casesFeesDue,
                                    '${c.feesDue.toStringAsFixed(0)} ر.ي',
                                    valueColor: AppTheme.goldColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // --- Subject Section ---
                    if (c.subjectAr != null && c.subjectAr!.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      FadeIn(
                        delayMs: 100,
                        slideOffset: const Offset(0, 0.05),
                        child: GlassCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.description_outlined, size: 18, color: AppTheme.goldColor),
                                  const SizedBox(width: 8),
                                  Text(
                                    context.l10n.casesSubject,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Cairo'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                c.subjectAr!,
                                style: TextStyle(color: Colors.grey[300], height: 1.6, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // --- Sessions Section ---
                    const SizedBox(height: 24),
                    FadeIn(
                      delayMs: 150,
                      slideOffset: const Offset(0, 0.05),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'الجلسات القادمة والسابقة'),
                          const SizedBox(height: 10),
                          if (c.sessions == null || c.sessions!.isEmpty)
                            GlassCard(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    context.l10n.casesNoSessions,
                                    style: TextStyle(color: Colors.grey[400], fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ),
                            )
                          else
                            ...c.sessions!.map((s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: GlassCard(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppTheme.goldColor.withAlpha(15),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: AppTheme.goldColor.withAlpha(30)),
                                          ),
                                          child: const Icon(Icons.event_rounded, color: AppTheme.goldColor, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                s.date.toString().substring(0, 16),
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              ),
                                              if (s.outcome != null) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  s.outcome!,
                                                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        StatusBadge(
                                          label: _sessionTypeLabel(s.type, context.l10n),
                                          color: _sessionColor(s.type),
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                        ],
                      ),
                    ),

                    // --- Timeline Section ---
                    const SizedBox(height: 24),
                    FadeIn(
                      delayMs: 200,
                      slideOffset: const Offset(0, 0.05),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'التسلسل الزمني للإجراءات'),
                          const SizedBox(height: 12),
                          if (c.timeline == null || c.timeline!.isEmpty)
                            GlassCard(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    context.l10n.casesNoTimeline,
                                    style: TextStyle(color: Colors.grey[400], fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ),
                            )
                          else
                            ...c.timeline!.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final t = entry.value;
                              final isLast = idx == c.timeline!.length - 1;
                              return IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 28,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 12,
                                            height: 12,
                                            decoration: BoxDecoration(
                                              color: AppTheme.goldColor,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: AppTheme.goldColor.withAlpha(80), width: 2),
                                            ),
                                          ),
                                          if (!isLast)
                                            Expanded(
                                              child: Container(width: 1.5, color: AppTheme.goldColor.withAlpha(40)),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                                        child: GlassCard(
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                t.descriptionAr,
                                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  if (t.user != null)
                                                    Text(
                                                      t.user!,
                                                      style: TextStyle(color: Colors.grey[400], fontSize: 11),
                                                    ),
                                                  const Spacer(),
                                                  Text(
                                                    t.createdAt.toString().substring(0, 16),
                                                    style: TextStyle(color: Colors.grey[500], fontSize: 10),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[400]),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500, fontSize: 12)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: valueColor ?? Colors.white,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadgeWidget(String status) {
    switch (status) {
      case 'open' || 'active':
        return const StatusBadge.green('مفتوحة');
      case 'closed':
        return const StatusBadge.red('مغلقة');
      case 'archived':
        return const StatusBadge.grey('مؤرشفة');
      default:
        return StatusBadge(label: status, color: AppTheme.amber);
    }
  }

  Color _sessionColor(String type) {
    return switch (type) {
      'hearing' => AppTheme.emerald,
      'consultation' => AppTheme.steelBlue,
      'ruling' => AppTheme.rose,
      _ => AppTheme.amber,
    };
  }

  String _stageLabel(String stage) {
    return switch (stage) {
      'investigation' => context.l10n.casesStageInvestigation,
      'trial' => context.l10n.casesStageTrial,
      'appeal' => context.l10n.casesStageAppeal,
      'execution' => context.l10n.casesStageExecution,
      _ => stage,
    };
  }

  String _sessionTypeLabel(String type, AppLocalizations l) {
    return switch (type) {
      'hearing' => l.caseEventHearing,
      'consultation' => l.caseEventConsultation,
      'ruling' => l.caseEventRuling,
      _ => type,
    };
  }
}
