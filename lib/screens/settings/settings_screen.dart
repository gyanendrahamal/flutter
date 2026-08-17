import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/pomodoro_model.dart';
import '../../providers/notes_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/common/custom_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _focusMinutes = 25;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;

  @override
  void initState() {
    super.initState();
    final settings = context.read<PomodoroProvider>().settings;
    _focusMinutes = settings.focusMinutes;
    _shortBreakMinutes = settings.shortBreakMinutes;
    _longBreakMinutes = settings.longBreakMinutes;
  }

  void _savePomodoroSettings() {
    final newSettings = PomodoroSettings(
      focusMinutes: _focusMinutes,
      shortBreakMinutes: _shortBreakMinutes,
      longBreakMinutes: _longBreakMinutes,
    );
    context.read<PomodoroProvider>().updateSettings(newSettings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pomodoro timer settings saved successfully!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _resetToDemoData() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset to Demo Data?'),
        content: const Text(
          'This will overwrite your current workspace with the rich demo dataset including sample projects, Kanban tasks, and notes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              final seed = StorageService.getSeedData();
              context.read<ProjectProvider>().initialize(seed.projects);
              context.read<TaskProvider>().initialize(seed.tasks);
              context.read<NotesProvider>().initialize(seed.notes);
              context.read<PomodoroProvider>().initialize(
                    settings: seed.pomodoroSettings,
                    sessions: seed.pomodoroSessions,
                  );
              StorageService.saveWorkspace(seed);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Workspace reset to demo dataset!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Reset Data', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Appearance & Theme
          _buildSectionHeader('Appearance & Theme', isDark),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme Mode',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        Text(
                          'Switch between clean minimalist light theme and sleek dark mode',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Row(
                            children: [
                              Icon(Icons.light_mode_rounded, size: 14),
                              SizedBox(width: 4),
                              Text('Light'),
                            ],
                          ),
                          selected: !themeProvider.isDarkMode,
                          onSelected: (val) {
                            if (val) themeProvider.setThemeMode(ThemeMode.light);
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Row(
                            children: [
                              Icon(Icons.dark_mode_rounded, size: 14),
                              SizedBox(width: 4),
                              Text('Dark'),
                            ],
                          ),
                          selected: themeProvider.isDarkMode,
                          onSelected: (val) {
                            if (val) themeProvider.setThemeMode(ThemeMode.dark);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 2: Pomodoro Timer Durations
          _buildSectionHeader('Focus Timer Preferences', isDark),
          const SizedBox(height: 12),
          Container(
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
                _buildNumberSetting(
                  'Focus Session Duration',
                  '$_focusMinutes minutes',
                  _focusMinutes,
                  10,
                  60,
                  (val) => setState(() => _focusMinutes = val),
                  isDark,
                ),
                const Divider(height: 24),
                _buildNumberSetting(
                  'Short Break Duration',
                  '$_shortBreakMinutes minutes',
                  _shortBreakMinutes,
                  1,
                  15,
                  (val) => setState(() => _shortBreakMinutes = val),
                  isDark,
                ),
                const Divider(height: 24),
                _buildNumberSetting(
                  'Long Break Duration',
                  '$_longBreakMinutes minutes',
                  _longBreakMinutes,
                  5,
                  30,
                  (val) => setState(() => _longBreakMinutes = val),
                  isDark,
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: CustomButton(
                    label: 'Save Timer Settings',
                    icon: Icons.check_rounded,
                    isDense: true,
                    onPressed: _savePomodoroSettings,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 3: Data Management
          _buildSectionHeader('Data & Storage', isDark),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Local-First Persistence',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        Text(
                          'All workspace data is safely stored in local JSON format',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                    CustomButton(
                      label: 'Reset Demo Data',
                      variant: CustomButtonVariant.danger,
                      icon: Icons.restore_rounded,
                      isDense: true,
                      onPressed: _resetToDemoData,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section 4: About TaskFlow
          _buildSectionHeader('About TaskFlow', isDark),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.flutter_dash_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TaskFlow Desktop Productivity Suite v2.0.0',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    Text(
                      'Built with Flutter 3.x & Dart • Native Windows x64 & Web',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
    );
  }

  Widget _buildNumberSetting(
    String title,
    String valueLabel,
    int currentValue,
    int min,
    int max,
    ValueChanged<int> onChanged,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            Text(
              valueLabel,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
              onPressed:
                  currentValue > min ? () => onChanged(currentValue - 1) : null,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceAlt
                    : AppColors.lightSurfaceAlt,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$currentValue',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              onPressed:
                  currentValue < max ? () => onChanged(currentValue + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}
