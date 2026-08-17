import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/main.dart';
import 'package:taskflow/models/pomodoro_model.dart';
import 'package:taskflow/models/task_model.dart';
import 'package:taskflow/providers/pomodoro_provider.dart';
import 'package:taskflow/providers/task_provider.dart';
import 'package:taskflow/services/storage_service.dart';

void main() {
  group('TaskModel and Checklist Tests', () {
    test('Checklist progress calculates correctly', () {
      final task = TaskModel(
        id: 't1',
        title: 'Test Task',
        projectId: 'p1',
        checklist: [
          ChecklistItem(id: 'c1', title: 'Sub 1', isCompleted: true),
          ChecklistItem(id: 'c2', title: 'Sub 2', isCompleted: false),
        ],
      );

      expect(task.checklistProgress, 0.5);
    });

    test('Overdue logic calculates accurately', () {
      final pastTask = TaskModel(
        id: 't2',
        title: 'Past Task',
        projectId: 'p1',
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
      );
      expect(pastTask.isOverdue, true);

      final completedPastTask = pastTask.copyWith(status: TaskStatus.done);
      expect(completedPastTask.isOverdue, false);
    });
  });

  group('TaskProvider Tests', () {
    test('Filter and status management', () {
      final provider = TaskProvider();
      provider.initialize([
        TaskModel(id: '1', title: 'Code Refactor', status: TaskStatus.todo, projectId: 'p1'),
        TaskModel(id: '2', title: 'Write Tests', status: TaskStatus.inProgress, projectId: 'p1'),
        TaskModel(id: '3', title: 'Deploy App', status: TaskStatus.done, projectId: 'p2'),
      ]);

      expect(provider.totalTaskCount, 3);
      expect(provider.completedTaskCount, 1);
      expect(provider.inProgressTaskCount, 1);
      expect(provider.todoTaskCount, 1);

      provider.updateTaskStatus('1', TaskStatus.done);
      expect(provider.completedTaskCount, 2);

      provider.setSearchQuery('Deploy');
      expect(provider.filteredTasks.length, 1);
      expect(provider.filteredTasks.first.title, 'Deploy App');
    });
  });

  group('PomodoroProvider Tests', () {
    test('Timer mode switches reset times', () {
      final pomodoro = PomodoroProvider();
      pomodoro.initialize(
        settings: const PomodoroSettings(
          focusMinutes: 25,
          shortBreakMinutes: 5,
          longBreakMinutes: 15,
        ),
      );

      expect(pomodoro.mode, PomodoroMode.focus);
      expect(pomodoro.remainingSeconds, 25 * 60);

      pomodoro.setMode(PomodoroMode.shortBreak);
      expect(pomodoro.remainingSeconds, 5 * 60);

      pomodoro.setMode(PomodoroMode.longBreak);
      expect(pomodoro.remainingSeconds, 15 * 60);
    });
  });

  group('TaskFlowApp Widget Smoke Test', () {
    testWidgets('App renders desktop layout with dashboard and title', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final seed = StorageService.getSeedData();
      await tester.pumpWidget(TaskFlowApp(initialData: seed));
      await tester.pumpAndSettle();

      expect(find.text('TaskFlow'), findsOneWidget);
      expect(find.text('Workspace Dashboard'), findsOneWidget);
    });
  });
}
