import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/layout/main_scaffold.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../providers/calendar_provider.dart';

class CalendarViewScreen extends StatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen> {
  late DateTime _currentMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedDate = now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CalendarProvider>().fetchAll(year: _currentMonth.year, month: _currentMonth.month);
    });
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
    context.read<CalendarProvider>().fetchAll(year: _currentMonth.year, month: _currentMonth.month);
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
    context.read<CalendarProvider>().fetchAll(year: _currentMonth.year, month: _currentMonth.month);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return MainScaffold(
      title: 'التقويم والجلسات',
      body: Consumer<CalendarProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.error != null) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchAll());

          return RefreshIndicator(
            onRefresh: () => provider.fetchAll(year: _currentMonth.year, month: _currentMonth.month),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildMonthHeader(),
                  const SizedBox(height: 12),
                  _buildCalendarGrid(provider),
                  const SizedBox(height: 16),
                  _buildDayEvents(provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthHeader() {
    final arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.chevron_right_rounded), onPressed: _previousMonth),
          Text(
            '${arabicMonths[_currentMonth.month - 1]} ${_currentMonth.year}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(icon: const Icon(Icons.chevron_left_rounded), onPressed: _nextMonth),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid(CalendarProvider provider) {
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    final today = DateTime.now();
    final dayHeaders = ['س', 'أ', 'ن', 'ث', 'ر', 'خ', 'ج'];

    final rows = <List<int?>>[];
    var day = 1;
    for (var r = 0; r < 6; r++) {
      if (day > daysInMonth) break;
      final row = <int?>[];
      for (var c = 0; c < 7; c++) {
        if (r == 0 && c < firstWeekday % 7) {
          row.add(null);
        } else if (day <= daysInMonth) {
          row.add(day);
          day++;
        } else {
          row.add(null);
        }
      }
      rows.add(row);
    }

    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: dayHeaders.map((d) => Expanded(
              child: Center(child: Text(d, style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w600))),
            )).toList(),
          ),
          const SizedBox(height: 8),
          ...rows.map((row) => Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              children: row.map((day) {
                if (day == null) return const Expanded(child: SizedBox());
                final date = DateTime(_currentMonth.year, _currentMonth.month, day);
                final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
                final isSelected = _selectedDate != null &&
                    _selectedDate!.year == date.year &&
                    _selectedDate!.month == date.month &&
                    _selectedDate!.day == date.day;
                final hasEvent = provider.hasEventsOnDate(date);
                final isFriday = date.weekday == 6;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: isSelected ? BoxDecoration(
                        color: AppTheme.goldColor,
                        borderRadius: BorderRadius.circular(8),
                      ) : null,
                      child: Column(
                        children: [
                          Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.white : isToday ? AppTheme.goldColor : isFriday ? Colors.red[300] : Colors.black87,
                            ),
                          ),
                          if (hasEvent)
                            Container(
                              width: 5, height: 5,
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : AppTheme.goldColor,
                                shape: BoxShape.circle,
                              ),
                            )
                          else
                            const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildDayEvents(CalendarProvider provider) {
    if (_selectedDate == null) return const SizedBox.shrink();
    final events = provider.getEventsForDate(_selectedDate!);
    final dateStr = '${_selectedDate!.year}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.day.toString().padLeft(2, '0')}';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day).difference(today).inDays;
    final dayLabel = diff == 0 ? 'اليوم' : diff == 1 ? 'غداً' : diff == -1 ? 'أمس' : dateStr;

    return FadeIn(
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppTheme.goldColor.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.event_rounded, color: AppTheme.goldColor, size: 18),
                ),
                const SizedBox(width: 10),
                Text(dayLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showEventDialog(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.goldColor.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 14, color: AppTheme.goldColor),
                        SizedBox(width: 2),
                        Text('إضافة', style: TextStyle(fontSize: 11, color: AppTheme.goldColor)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text('${events.length} أحداث', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
            const SizedBox(height: 12),
            if (events.isEmpty)
              const EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'لا توجد أحداث في هذا اليوم',
              )
            else
              ...events.map((e) => e is CalendarEvent
                  ? _buildCalendarEventCard(e)
                  : _buildSessionCard(e as SessionEvent)),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarEventCard(CalendarEvent event) {
    final (icon, color, label) = switch (event.eventType) {
      'hearing' => (Icons.gavel_rounded, Colors.red, 'جلسة'),
      'meeting' => (Icons.people_rounded, Colors.blue, 'اجتماع'),
      'deadline' => (Icons.alarm_rounded, Colors.orange, 'موعد نهائي'),
      'reminder' => (Icons.notifications_rounded, Colors.green, 'تذكير'),
      _ => (Icons.event_rounded, Colors.grey, 'حدث'),
    };
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(width: 3, height: 44, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withAlpha(15), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(label, style: TextStyle(fontSize: 10, color: color)),
                    if (event.location != null && event.location!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.location_on_rounded, size: 10, color: Colors.grey),
                      const SizedBox(width: 2),
                      Text(event.location!, style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${event.startTime.hour.toString().padLeft(2, '0')}:${event.startTime.minute.toString().padLeft(2, '0')}',
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(SessionEvent session) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(width: 3, height: 44, decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: Colors.red.withAlpha(15), borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.gavel_rounded, size: 18, color: Colors.red),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.caseTitle, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text('جلسة محكمة', style: TextStyle(fontSize: 10, color: Colors.red[600])),
                    if (session.caseNumber != null && session.caseNumber!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text('#${session.caseNumber}', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                    if (session.location != null && session.location!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.location_on_rounded, size: 10, color: Colors.grey),
                      const SizedBox(width: 2),
                      Expanded(child: Text(session.location!, style: TextStyle(fontSize: 10, color: Colors.grey))),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${session.date.hour.toString().padLeft(2, '0')}:${session.date.minute.toString().padLeft(2, '0')}',
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showEventDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final locationController = TextEditingController();
    String eventType = 'reminder';
    DateTime selectedDate = _selectedDate ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة حدث'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'العنوان', prefixIcon: Icon(Icons.title_rounded)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: eventType,
                decoration: const InputDecoration(labelText: 'النوع', prefixIcon: Icon(Icons.category_rounded)),
                items: const [
                  DropdownMenuItem(value: 'hearing', child: Text('جلسة')),
                  DropdownMenuItem(value: 'meeting', child: Text('اجتماع')),
                  DropdownMenuItem(value: 'deadline', child: Text('موعد نهائي')),
                  DropdownMenuItem(value: 'reminder', child: Text('تذكير')),
                ],
                onChanged: (v) => eventType = v ?? 'reminder',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'الوصف', prefixIcon: Icon(Icons.description_rounded)),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'المكان', prefixIcon: Icon(Icons.location_on_rounded)),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.date_range_rounded),
                title: Text('${selectedDate.year}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.day.toString().padLeft(2, '0')}'),
                onTap: () async {
                  final d = await showDatePicker(context: ctx, initialDate: selectedDate, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 365)));
                  if (d != null) selectedDate = d;
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time_rounded),
                title: Text('${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'),
                onTap: () async {
                  final t = await showTimePicker(context: ctx, initialTime: selectedTime);
                  if (t != null) selectedTime = t;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.commonCancel)),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              Navigator.pop(ctx);
              final start = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, selectedTime.hour, selectedTime.minute);
              final end = start.add(const Duration(hours: 1));
              try {
                await context.read<CalendarProvider>().createEvent({
                  'title': title,
                  'event_type': eventType,
                  'description': descController.text.trim(),
                  'location': locationController.text.trim(),
                  'start_time': start.toIso8601String(),
                  'end_time': end.toIso8601String(),
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تمت إضافة الحدث'), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('فشل إضافة الحدث'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}
