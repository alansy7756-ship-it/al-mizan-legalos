import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../providers/library_provider.dart';

class DocumentViewerScreen extends StatelessWidget {
  const DocumentViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LibraryProvider>(
      builder: (context, provider, _) {
        final doc = provider.selectedDocument;
        if (doc == null) return Scaffold(appBar: AppBar(leading: const AppBackButton(), title: Text(context.l10n.libraryTitle), actions: [const AppHomeButton()]), body: Center(child: Text(context.l10n.commonError)));

        return Scaffold(
          appBar: AppBar(leading: const AppBackButton(), title: Text(doc.titleAr), actions: [const AppHomeButton()]),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(doc.category, style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer, fontSize: 12)),
                ),
                const SizedBox(height: 16),
                Text(doc.titleAr, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                if (doc.descriptionAr != null) ...[
                  const SizedBox(height: 8),
                  Text(doc.descriptionAr!, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                ],
                if (doc.contentAr != null) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(doc.contentAr!, style: const TextStyle(fontSize: 15, height: 1.8)),
                ],
                if (doc.sourceUrl != null) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.link, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(doc.sourceUrl!, style: TextStyle(color: Colors.blue[600], fontSize: 12), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
