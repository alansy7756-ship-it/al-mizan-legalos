import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../shared/widgets/common/loading_widget.dart';

class VisitorBrowseScreen extends StatefulWidget {
  const VisitorBrowseScreen({super.key});
  @override
  State<VisitorBrowseScreen> createState() => _VisitorBrowseScreenState();
}

class _VisitorBrowseScreenState extends State<VisitorBrowseScreen> {
  final HttpClient _http = HttpClient();
  List<dynamic> _laws = [];
  List<dynamic> _firms = [];
  bool _isLoading = true;
  String? _error;
  String _tab = 'laws';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final lawsData = await _http.get('${ApiEndpoints.clients}public/laws/', skipAuth: true);
      final firmsData = await _http.get('${ApiEndpoints.clients}public/firms/', skipAuth: true);
      final lawsList = lawsData['results'] as List? ?? lawsData as List? ?? [];
      final firmsList = firmsData['results'] as List? ?? firmsData as List? ?? [];
      if (mounted) setState(() { _laws = lawsList; _firms = firmsList; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'حدث خطأ في تحميل البيانات'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تصفح الخدمات'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(
            children: [
              Expanded(child: _tabButton('laws', 'القوانين', Icons.book_rounded)),
              Expanded(child: _tabButton('firms', 'مكاتب المحاماة', Icons.business_rounded)),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.error_rounded, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(_error!),
                  const SizedBox(height: 16),
                  FilledButton.icon(onPressed: _loadData, icon: const Icon(Icons.refresh_rounded), label: const Text('إعادة المحاولة')),
                ]))
              : _tab == 'laws' ? _buildLawsTab() : _buildFirmsTab(),
    );
  }

  Widget _tabButton(String tab, String label, IconData icon) {
    final isActive = _tab == tab;
    return GestureDetector(
      onTap: () => setState(() => _tab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: isActive ? AppTheme.goldColor : Colors.transparent, width: 2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: isActive ? AppTheme.goldColor : Colors.grey),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: isActive ? AppTheme.goldColor : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildLawsTab() {
    if (_laws.isEmpty) return const EmptyState(icon: Icons.book_rounded, title: 'لا توجد قوانين منشورة');
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _laws.length,
      itemBuilder: (context, i) {
        final law = _laws[i];
        return FadeIn(
          delayMs: i * 50,
          child: GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            onTap: () => context.push('/laws/${law['id']}'),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppTheme.goldColor.withAlpha(20), AppTheme.goldColor.withAlpha(8)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.gavel_rounded, color: AppTheme.goldColor, size: 22),
              ),
              title: Text(law['title'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(law['category'] as String? ?? '', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFirmsTab() {
    if (_firms.isEmpty) return const EmptyState(icon: Icons.business_rounded, title: 'لا توجد مكاتب مسجلة');
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _firms.length,
      itemBuilder: (context, i) {
        final firm = _firms[i];
        return FadeIn(
          delayMs: i * 50,
          child: GlassCard(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.blue.withAlpha(20), Colors.blue.withAlpha(8)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.business_rounded, color: Colors.blue, size: 22),
              ),
              title: Text(firm['name'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (firm['phone'] != null && (firm['phone'] as String).isNotEmpty)
                    Text(firm['phone'] as String, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  if (firm['email'] != null && (firm['email'] as String).isNotEmpty)
                    Text(firm['email'] as String, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            ),
          ),
        );
      },
    );
  }
}
