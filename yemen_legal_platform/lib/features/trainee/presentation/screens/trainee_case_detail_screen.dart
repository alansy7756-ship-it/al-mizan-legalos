import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/extensions/context_extensions.dart';

class TraineeCaseDetailScreen extends StatelessWidget {
  final int caseId;

  const TraineeCaseDetailScreen({super.key, required this.caseId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text('${context.l10n.casesDetailTitle} #$caseId')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.gavel, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('${context.l10n.casesDetailTitle} #$caseId',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('قيد الإنشاء', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}


