import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/dialogs/export_dialog.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/clients_provider.dart';
import 'client_form_screen.dart';
import 'client_detail_screen.dart';

class ClientsListScreen extends StatefulWidget {
  const ClientsListScreen({super.key});

  @override
  State<ClientsListScreen> createState() => _ClientsListScreenState();
}

class _ClientsListScreenState extends State<ClientsListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientsProvider>().fetchClients();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.user?['role'] as String?;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dashboardRoute = switch (role) {
      'engineer' => '/engineer',
      'lead_lawyer' => '/lead-lawyer',
      'trainee' => '/trainee',
      'client' => '/client',
      _ => '/',
    };

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(fallbackRoute: dashboardRoute),
        title: Text(context.l10n.clientsListTitle),
        actions: [
          const AppHomeButton(),
          IconButton(
            icon: const Icon(Icons.download_rounded, color: AppTheme.goldColor),
            tooltip: 'تصدير',
            onPressed: () => ExportDialog.show(
              context: context,
              title: 'تصدير العملاء',
              exportPath: '/exports/clients/',
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_add_rounded, color: AppTheme.goldColor),
            tooltip: 'إضافة عميل',
            onPressed: () async {
              final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const ClientFormScreen()));
              if (created == true && context.mounted) {
                context.read<ClientsProvider>().fetchClients();
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: isDark
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryDarker],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              )
            : null,
        child: Column(
          children: [
            // --- Search Bar Section ---
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: FadeIn(
                slideOffset: const Offset(0, -0.04),
                child: TextField(
                  controller: _searchController,
                  textDirection: TextDirection.rtl,
                  onSubmitted: (query) => context.read<ClientsProvider>().fetchClients(query: query),
                  decoration: InputDecoration(
                    hintText: context.l10n.clientsSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.goldColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(40) : Colors.grey),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: isDark ? AppTheme.goldColor.withAlpha(20) : Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.goldColor, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ClientsProvider>().fetchClients();
                      },
                    ),
                  ),
                ),
              ),
            ),

            // --- Clients List ---
            Expanded(
              child: Consumer<ClientsProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.clients.isEmpty) return const LoadingWidget();
                  if (provider.error != null && provider.clients.isEmpty) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchClients());
                  if (provider.clients.isEmpty) {
                    return Center(
                      child: Text(
                        context.l10n.clientsNoClients,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white54),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => provider.fetchClients(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      physics: const BouncingScrollPhysics(),
                      itemCount: provider.clients.length,
                      itemBuilder: (context, index) {
                        final client = provider.clients[index];
                        return FadeIn(
                          delayMs: index * 50,
                          slideOffset: const Offset(0, 0.05),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              onTap: () async {
                                await Navigator.push(context, MaterialPageRoute(
                                  builder: (_) => ClientDetailScreen(clientId: client.id),
                                ));
                                if (context.mounted) provider.fetchClients();
                              },
                              child: Row(
                                children: [
                                  // --- Avatar ---
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppTheme.primaryDark, Color(0xFF1B223D)],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 1.2),
                                    ),
                                    child: Center(
                                      child: Text(
                                        client.name.isNotEmpty ? client.name[0] : '؟',
                                        style: const TextStyle(color: AppTheme.goldColor, fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // --- Text Info ---
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          client.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, fontFamily: 'Cairo'),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.phone_iphone_rounded, size: 12, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                client.phone ?? client.email ?? 'بدون وسيلة اتصال',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: Colors.grey[400], fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  // --- Badge Count & Status ---
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppTheme.goldColor.withAlpha(15),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: AppTheme.goldColor.withAlpha(40), width: 0.8),
                                        ),
                                        child: Text(
                                          '${client.casesCount} ${context.l10n.clientsCountLabel}',
                                          style: const TextStyle(color: AppTheme.goldColor, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Icon(
                                        client.isActive ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                        color: client.isActive ? AppTheme.emerald : Colors.grey,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
