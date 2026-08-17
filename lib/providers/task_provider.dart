import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  List<TaskModel> _tasks = [];
  String _searchQuery = '';
  TaskPriority? _priorityFilter;
  String? _projectFilter;
  final Uuid _uuid = const Uuid();

  List<TaskModel> get allTasks => _tasks;
  String get searchQuery => _searchQuery;
  TaskPriority? get priorityFilter => _priorityFilter;
  String? get projectFilter => _projectFilter;

  void initialize(List<TaskModel> initialTasks) {
    _tasks = List.from(initialTasks);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void setProjectFilter(String? projectId) {
    _projectFilter = projectId;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _priorityFilter = null;
    _projectFilter = null;
    notifyListeners();
  }

  List<TaskModel> get filteredTasks {
    return _tasks.where((task) {
      if (_projectFilter != null && task.projectId != _projectFilter) {
        return false;
      }
      if (_priorityFilter != null && task.priority != _priorityFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final matchesTitle = task.title.toLowerCase().contains(_searchQuery);
        final matchesDesc = task.description.toLowerCase().contains(_searchQuery);
        final matchesTags = task.tags.any((tag) => tag.toLowerCase().contains(_searchQuery));
        if (!matchesTitle && !matchesDesc && !matchesTags) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<TaskModel> getTasksByStatus(TaskStatus status) {
    return filteredTasks.where((task) => task.status == status).toList();
  }

  TaskModel? getTaskById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  void addTask({
    required String title,
    String description = '',
    required String projectId,
    TaskStatus status = TaskStatus.todo,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
    List<String> tags = const [],
    List<ChecklistItem> checklist = const [],
    int estimatedMinutes = 60,
  }) {
    final task = TaskModel(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      projectId: projectId,
      status: status,
      priority: priority,
      dueDate: dueDate,
      tags: tags,
      checklist: checklist,
      estimatedMinutes: estimatedMinutes,
      spentMinutes: 0,
    );
    _tasks.add(task);
    notifyListeners();
  }

  void updateTask(TaskModel updatedTask) {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  void updateTaskStatus(String taskId, TaskStatus newStatus) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final isNowDone = newStatus == TaskStatus.done;
      _tasks[index] = task.copyWith(
        status: newStatus,
        completedAt: isNowDone ? DateTime.now() : null,
      );
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  void toggleChecklistItem(String taskId, String checklistItemId) {
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      final updatedChecklist = task.checklist.map((item) {
        if (item.id == checklistItemId) {
          return item.copyWith(isCompleted: !item.isCompleted);
        }
        return item;
      }).toList();
      _tasks[taskIndex] = task.copyWith(checklist: updatedChecklist);
      notifyListeners();
    }
  }

  void addSpentMinutes(String taskId, int minutes) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      _tasks[index] = task.copyWith(spentMinutes: task.spentMinutes + minutes);
      notifyListeners();
    }
  }

  // Analytics Helpers
  int get totalTaskCount => _tasks.length;
  int get completedTaskCount =>
      _tasks.where((t) => t.status == TaskStatus.done).length;
  int get inProgressTaskCount =>
      _tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get reviewTaskCount =>
      _tasks.where((t) => t.status == TaskStatus.review).length;
  int get todoTaskCount =>
      _tasks.where((t) => t.status == TaskStatus.todo).length;

  int get overdueTaskCount => _tasks.where((t) => t.isOverdue).length;
  int get dueTodayCount => _tasks.where((t) => t.isDueToday).length;

  double get completionRate {
    if (_tasks.isEmpty) return 0.0;
    return (completedTaskCount / _tasks.length) * 100;
  }

  int get totalSpentMinutes =>
      _tasks.fold<int>(0, (sum, task) => sum + task.spentMinutes);

  int get totalEstimatedMinutes =>
      _tasks.fold<int>(0, (sum, task) => sum + task.estimatedMinutes);

  List<TaskModel> get highPriorityTasks => _tasks
      .where((t) =>
          (t.priority == TaskPriority.urgent || t.priority == TaskPriority.high) &&
          t.status != TaskStatus.done)
      .toList();
}
