import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/laws_provider.dart';
import 'article_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: TextField(
          controller: _controller,
          autofocus: true,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(
            hintText: context.l10n.lawsSearchHint,
            border: InputBorder.none,
            suffixIcon: Consumer<LawsProvider>(
              builder: (context, provider, _) => provider.searchResults.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: () { _controller.clear(); provider.clearSearch(); })
                  : const SizedBox.shrink(),
            ),
          ),
          onChanged: (query) {
            context.read<LawsProvider>().search(query);
          },
        ),
        actions: [const AppHomeButton()],
      ),
      body: Consumer<LawsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.error != null) return ErrorDisplay(message: provider.error!, onRetry: () => provider.search(_controller.text));

          final results = provider.searchResults;
          if (results.isEmpty) {
            if (_controller.text.isEmpty) {
              return Center(child: Text(context.l10n.lawsSearchStart));
            }
            return Center(child: Text(context.l10n.lawsNoResults));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final article = results[index];
              return FadeIn(
                delayMs: index * 50,
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.goldColor.withAlpha(20),
                      child: Text(article.number, style: TextStyle(color: AppTheme.goldColor, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(article.contentAr, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: article.lawTitle != null ? Text(article.lawTitle!, style: TextStyle(color: Colors.grey[600], fontSize: 12)) : null,
                    trailing: const Icon(Icons.chevron_left_rounded),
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
