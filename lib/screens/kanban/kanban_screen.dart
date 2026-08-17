import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/task_model.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/search_input.dart';
import '../../widgets/dialogs/task_dialog.dart';
import 'kanban_column.dart';

class KanbanScreen extends StatelessWidget {
  const KanbanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskProvider = context.watch<TaskProvider>();
    final projectProvider = context.watch<ProjectProvider>();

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
                // Quick Search Bar
                SizedBox(
                  width: 240,
                  child: SearchInput(
                    hintText: 'Filter tasks...',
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
                const SizedBox(width: 12),

                // Priority Filter Chips
                Wrap(
                  spacing: 6,
                  children: TaskPriority.values.map((p) {
                    final isSelected = taskProvider.priorityFilter == p;
                    return FilterChip(
                      label: Text(p.label),
                      selected: isSelected,
                      onSelected: (selected) {
                        taskProvider.setPriorityFilter(selected ? p : null);
                      },
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                      ),
                      selectedColor: p.color,
                      backgroundColor: isDark
                          ? AppColors.darkSurfaceAlt
                          : AppColors.lightSurfaceAlt,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(
                          color: isSelected
                              ? p.color
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 0),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  }).toList(),
                ),

                const Spacer(),

                // Clear Filters button if any active
                if (taskProvider.searchQuery.isNotEmpty ||
                    taskProvider.priorityFilter != null ||
                    taskProvider.projectFilter != null) ...[
                  CustomButton(
                    label: 'Reset Filters',
                    variant: CustomButtonVariant.ghost,
                    isDense: true,
                    icon: Icons.clear_all_rounded,
                    onPressed: () => taskProvider.clearFilters(),
                  ),
                  const SizedBox(width: 8),
                ],

                // "+ Add Task" Button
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

          // Kanban Columns Row
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: TaskStatus.values.map((status) {
                  final tasksForStatus = taskProvider.getTasksByStatus(status);
                  return KanbanColumn(
                    status: status,
                    tasks: tasksForStatus,
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
