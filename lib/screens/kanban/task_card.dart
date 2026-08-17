import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/custom_badge.dart';
import '../../widgets/dialogs/task_dialog.dart';

class TaskCard extends StatefulWidget {
  final TaskModel task;
  final VoidCallback? onTap;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectProvider = context.watch<ProjectProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final pomodoroProvider = context.watch<PomodoroProvider>();
    final project = projectProvider.getProjectById(widget.task.projectId);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isHovered
                ? AppColors.primaryLight.withAlpha(120)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: _isHovered ? 1.2 : 1.0,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 50 : 15),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: InkWell(
          onTap: widget.onTap ?? () => TaskDialog.show(context, existingTask: widget.task),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Meta (Priority + Project + Context Menu)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        PriorityBadge(priority: widget.task.priority, isCompact: true),
                        if (project != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: project.color.withAlpha(25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ProjectDot(color: project.color, size: 6),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 100),
                                  child: Text(
                                    project.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: project.color,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),

                    // Quick Actions Context Menu
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        size: 16,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 16),
                              SizedBox(width: 8),
                              Text('Edit Task'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'focus',
                          child: Row(
                            children: [
                              Icon(Icons.timer_outlined, size: 16, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text('Start Pomodoro Focus'),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
                        ...TaskStatus.values
                            .where((s) => s != widget.task.status)
                            .map((s) => PopupMenuItem(
                                  value: 'move_${s.name}',
                                  child: Row(
                                    children: [
                                      Icon(s.icon, size: 16, color: s.color),
                                      const SizedBox(width: 8),
                                      Text('Move to ${s.label}'),
                                    ],
                                  ),
                                )),
                        const PopupMenuDivider(),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded,
                                  size: 16, color: AppColors.danger),
                              SizedBox(width: 8),
                              Text('Delete Task',
                                  style: TextStyle(color: AppColors.danger)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (val) {
                        if (val == 'edit') {
                          TaskDialog.show(context, existingTask: widget.task);
                        } else if (val == 'focus') {
                          pomodoroProvider.setActiveTask(
                            widget.task.id,
                            widget.task.title,
                          );
                          pomodoroProvider.startTimer();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Started focus session for "${widget.task.title}"'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        } else if (val.startsWith('move_')) {
                          final statusName = val.replaceFirst('move_', '');
                          final newStatus = TaskStatus.values
                              .firstWhere((s) => s.name == statusName);
                          taskProvider.updateTaskStatus(
                              widget.task.id, newStatus);
                        } else if (val == 'delete') {
                          taskProvider.deleteTask(widget.task.id);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  widget.task.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    height: 1.3,
                  ),
                ),

                // Description (if any)
                if (widget.task.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    widget.task.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                      height: 1.3,
                    ),
                  ),
                ],

                // Checklist Progress Bar
                if (widget.task.checklist.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.check_box_outlined,
                        size: 13,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.task.checklist.where((i) => i.isCompleted).length}/${widget.task.checklist.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: widget.task.checklistProgress,
                            minHeight: 4,
                            backgroundColor: isDark
                                ? AppColors.darkSurfaceAlt
                                : AppColors.lightSurfaceAlt,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              widget.task.checklistProgress == 1.0
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // Tags
                if (widget.task.tags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: widget.task.tags
                        .take(3)
                        .map((t) => TagBadge(label: t))
                        .toList(),
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),

                // Bottom Meta (Due Date + Spent Hours)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Due Date
                    if (widget.task.dueDate != null)
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: widget.task.isOverdue
                                ? AppColors.danger
                                : (isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat('MMM d').format(widget.task.dueDate!),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: widget.task.isOverdue
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: widget.task.isOverdue
                                  ? AppColors.danger
                                  : (isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted),
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox(),

                    // Spent Time
                    if (widget.task.spentMinutes > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${(widget.task.spentMinutes / 60).toStringAsFixed(1)}h',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
