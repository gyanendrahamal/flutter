import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/notes_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/dialogs/quick_search_dialog.dart';
import '../../widgets/dialogs/task_dialog.dart';
import '../../widgets/header/top_app_bar.dart';
import '../../widgets/sidebar/app_sidebar.dart';
import 'dashboard/dashboard_screen.dart';
import 'kanban/kanban_screen.dart';
import 'notes/notes_screen.dart';
import 'pomodoro/pomodoro_screen.dart';
import 'settings/settings_screen.dart';
import 'task_list/task_list_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedTabIndex = 0;
  bool _isSidebarCollapsed = false;

  final List<String> _tabTitles = [
    'Workspace Dashboard',
    'Kanban Board',
    'Task Table',
    'Focus Pomodoro Timer',
    'Notes & Documentation',
    'Settings & Preferences',
  ];

  final List<String> _tabSubtitles = [
    'Overview of active projects, velocity, and key milestones',
    'Drag and organize tasks across workflow columns',
    'Detailed tabular view of tasks with quick inline actions',
    'Deep work sessions linked to active tasks',
    'Quick thoughts, specifications, and sprint notes',
    'Customize workspace appearance, timer, and data',
  ];

  void _onTabSelected(int index) {
    setState(() => _selectedTabIndex = index);
    _persistState();
  }

  void _toggleSidebar() {
    setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
  }

  void _persistState() {
    final taskProvider = context.read<TaskProvider>();
    final projectProvider = context.read<ProjectProvider>();
    final notesProvider = context.read<NotesProvider>();
    final pomodoroProvider = context.read<PomodoroProvider>();

    final data = WorkspaceData(
      projects: projectProvider.projects,
      tasks: taskProvider.allTasks,
      notes: notesProvider.allNotes,
      pomodoroSessions: pomodoroProvider.sessions,
      pomodoroSettings: pomodoroProvider.settings,
    );
    StorageService.saveWorkspace(data);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () {
          QuickSearchDialog.show(context, onNavigateToTab: _onTabSelected);
        },
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () {
          TaskDialog.show(context);
        },
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () {
          _onTabSelected(0);
        },
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () {
          _onTabSelected(1);
        },
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () {
          _onTabSelected(2);
        },
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () {
          _onTabSelected(3);
        },
        const SingleActivator(LogicalKeyboardKey.digit5, control: true): () {
          _onTabSelected(4);
        },
        const SingleActivator(LogicalKeyboardKey.digit6, control: true): () {
          _onTabSelected(5);
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              // Left Navigation Sidebar
              AppSidebar(
                selectedIndex: _selectedTabIndex,
                onDestinationSelected: _onTabSelected,
                isCollapsed: _isSidebarCollapsed,
                onToggleCollapse: _toggleSidebar,
              ),

              // Main Content Area
              Expanded(
                child: Column(
                  children: [
                    // Top App Bar
                    TopAppBar(
                      title: _tabTitles[_selectedTabIndex],
                      subtitle: _tabSubtitles[_selectedTabIndex],
                      onNavigateToTab: _onTabSelected,
                    ),

                    // Active Tab Screen
                    Expanded(
                      child: IndexedStack(
                        index: _selectedTabIndex,
                        children: [
                          DashboardScreen(onNavigateToTab: _onTabSelected),
                          const KanbanScreen(),
                          const TaskListScreen(),
                          const PomodoroScreen(),
                          const NotesScreen(),
                          const SettingsScreen(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
