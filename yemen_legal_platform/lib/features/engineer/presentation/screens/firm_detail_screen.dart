import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/providers/firms_provider.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../core/theme/app_theme.dart';

class FirmDetailScreen extends StatefulWidget {
  final int firmId;

  const FirmDetailScreen({super.key, required this.firmId});

  @override
  State<FirmDetailScreen> createState() => _FirmDetailScreenState();
}

class _FirmDetailScreenState extends State<FirmDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FirmsProvider>().fetchFirmDetail(widget.firmId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<FirmsProvider>();
    final firm = provider.selectedFirm;

    return MainScaffold(
      title: '${l10n.firmInfo} #${widget.firmId}',
      body: provider.isLoading && firm == null
          ? const LoadingWidget()
          : provider.error != null && firm == null
              ? ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchFirmDetail(widget.firmId))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(context, firm!),
                      const SizedBox(height: 16),
                      _buildDetails(context, firm),
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Map<String, dynamic> firm) {
    final l10n = context.l10n;
    final name = firm['name'] as String? ?? '';
    final slug = firm['slug'] as String? ?? '';
    final isActive = firm['is_active'] as bool? ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTheme.goldColor,
                  child: Text(name.isNotEmpty ? name[0] : 'م', style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(slug, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isActive ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isActive ? l10n.commonActive : l10n.commonInactive,
                          style: TextStyle(fontSize: 12, color: isActive ? Colors.green : Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, Map<String, dynamic> firm) {
    final plan = firm['plan'] as String? ?? '--';
    final subscription = firm['subscription'] as String? ?? '--';
    final maxUsers = firm['max_users'] as int? ?? 0;
    final phone = firm['phone'] as String? ?? '--';
    final email = firm['email'] as String? ?? '--';
    final address = firm['address'] as String? ?? '--';
    final license = firm['license_number'] as String? ?? '--';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تفاصيل المكتب', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildInfoRow('الباقة', plan),
            _buildInfoRow('الاشتراك', subscription),
            _buildInfoRow('الحد الأقصى للمستخدمين', '$maxUsers'),
            const Divider(),
            _buildInfoRow('رقم الترخيص', license),
            _buildInfoRow('الهاتف', phone),
            _buildInfoRow('البريد الإلكتروني', email),
            _buildInfoRow('العنوان', address),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500), textAlign: TextAlign.left)),
        ],
      ),
    );
  }
}
