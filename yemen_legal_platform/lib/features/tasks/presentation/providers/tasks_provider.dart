import 'package:flutter/foundation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/http_client.dart';
import '../../data/models/task_models.dart';

class TasksProvider extends ChangeNotifier {
  final HttpClient _http = HttpClient();

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _error;

  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<TaskModel> get todoTasks => _tasks.where((t) => t.status == TaskStatus.todo).toList();
  List<TaskModel> get inProgressTasks => _tasks.where((t) => t.status == TaskStatus.inProgress).toList();
  List<TaskModel> get inReviewTasks => _tasks.where((t) => t.status == TaskStatus.inReview).toList();
  List<TaskModel> get doneTasks => _tasks.where((t) => t.status == TaskStatus.done).toList();

  Future<void> fetchTasks({String? status, String? priority}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (status != null) params['status'] = status;
      if (priority != null) params['priority'] = priority;
      final data = await _http.get(ApiEndpoints.tasks, queryParams: params.isNotEmpty ? params : null);
      final results = data['results'] as List? ?? [];
      _tasks = results.map((j) => TaskModel.fromJson(j as Map<String, dynamic>)).toList();
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateTaskStatus(int taskId, TaskStatus newStatus) async {
    final statusStr = switch (newStatus) {
      TaskStatus.todo => 'todo',
      TaskStatus.inProgress => 'in_progress',
      TaskStatus.inReview => 'in_review',
      TaskStatus.done => 'done',
    };

    try {
      await _http.patch('${ApiEndpoints.tasks}$taskId/', data: {'status': statusStr});
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(status: newStatus);
        notifyListeners();
      }
      return true;
    } on HttpException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _error = ErrorMessages.serverError;
      notifyListeners();
      return false;
    }
  }

  void reorderTasksWithinColumn(int oldIndex, int newIndex, TaskStatus column) {
    final columnTasks = _tasks.where((t) => t.status == column).toList();
    if (oldIndex >= columnTasks.length || newIndex > columnTasks.length) return;

    final moved = columnTasks.removeAt(oldIndex);
    columnTasks.insert(newIndex, moved);

    final nonColumn = _tasks.where((t) => t.status != column).toList();
    _tasks = [...nonColumn, ...columnTasks];
    notifyListeners();
  }

  void moveTaskToColumn(int taskId, TaskStatus targetStatus) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(status: targetStatus);
    notifyListeners();
    updateTaskStatus(taskId, targetStatus);
  }

  Future<bool> createTask(TaskModel task) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.post(ApiEndpoints.tasks, data: task.toJson());
      _isLoading = false;
      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> updateTask(int taskId, TaskModel task) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _http.put('${ApiEndpoints.tasks}$taskId/', data: task.toJson());
      _isLoading = false;
      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = ErrorMessages.serverError;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
