import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/bookmarks_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../data/models/law_models.dart';
import '../providers/laws_provider.dart';
import 'article_detail_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookmarksProvider>().loadBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.navBookmarks)),
      body: Consumer2<BookmarksProvider, LawsProvider>(
        builder: (context, bp, lp, _) {
          if (bp.isLoading) return const LoadingWidget();
          if (bp.bookmarkedIds.isEmpty) return Center(child: Text(context.l10n.bookmarksEmpty));

          final articles = lp.laws
              .expand((law) => law.chapters ?? [])
              .expand((ch) => ch.articles ?? [])
              .where((a) => bp.bookmarkedIds.contains(a.id))
              .toList();

          if (articles.isEmpty && lp.laws.isNotEmpty) {
            lp.fetchLaws().then((_) {
              if (mounted) {
                final all = <Article>[];
                for (final law in lp.laws) {
                  for (final ch in law.chapters ?? []) {
                    all.addAll(ch.articles ?? []);
                  }
                }
                bp.setBookmarkedArticles(all);
              }
            });
          }

          if (articles.isEmpty) return Center(child: Text(context.l10n.bookmarksEmpty));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final article = articles[index];
              return FadeIn(
                delayMs: index * 50,
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: ListTile(
                    title: Text('${context.l10n.lawsArticle} $article.number'),
                    subtitle: article.lawTitle != null ? Text(article.lawTitle!, maxLines: 1) : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.bookmark_rounded, color: AppTheme.goldColor),
                      onPressed: () => bp.toggleBookmark(article.id),
                    ),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleDetailScreen(articleId: article.id))),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


