import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';

class ProceduresScreen extends StatelessWidget {
  const ProceduresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final firmName = auth.currentFirm?['name'] as String? ?? 'المكتب';
    return MainScaffold(
      title: 'الإجراءات والعقود',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(firmName, 'مدير النظام'),
            const SizedBox(height: 24),
            _buildTwoColumnSection(context),
            const SizedBox(height: 24),
            _buildContractsSection(context),
            const SizedBox(height: 24),
            _buildNoticesSection(context),
            const SizedBox(height: 24),
            _buildTagsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String firm, String role) {
    return FadeIn(
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_rounded, color: AppTheme.goldColor, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(firm, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(role, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTwoColumnSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildCategoryCard(
          context,
          'LEADINGS',
          'إجراءات قانونية',
          Icons.gavel,
          const Color(0xFF1565C0),
          ['إيقاع حجز تحفظي', 'طلب موجه لقاضي الأمور المستعجلة'],
        )),
        const SizedBox(width: 14),
        Expanded(child: _buildCategoryCard(
          context,
          'CORPORATE',
          'الشركات والتأسيس',
          Icons.business,
          const Color(0xFF2E7D32),
          ['نظام أساسي لشركة محدودة المسؤولية', 'مسودة عقد التأسيس'],
        )),
      ],
    );
  }

  Widget _buildCategoryCard(BuildContext context, String badge, String title, IconData icon, Color color, List<String> items) {
    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(6)),
              child: Text(badge, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color, letterSpacing: 1.2)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item, style: TextStyle(fontSize: 12, color: Colors.grey[700]))),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildContractsSection(BuildContext context) {
    return _buildSectionCard(
      context,
      Icons.description,
      'العقود',
      const Color(0xFFE65100),
      ['عقد اتفاق أتعاب محاماة'],
    );
  }

  Widget _buildNoticesSection(BuildContext context) {
    return _buildSectionCard(
      context,
      Icons.notifications_outlined,
      'الإشعارات',
      const Color(0xFF6A1B9A),
      ['إنجاز عدلي بسداد دين', 'إشعار رسمي'],
    );
  }

  Widget _buildSectionCard(BuildContext context, IconData icon, String title, Color color, List<String> items) {
    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(item, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsSection(BuildContext context) {
    final tags = [
      _TagData('بحث شامل', Icons.search_rounded, const Color(0xFF1565C0)),
      _TagData('العقد والاتفاقيات', Icons.description_rounded, const Color(0xFF2E7D32)),
      _TagData('الواجبات', Icons.assignment_rounded, const Color(0xFFE65100)),
      _TagData('الإنجازات العددية', Icons.bar_chart_rounded, const Color(0xFF6A1B9A)),
      _TagData('الشركات والتأسيس', Icons.business_rounded, const Color(0xFF00838F)),
      _TagData('نصيحة قانونية', Icons.lightbulb_outline_rounded, const Color(0xFFF57F17)),
    ];
    return FadeIn(
      delayMs: 300,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(6)),
                  child: Text('LEK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1.2)),
                ),
                const SizedBox(width: 8),
                const Text('الخدمات السريعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: tags.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: t.color.withAlpha(12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.color.withAlpha(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, size: 16, color: t.color),
                    const SizedBox(width: 6),
                    Text(t.label, style: TextStyle(fontSize: 12, color: t.color, fontWeight: FontWeight.w500)),
                  ],
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagData {
  final String label;
  final IconData icon;
  final Color color;
  _TagData(this.label, this.icon, this.color);
}
