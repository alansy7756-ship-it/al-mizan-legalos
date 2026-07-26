import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/bookmarks_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../providers/laws_provider.dart';

class ArticleDetailScreen extends StatefulWidget {
  final int articleId;

  const ArticleDetailScreen({super.key, required this.articleId});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LawsProvider>().fetchArticleDetail(widget.articleId);
      context.read<BookmarksProvider>().loadBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.lawsArticle),
        actions: [const AppHomeButton(), 
          Consumer<BookmarksProvider>(
            builder: (context, bp, _) {
              final isBookmarked = bp.isBookmarked(widget.articleId);
              return IconButton(
                icon: Icon(isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: isBookmarked ? AppTheme.goldColor : null),
                tooltip: isBookmarked ? context.l10n.bookmarksRemove : context.l10n.bookmarksAdd,
                onPressed: () => bp.toggleBookmark(widget.articleId),
              );
            },
          ),
        ],
      ),
      body: Consumer<LawsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedArticle == null) return const LoadingWidget();
          if (provider.error != null) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchArticleDetail(widget.articleId));

          final article = provider.selectedArticle;
          if (article == null) return Center(child: Text(context.l10n.articleNotFound));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.lawTitle != null) ...[
                  Text(article.lawTitle!, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  const SizedBox(height: 4),
                ],
                if (article.chapterTitle != null) ...[
                  Text(article.chapterTitle!, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                  const SizedBox(height: 16),
                ],
                FadeIn(
                  child: GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.goldColor.withAlpha(15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${context.l10n.lawsArticle} $article.number', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.goldColor)),
                        ),
                        const SizedBox(height: 16),
                        Text(article.contentAr, style: const TextStyle(fontSize: 16, height: 2.0)),
                        if (article.notesAr != null) ...[
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(context.l10n.commonNotes, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
                          const SizedBox(height: 4),
                          Text(article.notesAr!, style: TextStyle(color: Colors.grey[600], height: 1.6)),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


