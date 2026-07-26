import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/firms_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';

class FirmsListScreen extends StatefulWidget {
  const FirmsListScreen({super.key});

  @override
  State<FirmsListScreen> createState() => _FirmsListScreenState();
}

class _FirmsListScreenState extends State<FirmsListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FirmsProvider>().fetchFirms();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<FirmsProvider>();

    return MainScaffold(
      title: l10n.engineerFirmManagement,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.commonSearch,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<FirmsProvider>().fetchFirms();
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                context.read<FirmsProvider>().fetchFirms(search: v.isNotEmpty ? v : null);
              },
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.firms.isEmpty
                ? const LoadingWidget()
                : provider.error != null && provider.firms.isEmpty
                    ? ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchFirms())
                    : provider.firms.isEmpty
                        ? EmptyState(title: l10n.commonNoData)
                        : RefreshIndicator(
                            onRefresh: () => provider.fetchFirms(),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: provider.firms.length,
                              itemBuilder: (context, index) {
                                final firm = provider.firms[index];
                                final isActive = firm['is_active'] as bool? ?? false;
                                final name = firm['name'] as String? ?? '';
                                final slug = firm['slug'] as String? ?? '';
                                final plan = firm['plan'] as String? ?? '';
                                final users = firm['max_users'] as int? ?? 0;

                                return FadeIn(
                                  delayMs: index * 50,
                                  child: GlassCard(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    child: ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        radius: 24,
                                        backgroundColor: (isActive ? AppTheme.goldColor : Colors.grey).withAlpha(25),
                                        child: Text(
                                          name.isNotEmpty ? name[0] : 'م',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: isActive ? AppTheme.goldColor : Colors.grey,
                                          ),
                                        ),
                                      ),
                                      title: Row(
                                        children: [
                                          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          if (!isActive) ...[
                                            const SizedBox(width: 8),
                                            const StatusBadge.grey('غير نشط'),
                                          ],
                                        ],
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(height: 4),
                                          Text('${l10n.firmPlan}: $plan | المستخدمون: $users'),
                                          Text(slug, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                        ],
                                      ),
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            context.push('/engineer/firms/${firm['id']}');
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(value: 'edit', child: Text('عرض التفاصيل')),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
