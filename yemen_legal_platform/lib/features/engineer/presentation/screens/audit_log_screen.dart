import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/audit_log_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/empty_state.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  String? _selectedFilter;
  final List<String> _filters = ['create', 'update', 'delete'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuditLogProvider>().fetchLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<AuditLogProvider>();

    return MainScaffold(
      title: l10n.auditLogTitle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      label: Text(l10n.auditLogAll),
                      selected: _selectedFilter == null,
                      onSelected: (_) {
                        setState(() => _selectedFilter = null);
                        context.read<AuditLogProvider>().fetchLogs();
                      },
                    ),
                  ),
                  ..._filters.map((filter) {
                    final label = switch (filter) {
                      'create' => 'إنشاء',
                      'update' => 'تعديل',
                      'delete' => 'حذف',
                      _ => filter,
                    };
                    final isSelected = filter == _selectedFilter;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: Text(label),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() => _selectedFilter = filter);
                          context.read<AuditLogProvider>().fetchLogs(action: filter);
                        },
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.logs.isEmpty
                ? const LoadingWidget()
                : provider.error != null && provider.logs.isEmpty
                    ? ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchLogs())
                    : provider.logs.isEmpty
                        ? EmptyState(title: l10n.commonNoData)
                        : RefreshIndicator(
                            onRefresh: () => provider.fetchLogs(),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: provider.logs.length,
                              itemBuilder: (context, index) {
                                final log = provider.logs[index];
                                final action = log['action_display'] as String? ?? log['action'] as String? ?? '';
                                final userName = log['user_name'] as String? ?? log['user_email'] as String? ?? '';
                                final modelName = log['model_name'] as String? ?? '';
                                final time = log['created_at'] as String? ?? '';
                                final details = log['details'] as Map<String, dynamic>? ?? {};

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 20,
                                      backgroundColor: _getTypeColor(log['action'] as String?).withAlpha(25),
                                      child: Icon(_getTypeIcon(log['action'] as String?), color: _getTypeColor(log['action'] as String?), size: 20),
                                    ),
                                    title: Text(action, style: const TextStyle(fontWeight: FontWeight.w500)),
                                    subtitle: Text(
                                      '$userName - $modelName - ${_formatTime(time)}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    trailing: details.isNotEmpty
                                        ? Text(details.keys.first, style: TextStyle(fontSize: 11, color: _getTypeColor(log['action'] as String?)))
                                        : null,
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

  String _formatTime(String iso) {
    try {
      return iso.substring(0, 16).replaceAll('T', ' ');
    } catch (_) {
      return iso;
    }
  }

  Color _getTypeColor(String? action) {
    switch (action) {
      case 'create': return Colors.green;
      case 'update': return Colors.blue;
      case 'delete': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getTypeIcon(String? action) {
    switch (action) {
      case 'create': return Icons.add_circle;
      case 'update': return Icons.edit;
      case 'delete': return Icons.delete;
      default: return Icons.info;
    }
  }
}
