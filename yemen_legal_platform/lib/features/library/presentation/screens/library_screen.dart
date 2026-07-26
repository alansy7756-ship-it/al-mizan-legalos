import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../providers/library_provider.dart';
import 'document_viewer_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryProvider>().loadMockDocuments();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      title: context.l10n.libraryTitle,
      body: Consumer<LibraryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.allDocuments.isEmpty) return Center(child: Text(context.l10n.libraryEmpty));

          return Column(
            children: [
              _buildSearchBar(context, provider),
              _buildCategoryChips(context, provider),
              Expanded(
                child: provider.documents.isEmpty
                    ? Center(child: Text(context.l10n.libraryNoResults))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: provider.documents.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final doc = provider.documents[index];
                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                provider.selectDocument(doc);
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentViewerScreen()));
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48, height: 48,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(_categoryIcon(doc.category), color: Theme.of(context).colorScheme.onPrimaryContainer, size: 24),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(doc.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                          if (doc.descriptionAr != null) ...[
                                            const SizedBox(height: 4),
                                            Text(doc.descriptionAr!, style: TextStyle(color: Colors.grey[600], fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (doc.isFeatured)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Colors.amber.withAlpha(25), borderRadius: BorderRadius.circular(8)),
                                        child: const Icon(Icons.auto_awesome, size: 14, color: Colors.amber),
                                      ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.chevron_left, color: Colors.grey),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, LibraryProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: context.l10n.librarySearch,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: provider.searchQuery.isNotEmpty
              ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => provider.setSearchQuery(''))
              : null,
        ),
        onChanged: provider.setSearchQuery,
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context, LibraryProvider provider) {
    final categories = provider.categories;
    if (categories.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(context.l10n.commonAll),
              selected: provider.selectedCategory == null,
              onSelected: (_) => provider.setCategory(null),
            ),
          ),
          ...categories.map((cat) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(cat),
              selected: provider.selectedCategory == cat,
              onSelected: (_) => provider.setCategory(cat),
            ),
          )),
        ],
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'قوانين جزائية': return Icons.gavel;
      case 'قوانين مدنية': return Icons.family_restroom;
      case 'قوانين تجارية': return Icons.business;
      case 'صيغ عقود': return Icons.description;
      case 'أحكام قضائية': return Icons.balance;
      default: return Icons.article;
    }
  }
}
