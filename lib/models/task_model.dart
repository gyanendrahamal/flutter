import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

enum TaskStatus {
  todo,
  inProgress,
  review,
  done;

  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.review:
        return 'In Review';
      case TaskStatus.done:
        return 'Done';
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.todo:
        return AppColors.lightTextSecondary;
      case TaskStatus.inProgress:
        return AppColors.info;
      case TaskStatus.review:
        return AppColors.warning;
      case TaskStatus.done:
        return AppColors.success;
    }
  }

  Color get softColor {
    switch (this) {
      case TaskStatus.todo:
        return AppColors.priorityLowSoft;
      case TaskStatus.inProgress:
        return AppColors.infoSoft;
      case TaskStatus.review:
        return AppColors.warningSoft;
      case TaskStatus.done:
        return AppColors.successSoft;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskStatus.todo:
        return Icons.circle_outlined;
      case TaskStatus.inProgress:
        return Icons.timelapse_rounded;
      case TaskStatus.review:
        return Icons.rate_review_outlined;
      case TaskStatus.done:
        return Icons.check_circle_rounded;
    }
  }
}

enum TaskPriority {
  urgent,
  high,
  medium,
  low;

  String get label {
    switch (this) {
      case TaskPriority.urgent:
        return 'Urgent';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.urgent:
        return AppColors.priorityUrgent;
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  Color get softColor {
    switch (this) {
      case TaskPriority.urgent:
        return AppColors.priorityUrgentSoft;
      case TaskPriority.high:
        return AppColors.priorityHighSoft;
      case TaskPriority.medium:
        return AppColors.priorityMediumSoft;
      case TaskPriority.low:
        return AppColors.priorityLowSoft;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskPriority.urgent:
        return Icons.error_rounded;
      case TaskPriority.high:
        return Icons.arrow_upward_rounded;
      case TaskPriority.medium:
        return Icons.drag_handle_rounded;
      case TaskPriority.low:
        return Icons.arrow_downward_rounded;
    }
  }
}

class ChecklistItem {
  final String id;
  final String title;
  final bool isCompleted;

  ChecklistItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );

  ChecklistItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final String projectId;
  final DateTime? dueDate;
  final List<String> tags;
  final List<ChecklistItem> checklist;
  final int estimatedMinutes;
  final int spentMinutes;
  final DateTime createdAt;
  final DateTime? completedAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.status = TaskStatus.todo,
    this.priority = TaskPriority.medium,
    required this.projectId,
    this.dueDate,
    this.tags = const [],
    this.checklist = const [],
    this.estimatedMinutes = 60,
    this.spentMinutes = 0,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isOverdue {
    if (status == TaskStatus.done || dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.isBefore(DateTime(now.year, now.month, now.day));
  }

  bool get isDueToday {
    if (status == TaskStatus.done || dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  double get checklistProgress {
    if (checklist.isEmpty) return 0.0;
    final completed = checklist.where((item) => item.isCompleted).length;
    return completed / checklist.length;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'status': status.name,
        'priority': priority.name,
        'projectId': projectId,
        'dueDate': dueDate?.toIso8601String(),
        'tags': tags,
        'checklist': checklist.map((item) => item.toJson()).toList(),
        'estimatedMinutes': estimatedMinutes,
        'spentMinutes': spentMinutes,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        status: TaskStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => TaskStatus.todo,
        ),
        priority: TaskPriority.values.firstWhere(
          (e) => e.name == json['priority'],
          orElse: () => TaskPriority.medium,
        ),
        projectId: json['projectId'] as String? ?? 'default',
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'] as String)
            : null,
        tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
            [],
        checklist: (json['checklist'] as List<dynamic>?)
                ?.map((item) => ChecklistItem.fromJson(item as Map<String, dynamic>))
                .toList() ??
            [],
        estimatedMinutes: json['estimatedMinutes'] as int? ?? 60,
        spentMinutes: json['spentMinutes'] as int? ?? 0,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
            : DateTime.now(),
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'] as String)
            : null,
      );

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    String? projectId,
    DateTime? dueDate,
    List<String>? tags,
    List<ChecklistItem>? checklist,
    int? estimatedMinutes,
    int? spentMinutes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      projectId: projectId ?? this.projectId,
      dueDate: dueDate ?? this.dueDate,
      tags: tags ?? this.tags,
      checklist: checklist ?? this.checklist,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      spentMinutes: spentMinutes ?? this.spentMinutes,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
