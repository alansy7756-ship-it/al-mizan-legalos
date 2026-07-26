import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/client_portal_provider.dart';
import '../../../cases/data/models/case_models.dart';

class ClientCaseDetailScreen extends StatefulWidget {
  final int caseId;
  const ClientCaseDetailScreen({super.key, required this.caseId});

  @override
  State<ClientCaseDetailScreen> createState() => _ClientCaseDetailScreenState();
}

class _ClientCaseDetailScreenState extends State<ClientCaseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientPortalProvider>().fetchCaseDetail(widget.caseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClientPortalProvider>();
    final caseDetail = provider.getCaseDetail(widget.caseId);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        actions: [const AppHomeButton()],
        title: Text(context.l10n.clientMyCase),
      ),
      body: provider.isLoading
          ? const LoadingWidget()
          : caseDetail == null
              ? Center(child: Text(provider.error ?? 'لم يتم العثور على القضية'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeIn(child: _buildCaseHeader(context, caseDetail)),
                      const SizedBox(height: 16),
                      FadeIn(delayMs: 100, child: _buildCaseInfo(context, caseDetail)),
                      const SizedBox(height: 16),
                      if (caseDetail.sessions != null && caseDetail.sessions!.isNotEmpty)
                        FadeIn(delayMs: 200, child: _buildSessions(context, caseDetail.sessions!)),
                      if (caseDetail.timeline != null && caseDetail.timeline!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        FadeIn(delayMs: 300, child: _buildTimeline(context, caseDetail.timeline!)),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildCaseHeader(BuildContext context, CaseModel c) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.gavel_rounded, size: 48, color: AppTheme.goldColor),
          ),
          const SizedBox(height: 16),
          Text(c.titleAr, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          if (c.caseNumber.isNotEmpty)
            Text('رقم: ${c.caseNumber}', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          const SizedBox(height: 12),
          _buildStatusBadge(c.status),
        ],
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

  Widget _buildCaseInfo(BuildContext context, CaseModel c) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تفاصيل القضية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Divider(),
          if (c.courtName != null) _detailRow('المحكمة', c.courtName!),
          if (c.subjectAr != null) _detailRow('الموضوع', c.subjectAr!),
          _detailRow('المرحلة', _stageLabel(c.stage)),
          if (c.assignedToName != null) _detailRow('المحامي المسؤول', c.assignedToName!),
          if (c.filingDate != null) _detailRow('تاريخ رفع الدعوى', _formatDate(c.filingDate!)),
        ],
      ),
    );
  }

  String _stageLabel(String stage) {
    switch (stage) {
      case 'investigation': return 'تحقيق';
      case 'trial': return 'محاكمة';
      case 'appeal': return 'استئناف';
      case 'execution': return 'تنفيذ';
      case 'closed': return 'منتهية';
      default: return stage;
    }
  }

  Widget _buildSessions(BuildContext context, List<Session> sessions) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الجلسات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Divider(),
          ...sessions.map((s) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(children: [
                Text('${s.date.day}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16)),
                Text(_monthName(s.date.month), style: const TextStyle(fontSize: 10, color: Colors.blue)),
              ]),
            ),
            title: Text('جلسة ${s.type == 'hearing' ? 'محكمة' : s.type}'),
            subtitle: Text(s.outcome ?? s.notesAr ?? 'لا توجد تفاصيل'),
          )),
        ],
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, List<CaseTimeline> timeline) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الجدول الزمني', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Divider(),
          ...timeline.map((t) => _timelineItem(t)),
        ],
      ),
    );
  }

  Widget _timelineItem(CaseTimeline t) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: Colors.blue.withAlpha(15), shape: BoxShape.circle),
            child: const Icon(Icons.circle_rounded, size: 12, color: AppTheme.goldColor),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(t.descriptionAr, style: const TextStyle(fontWeight: FontWeight.w500))),
          Text(_formatDate(t.createdAt), style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  String _monthName(int m) => ['', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'][m];
}
