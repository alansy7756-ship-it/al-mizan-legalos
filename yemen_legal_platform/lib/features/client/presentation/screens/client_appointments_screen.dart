import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../shared/widgets/whatsapp_utils.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';

class ClientAppointmentsScreen extends StatefulWidget {
  const ClientAppointmentsScreen({super.key});

  @override
  State<ClientAppointmentsScreen> createState() => _ClientAppointmentsScreenState();
}

class _ClientAppointmentsScreenState extends State<ClientAppointmentsScreen> {
  final List<Map<String, dynamic>> _appointments = [
    {'title': 'جلسة محكمة', 'date': '2026-06-02', 'time': '10:00 ص', 'location': 'محكمة صنعاء الابتدائية - القاعة 3', 'type': 'جلسة'},
    {'title': 'مقابلة المحامي', 'date': '2026-06-05', 'time': '11:00 ص', 'location': 'مكتب المحامي - الطابق الثاني', 'type': 'مقابلة'},
    {'title': 'تقديم مستندات', 'date': '2026-06-10', 'time': '09:00 ص', 'location': 'محكمة صنعاء - قسم التوثيق', 'type': 'إجراء'},
  ];

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(context.l10n.clientUpcomingDates)),
      body: _appointments.isEmpty
          ? EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'لا توجد مواعيد قادمة',
              subtitle: 'سيتم إضافة المواعيد هنا عند تحديدها',
              actionLabel: 'تواصل مع المحامي',
              onAction: () => WhatsAppUtils.openChat(
                phone: '967771027922',
                message: 'السلام عليكم، أود الاستفسار عن مواعيدي',
              ),
            )
          : RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _appointments.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Text('المواعيد القادمة', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.goldColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text('${_appointments.length} موعد', style: TextStyle(fontSize: 12, color: AppTheme.goldColor)),
                          ),
                        ],
                      ),
                    );
                  }
                  final a = _appointments[index - 1];
                  final month = (a['date'] as String).split('-')[1];
                  final day = (a['date'] as String).split('-')[2];
                  final monthNames = {'06': 'يونيو', '05': 'مايو', '07': 'يوليو'};
                  final monthName = monthNames[month] ?? month;

                  Color typeColor;
                  switch (a['type']) {
                    case 'جلسة': typeColor = Colors.red; break;
                    case 'مقابلة': typeColor = Colors.blue; break;
                    default: typeColor = AppTheme.goldColor; break;
                  }

                  return FadeIn(
                    delayMs: (index - 1) * 60,
                    child: GlassCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: typeColor.withAlpha(20), borderRadius: BorderRadius.circular(10)),
                          child: Column(children: [
                            Text(day, style: TextStyle(fontWeight: FontWeight.bold, color: typeColor, fontSize: 16)),
                            Text(monthName, style: TextStyle(fontSize: 10, color: typeColor)),
                          ]),
                        ),
                        title: Text(a['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.access_time_rounded, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text('${a['time']}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            ]),
                            Row(children: [
                              const Icon(Icons.location_on_rounded, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(child: Text('${a['location']}', style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
                            ]),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}


