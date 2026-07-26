import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final List<Map<String, dynamic>> _events = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      await Future.delayed(const Duration(milliseconds: 300));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Map<String, List<Map<String, dynamic>>> _groupByDate() {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final e in _events) {
      final date = (e['start_time'] as DateTime).toString().substring(0, 10);
      grouped.putIfAbsent(date, () => []).add(e);
    }
    return grouped;
  }

  String _dateLabel(String date) {
    final d = DateTime.tryParse(date);
    if (d == null) return date;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(d.year, d.month, d.day).difference(today).inDays;
    if (diff == 0) return context.l10n.commonToday;
    if (diff == 1) return context.l10n.commonTomorrow;
    if (diff == -1) return context.l10n.commonYesterday;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  IconData _eventIcon(String type) {
    return switch (type) {
      'hearing' => Icons.gavel,
      'meeting' => Icons.people,
      'deadline' => Icons.alarm,
      'reminder' => Icons.notifications,
      _ => Icons.event,
    };
  }

  Color _eventColor(String type) {
    return switch (type) {
      'hearing' => Colors.red,
      'meeting' => Colors.blue,
      'deadline' => Colors.orange,
      'reminder' => Colors.green,
      _ => AppTheme.goldColor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grouped = _groupByDate();
    final dates = grouped.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text(l10n.calendarTitle)),
      body: RefreshIndicator(
        onRefresh: _loadEvents,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _events.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_month, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(l10n.calendarNoEvents, style: Theme.of(context).textTheme.titleLarge),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: dates.length,
                    itemBuilder: (context, i) {
                      final date = dates[i];
                      final dayEvents = grouped[date]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              _dateLabel(date),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          ...dayEvents.map((e) => _buildEventCard(e, l10n)),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event, AppLocalizations l10n) {
    final type = event['event_type'] as String? ?? '';
    final start = event['start_time'] as DateTime;
    final end = event['end_time'] as DateTime;
    final title = event['title'] as String? ?? '';
    final location = event['location'] as String? ?? '';
    final caseTitle = event['case_title'] as String?;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 60,
              decoration: BoxDecoration(
                color: _eventColor(type),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Icon(_eventIcon(type), size: 20, color: _eventColor(type)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')} - ${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  if (location.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 12, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(location, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ],
                  if (caseTitle != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.gavel, size: 12, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(caseTitle, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


