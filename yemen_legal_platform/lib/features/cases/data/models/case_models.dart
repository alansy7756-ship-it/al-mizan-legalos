class CaseModel {
  final int id;
  final String caseNumber;
  final String titleAr;
  final String? titleEn;
  final String status;
  final String stage;
  final String? clientName;
  final int? clientId;
  final String? courtName;
  final String? subjectAr;
  final DateTime? filingDate;
  final DateTime? nextSession;
  final String? assignedToName;
  final int? assignedToId;
  final double feesPaid;
  final double feesDue;
  final bool isActive;
  final List<Session>? sessions;
  final List<CaseTimeline>? timeline;

  const CaseModel({
    required this.id,
    required this.caseNumber,
    required this.titleAr,
    this.titleEn,
    this.status = 'open',
    this.stage = 'investigation',
    this.clientName,
    this.clientId,
    this.courtName,
    this.subjectAr,
    this.filingDate,
    this.nextSession,
    this.assignedToName,
    this.assignedToId,
    this.feesPaid = 0,
    this.feesDue = 0,
    this.isActive = true,
    this.sessions,
    this.timeline,
  });

  factory CaseModel.fromJson(Map<String, dynamic> json) {
    final s = json['status'] as String? ?? 'active';
    return CaseModel(
      id: json['id'] as int,
      caseNumber: json['case_number'] as String? ?? '',
      titleAr: json['title'] as String? ?? json['title_ar'] as String? ?? '',
      titleEn: json['title_en'] as String?,
      status: s == 'active' ? 'open' : s,
      stage: json['stage'] as String? ?? 'investigation',
      clientName: json['client_name'] as String?,
      clientId: json['client'] as int?,
      courtName: json['court'] as String? ?? json['court_name'] as String?,
      subjectAr: json['description'] as String? ?? json['subject_ar'] as String?,
      filingDate: json['filing_date'] != null ? DateTime.tryParse(json['filing_date'] as String) : null,
      nextSession: json['next_session'] != null ? DateTime.tryParse(json['next_session'] as String) : null,
      assignedToName: json['assigned_to_name'] as String?,
      assignedToId: json['assigned_to'] as int?,
      feesPaid: (json['fees_paid'] as num?)?.toDouble() ?? 0,
      feesDue: (json['fees_due'] as num?)?.toDouble() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      sessions: json['sessions'] != null
          ? (json['sessions'] as List).map((s) => Session.fromJson(s as Map<String, dynamic>)).toList()
          : null,
      timeline: json['timeline'] != null
          ? (json['timeline'] as List).map((t) => CaseTimeline.fromJson(t as Map<String, dynamic>)).toList()
          : null,
    );
  }

  String? get _djangoStatus {
    if (status == 'open') return 'active';
    if (status == 'closed') return 'closed';
    if (status == 'archived') return 'archived';
    return status;
  }

  Map<String, dynamic> toJson() => {
    'case_number': caseNumber,
    'title': titleAr,
    'status': _djangoStatus,
    'stage': stage,
    'client': clientId,
    'description': subjectAr,
    'court': courtName,
    'assigned_to': assignedToId,
    'is_active': isActive,
  };
}

class Session {
  final int id;
  final DateTime date;
  final String type;
  final String? outcome;
  final String? notesAr;
  final String? judgeName;

  const Session({
    required this.id,
    required this.date,
    this.type = 'hearing',
    this.outcome,
    this.notesAr,
    this.judgeName,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String? ?? 'hearing',
      outcome: json['outcome'] as String?,
      notesAr: json['notes_ar'] as String?,
      judgeName: json['judge_name'] as String?,
    );
  }
}

class CaseTimeline {
  final int id;
  final String action;
  final String descriptionAr;
  final String? user;
  final DateTime createdAt;

  const CaseTimeline({
    required this.id,
    required this.action,
    required this.descriptionAr,
    this.user,
    required this.createdAt,
  });

  factory CaseTimeline.fromJson(Map<String, dynamic> json) {
    return CaseTimeline(
      id: json['id'] as int,
      action: json['action'] as String? ?? '',
      descriptionAr: json['description_ar'] as String? ?? '',
      user: json['user_name'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
