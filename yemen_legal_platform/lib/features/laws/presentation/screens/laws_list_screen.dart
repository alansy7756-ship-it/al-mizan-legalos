import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/laws_provider.dart';
import 'law_detail_screen.dart';
import 'search_screen.dart';
import 'bookmarks_screen.dart';

class LawsListScreen extends StatefulWidget {
  const LawsListScreen({super.key});

  @override
  State<LawsListScreen> createState() => _LawsListScreenState();
}

class _LawsListScreenState extends State<LawsListScreen> {
  int? _selectedYear;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LawsProvider>().fetchLaws();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: context.l10n.lawsListTitle,
      actions: [
        IconButton(
          icon: const Icon(Icons.bookmark_rounded),
          tooltip: context.l10n.navBookmarks,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
        ),
      ],
      body: Consumer<LawsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.laws.isEmpty) return const LoadingWidget();
          if (provider.error != null && provider.laws.isEmpty) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchLaws());
          if (provider.laws.isEmpty) return Center(child: Text(context.l10n.lawsNoLaws));

          final years = provider.laws.map((l) => l.year).toSet().toList()..sort((a, b) => b.compareTo(a));

          return RefreshIndicator(
            onRefresh: () => provider.fetchLaws(year: _selectedYear),
            child: Column(
              children: [
                if (years.length > 1)
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      children: [
                        _buildYearChip(context, provider, null, context.l10n.commonAll),
                        ...years.map((y) => _buildYearChip(context, provider, y, y.toString())),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.laws.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final law = provider.laws[index];
                      return FadeIn(
                        delayMs: index * 50,
                        child: GlassCard(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LawDetailScreen(lawId: law.id))),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(law.titleAr, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    ),
                                    if (law.isPublished)
                                      const StatusBadge.green('منشور')
                                    else
                                      const StatusBadge.amber('مسودة'),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.gavel_rounded, size: 14, color: Colors.grey[500]),
                                    const SizedBox(width: 4),
                                    Text('${context.l10n.lawsNumber} $law.number', style: TextStyle(color: Colors.grey[600])),
                                    const SizedBox(width: 16),
                                    Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey[500]),
                                    const SizedBox(width: 4),
                                    Text('${context.l10n.lawsYear} ${law.year}', style: TextStyle(color: Colors.grey[600])),
                                  ],
                                ),
                                if (law.categoryName != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppTheme.goldColor.withAlpha(20),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(law.categoryName!, style: TextStyle(fontSize: 12, color: AppTheme.goldColor)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildYearChip(BuildContext context, LawsProvider provider, int? year, String label) {
    final isSelected = _selectedYear == year;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          setState(() => _selectedYear = year);
          provider.fetchLaws(year: year);
        },
      ),
    );
  }
}
