import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../features/clients/presentation/providers/clients_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';

class ClientsDatabaseScreen extends StatefulWidget {
  const ClientsDatabaseScreen({super.key});

  @override
  State<ClientsDatabaseScreen> createState() => _ClientsDatabaseScreenState();
}

class _ClientsDatabaseScreenState extends State<ClientsDatabaseScreen> {
  String _filter = 'الكل';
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
    return MainScaffold(
      title: 'قاعدة العملاء',
      body: Consumer<ClientsProvider>(
        builder: (context, cp, _) {
          return Column(
            children: [
              _buildHeader(cp.clients.length),
              _buildSearchFilter(),
              Expanded(child: _buildContent(cp)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppTheme.goldColor.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.people, color: AppTheme.goldColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('قاعدة العملاء', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('سجل الموكيلين المركزي ($count)', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilter() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'بحث عن موكل...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.goldColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              filled: true,
              fillColor: Colors.grey[100],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _filterChip('الكل'),
              const SizedBox(width: 8),
              _filterChip('أفراد'),
              const SizedBox(width: 8),
              _filterChip('شركات'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final selected = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.goldColor : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12,
          color: selected ? Colors.white : Colors.grey[600],
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        )),
      ),
    );
  }

  Widget _buildContent(ClientsProvider cp) {
    if (cp.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (cp.clients.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: cp.clients.length,
      itemBuilder: (context, index) {
        final c = cp.clients[index];
        return FadeIn(
          delayMs: index * 50,
          child: GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.goldColor.withAlpha(20),
                child: Text(c.name.isNotEmpty ? c.name[0] : '?', style: const TextStyle(color: AppTheme.goldColor, fontWeight: FontWeight.bold)),
              ),
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(c.phone ?? c.email ?? '', style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              trailing: const Icon(Icons.chevron_left_rounded, color: Colors.grey),
              onTap: () => context.push('/clients/${c.id}'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return EmptyState(
      icon: Icons.people_outline_rounded,
      title: 'لا يوجد عملاء',
      subtitle: 'لم يتم العثور على عملاء مطابقين لبحثك',
      actionLabel: 'إضافة عميل جديد',
      onAction: () => context.push('/clients/add'),
    );
  }
}
