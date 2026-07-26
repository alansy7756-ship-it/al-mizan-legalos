import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/status_badge.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../providers/clients_provider.dart';
import 'client_form_screen.dart';

class ClientDetailScreen extends StatefulWidget {
  final int clientId;

  const ClientDetailScreen({super.key, required this.clientId});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientsProvider>().fetchClientDetail(widget.clientId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.clientsDetailTitle),
        actions: [const AppHomeButton(), 
          Consumer<ClientsProvider>(
            builder: (context, provider, _) {
              if (provider.selectedClient == null) return const SizedBox.shrink();
              return PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    final updated = await Navigator.push<bool>(context, MaterialPageRoute(
                      builder: (_) => ClientFormScreen(client: provider.selectedClient),
                    ));
                    if (updated == true && context.mounted) {
                      provider.fetchClientDetail(widget.clientId);
                    }
                  } else if (value == 'delete') {
                    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                      title: Text(context.l10n.clientDetailDelete),
                      content: Text(context.l10n.clientsDeleteConfirm),
                      actions: [const AppHomeButton(), 
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.commonCancel)),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.commonDelete, style: const TextStyle(color: Colors.red))),
                      ],
                    ));
                    if (confirm == true && context.mounted) {
                      final success = await provider.deleteClient(widget.clientId);
                      if (success && context.mounted) Navigator.pop(context, true);
                    }
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Row(children: [const Icon(Icons.edit, size: 20), const SizedBox(width: 8), Text(context.l10n.commonEdit)])),
                  PopupMenuItem(value: 'delete', child: Row(children: [const Icon(Icons.delete, size: 20, color: Colors.red), const SizedBox(width: 8), Text(context.l10n.commonDelete, style: const TextStyle(color: Colors.red))])),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<ClientsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.selectedClient == null) return const LoadingWidget();
          if (provider.error != null) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchClientDetail(widget.clientId));

          final client = provider.selectedClient;
          if (client == null) return Center(child: Text(context.l10n.clientsNotFound));

          return RefreshIndicator(
            onRefresh: () => provider.fetchClientDetail(widget.clientId),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FadeIn(
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: AppTheme.goldColor.withAlpha(25),
                            child: Text(client.name[0], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.goldColor)),
                          ),
                          const SizedBox(height: 12),
                          Text(client.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          if (client.email != null) Text(client.email!, style: TextStyle(color: Colors.grey[600])),
                          if (client.phone != null) Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(client.phone!, style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(width: 8),
                              WhatsAppUtils.whatsAppIconButton(phone: client.phone!),
                            ],
                          ),
                          const SizedBox(height: 12),
                          client.isActive
                              ? const StatusBadge.green('نشط')
                              : const StatusBadge.grey('غير نشط'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeIn(
                    delayMs: 100,
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _infoRow(context.l10n.clientsIdNumber, client.idNumber ?? '---'),
                          _infoRow(context.l10n.commonAddress, client.address ?? '---'),
                          _infoRow(context.l10n.clientsCasesCount, client.casesCount.toString()),
                          _infoRow(context.l10n.clientsTotalPaid, '\$${client.totalPaid.toStringAsFixed(2)}'),
                          _infoRow(context.l10n.clientsTotalDue, '\$${client.totalDue.toStringAsFixed(2)}'),
                        ],
                      ),
                    ),
                  ),
                  if (client.notes != null) ...[
                    const SizedBox(height: 16),
                    FadeIn(
                      delayMs: 200,
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.commonNotes, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
                            const SizedBox(height: 8),
                            Text(client.notes!, style: TextStyle(color: Colors.grey[600], height: 1.6)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}


