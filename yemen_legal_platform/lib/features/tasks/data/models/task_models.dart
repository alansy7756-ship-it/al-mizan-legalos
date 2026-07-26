enum TaskPriority { low, medium, high, urgent }

enum TaskStatus { todo, inProgress, inReview, done }

class TaskModel {
  final int id;
  final String titleAr;
  final String? descriptionAr;
  final String? caseName;
  final int? caseId;
  final String? assignedToName;
  final int? assignedToId;
  final String createdBy;
  final TaskStatus status;
  final TaskPriority priority;
  final DateTime? dueDate;
  final DateTime createdAt;
  final List<String>? tags;

  const TaskModel({
    required this.id,
    required this.titleAr,
    this.descriptionAr,
    this.caseName,
    this.caseId,
    this.assignedToName,
    this.assignedToId,
    this.createdBy = '',
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    this.dueDate,
    required this.createdAt,
    this.tags,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as int,
      titleAr: json['title'] as String? ?? json['title_ar'] as String? ?? '',
      descriptionAr: json['description'] as String? ?? json['description_ar'] as String?,
      caseName: json['case_name'] as String?,
      caseId: json['case'] as int?,
      assignedToName: json['assigned_to_name'] as String?,
      assignedToId: json['assigned_to'] as int?,
      createdBy: json['created_by_name'] as String? ?? '',
      status: _parseStatus(json['status'] as String?),
      priority: _parsePriority(json['priority'] as String?),
      dueDate: json['due_date'] != null ? DateTime.tryParse(json['due_date'] as String) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      tags: json['tags'] != null ? (json['tags'] as List).cast<String>() : null,
    );
  }

  static TaskStatus _parseStatus(String? s) {
    return switch (s) {
      'in_progress' => TaskStatus.inProgress,
      'in_review' => TaskStatus.inReview,
      'done' => TaskStatus.done,
      _ => TaskStatus.todo,
    };
  }

  static TaskPriority _parsePriority(String? s) {
    return switch (s) {
      'low' => TaskPriority.low,
      'high' => TaskPriority.high,
      'urgent' => TaskPriority.urgent,
      _ => TaskPriority.medium,
    };
  }

  TaskModel copyWith({TaskStatus? status}) {
    return TaskModel(
      id: id,
      titleAr: titleAr,
      descriptionAr: descriptionAr,
      caseName: caseName,
      caseId: caseId,
      assignedToName: assignedToName,
      assignedToId: assignedToId,
      createdBy: createdBy,
      status: status ?? this.status,
      priority: priority,
      dueDate: dueDate,
      createdAt: createdAt,
      tags: tags,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': titleAr,
    'description': descriptionAr,
    'priority': switch (priority) {
      TaskPriority.low => 'low',
      TaskPriority.medium => 'medium',
      TaskPriority.high => 'high',
      TaskPriority.urgent => 'urgent',
    },
    'due_date': dueDate?.toIso8601String().substring(0, 10),
    'status': switch (status) {
      TaskStatus.todo => 'todo',
      TaskStatus.inProgress => 'in_progress',
      TaskStatus.inReview => 'in_review',
      TaskStatus.done => 'done',
    },
    'case': caseId,
    'assigned_to': assignedToId,
  };
}
