import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/notes_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../common/custom_badge.dart';
import 'task_dialog.dart';

class QuickSearchDialog extends StatefulWidget {
  final Function(int pageIndex)? onNavigateToTab;

  const QuickSearchDialog({super.key, this.onNavigateToTab});

  static Future<void> show(
    BuildContext context, {
    Function(int pageIndex)? onNavigateToTab,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => QuickSearchDialog(onNavigateToTab: onNavigateToTab),
    );
  }

  @override
  State<QuickSearchDialog> createState() => _QuickSearchDialogState();
}

class _QuickSearchDialogState extends State<QuickSearchDialog> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskProvider = context.watch<TaskProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final notesProvider = context.watch<NotesProvider>();

    final q = _query.toLowerCase();

    final matchedTasks = q.isEmpty
        ? taskProvider.allTasks.take(4).toList()
        : taskProvider.allTasks.where((t) {
            return t.title.toLowerCase().contains(q) ||
                t.description.toLowerCase().contains(q) ||
                t.tags.any((tag) => tag.toLowerCase().contains(q));
          }).take(6).toList();

    final matchedProjects = q.isEmpty
        ? projectProvider.projects.take(3).toList()
        : projectProvider.projects.where((p) {
            return p.name.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q);
          }).toList();

    final matchedNotes = q.isEmpty
        ? notesProvider.allNotes.take(3).toList()
        : notesProvider.allNotes.where((n) {
            return n.title.toLowerCase().contains(q) ||
                n.content.toLowerCase().contains(q);
          }).take(4).toList();

    return Dialog(
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.only(top: 80, left: 24, right: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 520),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Search Input Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 22,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      autofocus: true,
                      onChanged: (val) => setState(() => _query = val.trim()),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search tasks, projects, notes, or shortcuts...',
                        hintStyle: TextStyle(
                          fontSize: 15,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        fillColor: Colors.transparent,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceAlt
                          : AppColors.lightSurfaceAlt,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'ESC',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Results List
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // Tasks Section
                  if (matchedTasks.isNotEmpty) ...[
                    _buildSectionHeader('TASKS (${matchedTasks.length})', isDark),
                    ...matchedTasks.map((task) {
                      final project =
                          projectProvider.getProjectById(task.projectId);
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          task.status.icon,
                          size: 18,
                          color: task.status.color,
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        subtitle: Row(
                          children: [
                            if (project != null) ...[
                              ProjectDot(color: project.color, size: 6),
                              const SizedBox(width: 4),
                              Text(
                                project.name,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            PriorityBadge(priority: task.priority, isCompact: true),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            size: 12),
                        onTap: () {
                          Navigator.of(context).pop();
                          TaskDialog.show(context, existingTask: task);
                        },
                      );
                    }),
                  ],

                  // Projects Section
                  if (matchedProjects.isNotEmpty) ...[
                    _buildSectionHeader(
                        'PROJECTS (${matchedProjects.length})', isDark),
                    ...matchedProjects.map((project) {
                      return ListTile(
                        dense: true,
                        leading: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: project.color.withAlpha(30),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(Icons.folder_rounded,
                              size: 16, color: project.color),
                        ),
                        title: Text(
                          project.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          project.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                        ),
                        onTap: () {
                          projectProvider.selectProject(project.id);
                          Navigator.of(context).pop();
                          widget.onNavigateToTab?.call(1); // Kanban tab
                        },
                      );
                    }),
                  ],

                  // Notes Section
                  if (matchedNotes.isNotEmpty) ...[
                    _buildSectionHeader('NOTES (${matchedNotes.length})', isDark),
                    ...matchedNotes.map((note) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.note_alt_outlined, size: 18),
                        title: Text(
                          note.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        subtitle: Text(
                          note.content.replaceAll('\n', ' '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onNavigateToTab?.call(4); // Notes tab
                        },
                      );
                    }),
                  ],

                  if (matchedTasks.isEmpty &&
                      matchedProjects.isEmpty &&
                      matchedNotes.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.search_off_rounded,
                                size: 36,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted),
                            const SizedBox(height: 8),
                            Text(
                              'No matching items found',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
        ),
      ),
    );
  }
}
