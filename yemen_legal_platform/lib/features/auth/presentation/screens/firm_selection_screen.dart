import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';

class FirmSelectionScreen extends StatelessWidget {
  const FirmSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(l10n.authSelectFirm)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.business, size: 64, color: AppTheme.primaryColor),
              const SizedBox(height: 16),
              Text(
                l10n.authFirmRequired,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                '${auth.userFirms.length} ${l10n.firmName}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 32),

              Expanded(
                child: auth.userFirms.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.business_outlined, size: 80, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              l10n.commonNoData,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => context.go('/register'),
                              child: Text(context.l10n.firmCreateNew),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: auth.userFirms.length,
                        itemBuilder: (context, index) {
                          final firm = auth.userFirms[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: CircleAvatar(
                                radius: 24,
                                backgroundColor: AppTheme.primaryColor.withAlpha(25),
                                child: Text(
                                  (firm['name'] as String? ?? 'م')[0],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ),
                              title: Text(
                                firm['name'] as String? ?? l10n.firmName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(firm['plan'] as String? ?? l10n.firmPlan),
                                  if (firm['slug'] != null)
                                    Text(
                                      firm['slug'] as String,
                                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                    ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                auth.selectFirm(firm);
                                final role = auth.user?['role'] as String?;
                                switch (role) {
                                  case 'engineer':
                                    context.go('/engineer');
                                  case 'lead_lawyer':
                                    context.go('/lead-lawyer');
                                  case 'trainee':
                                    context.go('/trainee');
                                  case 'client':
                                    context.go('/client');
                                  default:
                                    context.go('/');
                                }
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


