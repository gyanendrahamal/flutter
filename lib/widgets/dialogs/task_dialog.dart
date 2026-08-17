import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../common/custom_badge.dart';
import '../common/custom_button.dart';

class TaskDialog extends StatefulWidget {
  final TaskModel? existingTask;
  final TaskStatus initialStatus;

  const TaskDialog({
    super.key,
    this.existingTask,
    this.initialStatus = TaskStatus.todo,
  });

  static Future<void> show(
    BuildContext context, {
    TaskModel? existingTask,
    TaskStatus initialStatus = TaskStatus.todo,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => TaskDialog(
        existingTask: existingTask,
        initialStatus: initialStatus,
      ),
    );
  }

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _tagsController;
  late TextEditingController _checklistInputController;

  late TaskStatus _status;
  late TaskPriority _priority;
  String? _projectId;
  DateTime? _dueDate;
  late List<ChecklistItem> _checklist;
  late int _estimatedMinutes;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descController = TextEditingController(text: task?.description ?? '');
    _tagsController =
        TextEditingController(text: task?.tags.join(', ') ?? '');
    _checklistInputController = TextEditingController();

    _status = task?.status ?? widget.initialStatus;
    _priority = task?.priority ?? TaskPriority.medium;
    _projectId = task?.projectId;
    _dueDate = task?.dueDate;
    _checklist = List.from(task?.checklist ?? []);
    _estimatedMinutes = task?.estimatedMinutes ?? 60;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _tagsController.dispose();
    _checklistInputController.dispose();
    super.dispose();
  }

  void _addChecklistItem() {
    final text = _checklistInputController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _checklist.add(
          ChecklistItem(
            id: const Uuid().v4(),
            title: text,
            isCompleted: false,
          ),
        );
        _checklistInputController.clear();
      });
    }
  }

  void _removeChecklistItem(String id) {
    setState(() {
      _checklist.removeWhere((item) => item.id == id);
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final projectProvider = context.read<ProjectProvider>();
    final defaultProjectId = projectProvider.projects.isNotEmpty
        ? projectProvider.projects.first.id
        : 'default';

    final effectiveProjectId = _projectId ?? defaultProjectId;

    final rawTags = _tagsController.text.trim();
    final tags = rawTags.isNotEmpty
        ? rawTags.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final taskProvider = context.read<TaskProvider>();

    if (widget.existingTask != null) {
      final updated = widget.existingTask!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        status: _status,
        priority: _priority,
        projectId: effectiveProjectId,
        dueDate: _dueDate,
        tags: tags,
        checklist: _checklist,
        estimatedMinutes: _estimatedMinutes,
      );
      taskProvider.updateTask(updated);
    } else {
      taskProvider.addTask(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        status: _status,
        priority: _priority,
        projectId: effectiveProjectId,
        dueDate: _dueDate,
        tags: tags,
        checklist: _checklist,
        estimatedMinutes: _estimatedMinutes,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectProvider = context.watch<ProjectProvider>();
    final projects = projectProvider.projects;

    if (_projectId == null && projects.isNotEmpty) {
      _projectId = projects.first.id;
    }

    final isEdit = widget.existingTask != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 620,
        constraints: const BoxConstraints(maxHeight: 740),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Task' : 'Create New Task',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Scrollable form body
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task Title
                      Text(
                        'Task Title',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _titleController,
                        autofocus: !isEdit,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Title is required' : null,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Implement user authentication flow',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Project & Status Row
                      Row(
                        children: [
                          // Project Dropdown
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Project',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _projectId,
                                  isExpanded: true,
                                  items: projects.map((p) {
                                    return DropdownMenuItem(
                                      value: p.id,
                                      child: Row(
                                        children: [
                                          ProjectDot(color: p.color, size: 10),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              p.name,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 13),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _projectId = val);
                                    }
                                  },
                                  decoration: const InputDecoration(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Status Dropdown
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Status',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<TaskStatus>(
                                  initialValue: _status,
                                  items: TaskStatus.values.map((s) {
                                    return DropdownMenuItem(
                                      value: s,
                                      child: Row(
                                        children: [
                                          Icon(s.icon, size: 16, color: s.color),
                                          const SizedBox(width: 8),
                                          Text(s.label, style: const TextStyle(fontSize: 13)),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _status = val);
                                    }
                                  },
                                  decoration: const InputDecoration(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Priority Selection Chips
                      Text(
                        'Priority',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: TaskPriority.values.map((p) {
                          final isSelected = _priority == p;
                          return ChoiceChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(p.icon, size: 14, color: isSelected ? Colors.white : p.color),
                                const SizedBox(width: 6),
                                Text(p.label),
                              ],
                            ),
                            selected: isSelected,
                            selectedColor: p.color,
                            backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: isSelected
                                    ? p.color
                                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                              ),
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _priority = p);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Due Date & Est Minutes Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Due Date',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                InkWell(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _dueDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2030),
                                    );
                                    if (picked != null) {
                                      setState(() => _dueDate = picked);
                                    }
                                  },
                                  child: Container(
                                    height: 46,
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkSurface
                                          : AppColors.lightSurface,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isDark
                                            ? AppColors.darkBorder
                                            : AppColors.lightBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _dueDate != null
                                              ? DateFormat('MMM dd, yyyy')
                                                  .format(_dueDate!)
                                              : 'Set due date',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: _dueDate != null
                                                ? (isDark
                                                    ? AppColors.darkTextPrimary
                                                    : AppColors.lightTextPrimary)
                                                : (isDark
                                                    ? AppColors.darkTextMuted
                                                    : AppColors.lightTextMuted),
                                          ),
                                        ),
                                        Icon(
                                          Icons.calendar_today_rounded,
                                          size: 16,
                                          color: isDark
                                              ? AppColors.darkTextMuted
                                              : AppColors.lightTextMuted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Estimated Minutes',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  initialValue: _estimatedMinutes.toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (v) {
                                    final parsed = int.tryParse(v);
                                    if (parsed != null && parsed > 0) {
                                      _estimatedMinutes = parsed;
                                    }
                                  },
                                  decoration: const InputDecoration(
                                    suffixText: 'mins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Add details, context, or acceptance criteria...',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tags
                      Text(
                        'Tags (comma separated)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _tagsController,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Design, Frontend, Priority',
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Subtasks / Checklist
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Checklist (${_checklist.where((i) => i.isCompleted).length}/${_checklist.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _checklistInputController,
                              onSubmitted: (_) => _addChecklistItem(),
                              decoration: const InputDecoration(
                                hintText: 'Add a subtask...',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CustomButton(
                            label: 'Add',
                            icon: Icons.add_rounded,
                            onPressed: _addChecklistItem,
                            variant: CustomButtonVariant.secondary,
                            isDense: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_checklist.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceAlt.withAlpha(80)
                                : AppColors.lightSurfaceAlt.withAlpha(120),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _checklist.length,
                            separatorBuilder: (context, index) => const Divider(height: 1),
                            itemBuilder: (ctx, index) {
                              final item = _checklist[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: item.isCompleted,
                                      onChanged: (val) {
                                        setState(() {
                                          _checklist[index] = item.copyWith(
                                            isCompleted: val ?? false,
                                          );
                                        });
                                      },
                                    ),
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          decoration: item.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: item.isCompleted
                                              ? (isDark
                                                  ? AppColors.darkTextMuted
                                                  : AppColors.lightTextMuted)
                                              : (isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.lightTextPrimary),
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded,
                                          size: 16),
                                      color: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted,
                                      onPressed: () =>
                                          _removeChecklistItem(item.id),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 24),
              // Footer Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButton(
                    label: 'Cancel',
                    variant: CustomButtonVariant.outline,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  CustomButton(
                    label: isEdit ? 'Save Changes' : 'Create Task',
                    icon: isEdit ? Icons.check_rounded : Icons.add_rounded,
                    onPressed: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
