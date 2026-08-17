import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/notes_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'providers/project_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_layout.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved workspace data or fallback to seed data
  final workspaceData = await StorageService.loadWorkspace();

  runApp(
    TaskFlowApp(initialData: workspaceData),
  );
}

class TaskFlowApp extends StatelessWidget {
  final WorkspaceData initialData;

  const TaskFlowApp({super.key, required this.initialData});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => ProjectProvider()..initialize(initialData.projects),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider()..initialize(initialData.tasks),
        ),
        ChangeNotifierProxyProvider<TaskProvider, PomodoroProvider>(
          create: (_) => PomodoroProvider()
            ..initialize(
              settings: initialData.pomodoroSettings,
              sessions: initialData.pomodoroSessions,
            ),
          update: (_, taskProv, pomodoroProv) {
            pomodoroProv?.taskProvider = taskProv;
            return pomodoroProv ??
                (PomodoroProvider()..taskProvider = taskProv);
          },
        ),
        ChangeNotifierProvider(
          create: (_) => NotesProvider()..initialize(initialData.notes),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'TaskFlow - Desktop Productivity Suite',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const MainLayout(),
          );
        },
      ),
    );
  }
}
