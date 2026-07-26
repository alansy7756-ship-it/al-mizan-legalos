import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';

class DocumentViewScreen extends StatelessWidget {
  final int documentId;

  const DocumentViewScreen({super.key, required this.documentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text('${context.l10n.documentsTitle} #$documentId')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.description, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('${context.l10n.documentsTitle} #$documentId',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('قيد الإنشاء', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}


