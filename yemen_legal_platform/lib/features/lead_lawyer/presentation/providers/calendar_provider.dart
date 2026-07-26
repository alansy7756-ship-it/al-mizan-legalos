import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';

class CalendarEvent {
  final int id;
  final String title;
  final String? description;
  final String eventType;
  final DateTime startTime;
  final DateTime endTime;
  final String? location;
  final bool isAllDay;
  final int? caseId;

  CalendarEvent({
    required this.id,
    required this.title,
    this.description,
    required this.eventType,
    required this.startTime,
    required this.endTime,
    this.location,
    this.isAllDay = false,
    this.caseId,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      eventType: json['event_type'] as String? ?? 'reminder',
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      location: json['location'] as String?,
      isAllDay: json['is_all_day'] as bool? ?? false,
      caseId: json['case'] as int?,
    );
  }
}

class SessionEvent {
  final int id;
  final int caseId;
  final String caseTitle;
  final String? caseNumber;
  final DateTime date;
  final String? location;
  final String? judge;
  final String? notes;

  SessionEvent({
    required this.id,
    required this.caseId,
    required this.caseTitle,
    this.caseNumber,
    required this.date,
    this.location,
    this.judge,
    this.notes,
  });

  factory SessionEvent.fromJson(Map<String, dynamic> json) {
    return SessionEvent(
      id: json['id'] as int,
      caseId: json['case'] as int? ?? 0,
      caseTitle: json['case_title'] as String? ?? '',
      caseNumber: json['case_number'] as String?,
      date: DateTime.parse(json['date'] as String),
      location: json['location'] as String?,
      judge: json['judge'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class CalendarProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<CalendarEvent> _events = [];
  List<SessionEvent> _sessions = [];
  bool _isLoading = false;
  String? _error;

  List<CalendarEvent> get events => _events;
  List<SessionEvent> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<dynamic> getEventsForDate(DateTime date) {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final result = <dynamic>[];
    for (final e in _events) {
      final eStr = '${e.startTime.year}-${e.startTime.month.toString().padLeft(2, '0')}-${e.startTime.day.toString().padLeft(2, '0')}';
      if (eStr == dateStr) result.add(e);
    }
    for (final s in _sessions) {
      final sStr = '${s.date.year}-${s.date.month.toString().padLeft(2, '0')}-${s.date.day.toString().padLeft(2, '0')}';
      if (sStr == dateStr) result.add(s);
    }
    result.sort((a, b) {
      final ta = a is CalendarEvent ? a.startTime : (a as SessionEvent).date;
      final tb = b is CalendarEvent ? b.startTime : (b as SessionEvent).date;
      return ta.compareTo(tb);
    });
    return result;
  }

  bool hasEventsOnDate(DateTime date) {
    return getEventsForDate(date).isNotEmpty;
  }

  Future<void> fetchAll({int? year, int? month}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.wait([_fetchEvents(year: year, month: month), _fetchSessions()]);
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchEvents({int? year, int? month}) async {
    try {
      final params = <String, String>{};
      if (year != null) params['date_from'] = '$year-${month?.toString().padLeft(2, '0') ?? '01'}-01';
      if (year != null) {
        final nextMonth = month == 12 ? 1 : (month ?? 1) + 1;
        final nextYear = month == 12 ? year + 1 : year;
        params['date_to'] = '$nextYear-${nextMonth.toString().padLeft(2, '0')}-01';
      }
      final data = await _http.get(ApiEndpoints.calendar, queryParams: params.isNotEmpty ? params : null);
      final results = data['results'] as List? ?? [];
      _events = results.map((j) => CalendarEvent.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (_) {
      _events = [];
    }
  }

  Future<void> _fetchSessions() async {
    try {
      final data = await _http.get(ApiEndpoints.sessions);
      final results = data['results'] as List? ?? [];
      _sessions = results.map((j) => SessionEvent.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (_) {
      _sessions = [];
    }
  }

  Future<void> createEvent(Map<String, dynamic> eventData) async {
    try {
      await _http.post(ApiEndpoints.calendar, data: eventData);
      await _fetchEvents();
      notifyListeners();
    } on HttpException catch (e) {
      _error = e.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateEvent(int id, Map<String, dynamic> eventData) async {
    try {
      await _http.patch('${ApiEndpoints.calendar}$id/', data: eventData);
      await _fetchEvents();
      notifyListeners();
    } on HttpException catch (e) {
      _error = e.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteEvent(int id) async {
    try {
      await _http.delete('${ApiEndpoints.calendar}$id/');
      _events.removeWhere((e) => e.id == id);
      notifyListeners();
    } on HttpException catch (e) {
      _error = e.message;
      notifyListeners();
      rethrow;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
