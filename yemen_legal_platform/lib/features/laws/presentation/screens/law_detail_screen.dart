import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../providers/laws_provider.dart';
import 'article_detail_screen.dart';

class LawDetailScreen extends StatefulWidget {
  final int lawId;

  const LawDetailScreen({super.key, required this.lawId});

  @override
  State<LawDetailScreen> createState() => _LawDetailScreenState();
}

class _LawDetailScreenState extends State<LawDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LawsProvider>().fetchLawDetail(widget.lawId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.lawsDetailTitle)),
      body: Consumer<LawsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedLaw == null) return const LoadingWidget();
          if (provider.error != null) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchLawDetail(widget.lawId));

          final law = provider.selectedLaw;
          if (law == null) return Center(child: Text(context.l10n.lawsNotFound));

          return RefreshIndicator(
            onRefresh: () => provider.fetchLawDetail(widget.lawId),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeIn(
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(law.titleAr, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Row(children: [
                            _infoChip('${context.l10n.lawsNumber} $law.number'),
                            const SizedBox(width: 12),
                            _infoChip('${context.l10n.lawsYear} ${law.year}'),
                            const SizedBox(width: 12),
                            law.isPublished
                                ? const StatusBadge.green('منشور')
                                : const StatusBadge.amber('مسودة'),
                          ]),
                          if (law.categoryName != null) ...[
                            const SizedBox(height: 8),
                            _infoChip(law.categoryName!),
                          ],
                          if (law.descriptionAr != null) ...[
                            const SizedBox(height: 16),
                            Text(law.descriptionAr!, style: TextStyle(color: Colors.grey[600], height: 1.6)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(context.l10n.lawsChapters, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (law.chapters == null || law.chapters!.isEmpty)
                    GlassCard(padding: const EdgeInsets.all(16), child: Text(context.l10n.lawsNoChapters))
                  else
                    ...law.chapters!.asMap().entries.map((e) => FadeIn(
                      delayMs: 100 + e.key * 50,
                      child: GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          title: Text(e.value.titleAr, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${e.value.articles?.length ?? 0} ${context.l10n.lawsArticles}'),
                          children: e.value.articles?.map((article) => ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: AppTheme.goldColor.withAlpha(20),
                              child: Text(article.number, style: TextStyle(fontSize: 12, color: AppTheme.goldColor)),
                            ),
                            title: Text(article.contentAr, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.chevron_left_rounded),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetailScreen(articleId: article.id))),
                          )).toList() ?? [],
                        ),
                      ),
                    )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.goldColor.withAlpha(15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, color: AppTheme.goldColor)),
    );
  }
}


