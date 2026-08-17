import 'package:fl_chart/fl_chart.dart';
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
import '../../widgets/common/stat_card.dart';
import '../../widgets/dialogs/task_dialog.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;

  const DashboardScreen({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskProvider = context.watch<TaskProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final pomodoroProvider = context.watch<PomodoroProvider>();

    final totalTasks = taskProvider.totalTaskCount;
    final completedTasks = taskProvider.completedTaskCount;
    final inProgressTasks = taskProvider.inProgressTaskCount;
    final overdueTasks = taskProvider.overdueTaskCount;
    final completionRate = taskProvider.completionRate;
    final todayFocusMinutes = pomodoroProvider.todayFocusMinutes;
    final focusHours = (todayFocusMinutes / 60).toStringAsFixed(1);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Metric KPI Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 1100
                  ? 4
                  : (constraints.maxWidth > 700 ? 2 : 1);
              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.8,
                children: [
                  StatCard(
                    title: 'Total Active Tasks',
                    value: totalTasks.toString(),
                    subtitle: '$inProgressTasks in progress, ${taskProvider.todoTaskCount} to do',
                    icon: Icons.checklist_rounded,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.primarySoft,
                    trendText: '+12% this wk',
                    isPositiveTrend: true,
                  ),
                  StatCard(
                    title: 'Completion Rate',
                    value: '${completionRate.toStringAsFixed(0)}%',
                    subtitle: '$completedTasks of $totalTasks completed',
                    icon: Icons.task_alt_rounded,
                    iconColor: AppColors.success,
                    iconBgColor: AppColors.successSoft,
                    trendText: '+5.4%',
                    isPositiveTrend: true,
                  ),
                  StatCard(
                    title: 'Focus Logged Today',
                    value: '${focusHours}h',
                    subtitle: '${pomodoroProvider.completedCycles} pomodoro cycles',
                    icon: Icons.timelapse_rounded,
                    iconColor: AppColors.secondary,
                    iconBgColor: AppColors.secondarySoft,
                    trendText: 'Goal: 3h',
                    isPositiveTrend: todayFocusMinutes >= 120,
                  ),
                  StatCard(
                    title: 'Overdue / Urgent',
                    value: overdueTasks.toString(),
                    subtitle: overdueTasks == 0 ? 'All caught up!' : 'Requires immediate action',
                    icon: Icons.warning_amber_rounded,
                    iconColor: AppColors.danger,
                    iconBgColor: AppColors.dangerSoft,
                    trendText: overdueTasks == 0 ? 'Optimal' : 'Action needed',
                    isPositiveTrend: overdueTasks == 0,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Section 2: Charts (Velocity Bar Chart & Project Donut Chart)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildWeeklyVelocityChart(context, isDark, taskProvider),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: _buildProjectDistributionChart(
                          context, isDark, taskProvider, projectProvider),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildWeeklyVelocityChart(context, isDark, taskProvider),
                    const SizedBox(height: 16),
                    _buildProjectDistributionChart(
                        context, isDark, taskProvider, projectProvider),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 24),

          // Section 3: High Priority Tasks & Quick Focus Launch
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildPriorityTasksCard(context, isDark, taskProvider, projectProvider),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: _buildFocusQuickCard(context, isDark, pomodoroProvider),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildPriorityTasksCard(context, isDark, taskProvider, projectProvider),
                    const SizedBox(height: 16),
                    _buildFocusQuickCard(context, isDark, pomodoroProvider),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyVelocityChart(
      BuildContext context, bool isDark, TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Task Velocity',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      'Tasks completed vs planned across days',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceAlt
                      : AppColors.lightSurfaceAlt,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'This Week',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 8,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) =>
                        isDark ? AppColors.darkSurfaceAlt : Colors.black87,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        final idx = value.toInt();
                        if (idx >= 0 && idx < days.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              days[idx],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (val, meta) {
                        return Text(
                          val.toInt().toString(),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2,
                  getDrawingHorizontalLine: (val) => FlLine(
                    color: isDark
                        ? AppColors.darkBorder.withAlpha(80)
                        : AppColors.lightBorder,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeBarGroup(0, 4, 3),
                  _makeBarGroup(1, 5, 4),
                  _makeBarGroup(2, 3, 3),
                  _makeBarGroup(3, 7, 6),
                  _makeBarGroup(4, 6, 5),
                  _makeBarGroup(5, 2, 2),
                  _makeBarGroup(6, 1, 1),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend(AppColors.primary, 'Planned Tasks', isDark),
              const SizedBox(width: 20),
              _buildLegend(AppColors.success, 'Completed', isDark),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double planned, double completed) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: planned,
          color: AppColors.primaryLight.withAlpha(120),
          width: 10,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
        BarChartRodData(
          toY: completed,
          color: AppColors.success,
          width: 10,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }

  Widget _buildProjectDistributionChart(
    BuildContext context,
    bool isDark,
    TaskProvider taskProvider,
    ProjectProvider projectProvider,
  ) {
    final projects = projectProvider.projects;

    final List<PieChartSectionData> sections = [];
    for (int i = 0; i < projects.length; i++) {
      final p = projects[i];
      final count =
          taskProvider.allTasks.where((t) => t.projectId == p.id).length;
      if (count > 0) {
        sections.add(
          PieChartSectionData(
            value: count.toDouble(),
            color: p.color,
            radius: 36,
            showTitle: false,
          ),
        );
      }
    }

    if (sections.isEmpty) {
      sections.add(
        PieChartSectionData(
          value: 1,
          color: AppColors.primary,
          radius: 36,
          showTitle: false,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Project Distribution',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          Text(
            'Active workload by project category',
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextMuted
                  : AppColors.lightTextMuted,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: sections,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: projects.map((p) {
              final count =
                  taskProvider.allTasks.where((t) => t.projectId == p.id).length;
              final percent = taskProvider.totalTaskCount > 0
                  ? ((count / taskProvider.totalTaskCount) * 100)
                      .toStringAsFixed(0)
                  : '0';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    ProjectDot(color: p.color, size: 8),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '$count tasks ($percent%)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityTasksCard(
    BuildContext context,
    bool isDark,
    TaskProvider taskProvider,
    ProjectProvider projectProvider,
  ) {
    final priorityTasks = taskProvider.highPriorityTasks.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.bolt_rounded,
                        color: AppColors.priorityHigh, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'High Priority Tasks',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CustomButton(
                label: 'View All',
                variant: CustomButtonVariant.ghost,
                isDense: true,
                onPressed: () => onNavigateToTab(1), // Kanban
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (priorityTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No urgent tasks pending! Great job 🎉',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: priorityTasks.length,
              separatorBuilder: (context, index) => const Divider(height: 12),
              itemBuilder: (ctx, index) {
                final task = priorityTasks[index];
                final project = projectProvider.getProjectById(task.projectId);

                return InkWell(
                  onTap: () => TaskDialog.show(context, existingTask: task),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  if (project != null) ...[
                                    ProjectDot(color: project.color, size: 6),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        project.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? AppColors.darkTextMuted
                                              : AppColors.lightTextMuted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  if (task.dueDate != null) ...[
                                    Icon(
                                      Icons.calendar_today_rounded,
                                      size: 11,
                                      color: task.isOverdue
                                          ? AppColors.danger
                                          : (isDark
                                              ? AppColors.darkTextMuted
                                              : AppColors.lightTextMuted),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      DateFormat('MMM d').format(task.dueDate!),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: task.isOverdue
                                            ? FontWeight.w700
                                            : FontWeight.normal,
                                        color: task.isOverdue
                                            ? AppColors.danger
                                            : (isDark
                                                ? AppColors.darkTextMuted
                                                : AppColors.lightTextMuted),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        PriorityBadge(priority: task.priority, isCompact: true),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildFocusQuickCard(
    BuildContext context,
    bool isDark,
    PomodoroProvider pomodoroProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E1B4B), const Color(0xFF312E81)]
              : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? const Color(0xFF4338CA).withAlpha(100)
              : const Color(0xFFC7D2FE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.timer_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Focus Pomodoro',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: pomodoroProvider.isRunning
                      ? AppColors.dangerSoft
                      : AppColors.successSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  pomodoroProvider.isRunning ? 'Active' : 'Ready',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: pomodoroProvider.isRunning
                        ? AppColors.danger
                        : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              pomodoroProvider.formattedTime,
              style: TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ),
          Center(
            child: Text(
              pomodoroProvider.mode.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              CustomButton(
                label: pomodoroProvider.isRunning ? 'Pause' : 'Start Focus',
                icon: pomodoroProvider.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                isDense: true,
                onPressed: () {
                  if (pomodoroProvider.isRunning) {
                    pomodoroProvider.pauseTimer();
                  } else {
                    pomodoroProvider.startTimer();
                  }
                },
              ),
              CustomButton(
                label: 'Open Timer',
                variant: CustomButtonVariant.outline,
                isDense: true,
                onPressed: () => onNavigateToTab(3), // Focus tab
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
