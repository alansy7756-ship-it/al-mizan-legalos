import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';

class LegalAdvisorScreen extends StatelessWidget {
  const LegalAdvisorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: 'المستشار القانوني',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildFeaturesCard(),
            const SizedBox(height: 20),
            _buildChatInput(context),
            const SizedBox(height: 20),
            _buildHistorySection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeIn(
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.goldColor, AppTheme.goldLight]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المستشار القانوني', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('موسوعة القوانين المبنية', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesCard() {
    return FadeIn(
      delayMs: 100,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        gradient: const LinearGradient(colors: [AppTheme.goldColor, AppTheme.goldLight]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ماذا يمكنني أن أفعل لك؟', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            _featureItem(1, 'البحث عن نصوص قانونية دقيقة'),
            const SizedBox(height: 8),
            _featureItem(2, 'استخراج سوابق قضائية'),
            const SizedBox(height: 8),
            _featureItem(3, 'صياغة العقود'),
          ],
        ),
      ),
    );
  }

  Widget _featureItem(int number, String text) {
    return Row(
      children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(color: Colors.white.withAlpha(30), shape: BoxShape.circle),
          child: Center(child: Text('$number', style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 11))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 12))),
      ],
    );
  }

  Widget _buildChatInput(BuildContext context) {
    return FadeIn(
      delayMs: 200,
      child: GlassCard(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.mic_rounded, color: AppTheme.goldColor),
              onPressed: () {},
            ),
            Expanded(
              child: TextField(
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'اكتب استشارتك القانونية...',
                  hintTextDirection: TextDirection.rtl,
                  border: InputBorder.none,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppTheme.goldColor,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 18),
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(BuildContext context) {
    return FadeIn(
      delayMs: 300,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('سجل الاستشارات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                TextButton(
                  onPressed: () => context.go('/ai'),
                  child: const Text('عرض الكل', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const Divider(),
            _historyItem('إجراءات رفع دعوى خلف للضرر', '20/11/2025'),
            const Divider(),
            _historyItem('صياغة بند تحكيم في عقد مقاولات', '18/11/2025'),
            const Divider(),
            _historyItem('الاستعلام عن حكم قضائي', '15/11/2025'),
          ],
        ),
      ),
    );
  }

  Widget _historyItem(String title, String date) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: AppTheme.goldColor.withAlpha(12), borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.history, color: AppTheme.goldColor, size: 16),
      ),
      title: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      trailing: Text(date, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
      dense: true,
    );
  }
}
