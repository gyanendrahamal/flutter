import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/custom_badge.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/search_input.dart';
import '../../widgets/dialogs/task_dialog.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskProvider = context.watch<TaskProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final pomodoroProvider = context.watch<PomodoroProvider>();
    final tasks = taskProvider.filteredTasks;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Toolbar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 260,
                  child: SearchInput(
                    hintText: 'Search tasks by title, tags...',
                    value: taskProvider.searchQuery,
                    showShortcut: false,
                    onChanged: (val) => taskProvider.setSearchQuery(val),
                    onClear: () => taskProvider.setSearchQuery(''),
                  ),
                ),
                const SizedBox(width: 12),

                // Project Selector
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceAlt
                        : AppColors.lightSurfaceAlt,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: taskProvider.projectFilter,
                      hint: const Text('All Projects',
                          style: TextStyle(fontSize: 12)),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Projects',
                              style: TextStyle(fontSize: 12)),
                        ),
                        ...projectProvider.projects.map((p) {
                          return DropdownMenuItem<String?>(
                            value: p.id,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: p.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(p.name,
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) => taskProvider.setProjectFilter(val),
                    ),
                  ),
                ),

                const Spacer(),
                Text(
                  '${tasks.length} tasks',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                  ),
                ),
                const SizedBox(width: 12),
                CustomButton(
                  label: 'Add Task',
                  icon: Icons.add_rounded,
                  isDense: true,
                  onPressed: () => TaskDialog.show(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Table Content
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: tasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.table_rows_rounded,
                            size: 40,
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No tasks match your filters',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      child: DataTable(
                        headingRowHeight: 44,
                        dataRowMinHeight: 52,
                        dataRowMaxHeight: 56,
                        horizontalMargin: 16,
                        columnSpacing: 20,
                        columns: const [
                          DataColumn(label: Text('TASK TITLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('PROJECT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('PRIORITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('DUE DATE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('SUBTASKS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('SPENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                          DataColumn(label: Text('ACTIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                        ],
                        rows: tasks.map((task) {
                          final project = projectProvider.getProjectById(task.projectId);
                          final isOverdue = task.isOverdue;

                          return DataRow(
                            cells: [
                              // Title & Checkbox
                              DataCell(
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 220),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: task.status == TaskStatus.done,
                                        onChanged: (val) {
                                          taskProvider.updateTaskStatus(
                                            task.id,
                                            val == true ? TaskStatus.done : TaskStatus.todo,
                                          );
                                        },
                                      ),
                                      Expanded(
                                        child: Text(
                                          task.title,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            decoration: task.status == TaskStatus.done
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: task.status == TaskStatus.done
                                                ? (isDark
                                                    ? AppColors.darkTextMuted
                                                    : AppColors.lightTextMuted)
                                                : (isDark
                                                    ? AppColors.darkTextPrimary
                                                    : AppColors.lightTextPrimary),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                onTap: () => TaskDialog.show(context, existingTask: task),
                              ),

                              // Project
                              DataCell(
                                project != null
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ProjectDot(color: project.color, size: 8),
                                          const SizedBox(width: 6),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(maxWidth: 120),
                                            child: Text(
                                              project.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isDark
                                                    ? AppColors.darkTextSecondary
                                                    : AppColors.lightTextSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : const Text('-', style: TextStyle(fontSize: 12)),
                              ),

                              // Status Dropdown
                              DataCell(
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<TaskStatus>(
                                    value: task.status,
                                    isDense: true,
                                    items: TaskStatus.values.map((s) {
                                      return DropdownMenuItem(
                                        value: s,
                                        child: StatusBadge(status: s),
                                      );
                                    }).toList(),
                                    onChanged: (newStatus) {
                                      if (newStatus != null) {
                                        taskProvider.updateTaskStatus(task.id, newStatus);
                                      }
                                    },
                                  ),
                                ),
                              ),

                              // Priority
                              DataCell(
                                PriorityBadge(priority: task.priority, isCompact: false),
                              ),

                              // Due Date
                              DataCell(
                                task.dueDate != null
                                    ? Text(
                                        DateFormat('MMM dd, yyyy').format(task.dueDate!),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isOverdue ? FontWeight.w700 : FontWeight.normal,
                                          color: isOverdue
                                              ? AppColors.danger
                                              : (isDark
                                                  ? AppColors.darkTextSecondary
                                                  : AppColors.lightTextSecondary),
                                        ),
                                      )
                                    : const Text('-', style: TextStyle(fontSize: 12)),
                              ),

                              // Subtasks
                              DataCell(
                                task.checklist.isNotEmpty
                                    ? Text(
                                        '${task.checklist.where((i) => i.isCompleted).length}/${task.checklist.length}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.lightTextSecondary,
                                        ),
                                      )
                                    : const Text('-', style: TextStyle(fontSize: 12)),
                              ),

                              // Spent Time
                              DataCell(
                                Text(
                                  task.spentMinutes > 0
                                      ? '${(task.spentMinutes / 60).toStringAsFixed(1)}h'
                                      : '-',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ),

                              // Actions
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.timer_outlined, size: 16),
                                      tooltip: 'Focus Pomodoro',
                                      color: AppColors.primary,
                                      onPressed: () {
                                        pomodoroProvider.setActiveTask(task.id, task.title);
                                        pomodoroProvider.startTimer();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Started Pomodoro session for "${task.title}"'),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 16),
                                      tooltip: 'Edit',
                                      onPressed: () => TaskDialog.show(context, existingTask: task),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                      color: AppColors.danger,
                                      tooltip: 'Delete',
                                      onPressed: () => taskProvider.deleteTask(task.id),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
