import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../models/project_model.dart';
import '../models/note_model.dart';
import '../models/pomodoro_model.dart';

class WorkspaceData {
  final List<ProjectModel> projects;
  final List<TaskModel> tasks;
  final List<NoteModel> notes;
  final List<PomodoroSession> pomodoroSessions;
  final PomodoroSettings pomodoroSettings;

  WorkspaceData({
    required this.projects,
    required this.tasks,
    required this.notes,
    required this.pomodoroSessions,
    required this.pomodoroSettings,
  });

  Map<String, dynamic> toJson() => {
        'projects': projects.map((p) => p.toJson()).toList(),
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'notes': notes.map((n) => n.toJson()).toList(),
        'pomodoroSessions': pomodoroSessions.map((s) => s.toJson()).toList(),
        'pomodoroSettings': pomodoroSettings.toJson(),
      };

  factory WorkspaceData.fromJson(Map<String, dynamic> json) {
    return WorkspaceData(
      projects: (json['projects'] as List<dynamic>?)
              ?.map((e) => ProjectModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      tasks: (json['tasks'] as List<dynamic>?)
              ?.map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      notes: (json['notes'] as List<dynamic>?)
              ?.map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pomodoroSessions: (json['pomodoroSessions'] as List<dynamic>?)
              ?.map((e) => PomodoroSession.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      pomodoroSettings: json['pomodoroSettings'] != null
          ? PomodoroSettings.fromJson(
              json['pomodoroSettings'] as Map<String, dynamic>)
          : const PomodoroSettings(),
    );
  }
}

class StorageService {
  static const String _fileName = 'taskflow_workspace.json';
  static final Uuid _uuid = const Uuid();

  static Future<File?> _getLocalFile() async {
    if (kIsWeb) return null;
    try {
      final dir = Directory.current;
      return File('${dir.path}/$_fileName');
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveWorkspace(WorkspaceData data) async {
    try {
      final file = await _getLocalFile();
      if (file != null) {
        final jsonStr = jsonEncode(data.toJson());
        await file.writeAsString(jsonStr);
      }
    } catch (e) {
      debugPrint('Error saving workspace data: $e');
    }
  }

  static Future<WorkspaceData> loadWorkspace() async {
    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final jsonStr = await file.readAsString();
        final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;
        return WorkspaceData.fromJson(jsonMap);
      }
    } catch (e) {
      debugPrint('Error loading workspace data, using seed data: $e');
    }
    return getSeedData();
  }

  static WorkspaceData getSeedData() {
    final now = DateTime.now();

    // Seed Projects
    final p1Id = _uuid.v4();
    final p2Id = _uuid.v4();
    final p3Id = _uuid.v4();

    final projects = [
      ProjectModel(
        id: p1Id,
        name: 'Desktop Client v2.0',
        description: 'Next-generation desktop application with modern UX and real-time syncing.',
        colorValue: 0xFF4F46E5, // Indigo
        iconName: 'devices_rounded',
        deadline: now.add(const Duration(days: 21)),
        memberCount: 5,
      ),
      ProjectModel(
        id: p2Id,
        name: 'Brand Redesign & Marketing',
        description: 'New visual identity, landing pages, and interactive product demo.',
        colorValue: 0xFF0EA5E9, // Sky Blue
        iconName: 'palette_rounded',
        deadline: now.add(const Duration(days: 14)),
        memberCount: 3,
      ),
      ProjectModel(
        id: p3Id,
        name: 'Cloud Infrastructure & API',
        description: 'Scalable microservices, automated CI/CD pipeline, and database optimization.',
        colorValue: 0xFF10B981, // Emerald
        iconName: 'cloud_queue_rounded',
        deadline: now.add(const Duration(days: 35)),
        memberCount: 4,
      ),
    ];

    // Seed Tasks
    final tasks = [
      // To Do
      TaskModel(
        id: _uuid.v4(),
        title: 'Design Dark Mode Design Tokens',
        description: 'Define semantic color palette, contrast ratios, and elevated card surfaces for OLED and LCD screens.',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        projectId: p1Id,
        dueDate: now.add(const Duration(days: 3)),
        tags: ['Design', 'UI/UX', 'Tokens'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Audit light theme contrast', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Build dark palette swatches', isCompleted: false),
          ChecklistItem(id: _uuid.v4(), title: 'Test on high-DPI displays', isCompleted: false),
        ],
        estimatedMinutes: 90,
        spentMinutes: 0,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Set up Automated Release Pipelines',
        description: 'Configure GitHub Actions for automated Windows MSIX build packaging and release artifact generation.',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        projectId: p3Id,
        dueDate: now.add(const Duration(days: 5)),
        tags: ['DevOps', 'CI/CD'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Write workflow YAML file', isCompleted: false),
          ChecklistItem(id: _uuid.v4(), title: 'Configure signing certs', isCompleted: false),
        ],
        estimatedMinutes: 120,
        spentMinutes: 0,
      ),

      // In Progress
      TaskModel(
        id: _uuid.v4(),
        title: 'Implement Interactive Kanban Drag & Drop',
        description: 'Allow fluid task column reordering, smooth drop animations, and state persistence.',
        status: TaskStatus.inProgress,
        priority: TaskPriority.urgent,
        projectId: p1Id,
        dueDate: now.add(const Duration(days: 1)),
        tags: ['Frontend', 'Kanban', 'Feature'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Implement Column drag target', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Add hover ghost preview', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Persist new order to state', isCompleted: false),
        ],
        estimatedMinutes: 180,
        spentMinutes: 95,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Design Hero 3D Illustrations',
        description: 'Render high-resolution isometric assets for the new product landing hero section.',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        projectId: p2Id,
        dueDate: now.add(const Duration(days: 2)),
        tags: ['Design', '3D', 'Marketing'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Initial Blender composition', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Lighting & material shaders', isCompleted: false),
        ],
        estimatedMinutes: 150,
        spentMinutes: 60,
      ),

      // Review
      TaskModel(
        id: _uuid.v4(),
        title: 'Database Schema Optimization & Indexing',
        description: 'Optimize complex join queries and create composite indexes for task search latency reduction.',
        status: TaskStatus.review,
        priority: TaskPriority.high,
        projectId: p3Id,
        dueDate: now.add(const Duration(days: 2)),
        tags: ['Backend', 'Database', 'Performance'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Benchmark query latency', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Apply composite indexes', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Verify migration scripts', isCompleted: true),
        ],
        estimatedMinutes: 120,
        spentMinutes: 110,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'User Onboarding Flow Copy & Assets',
        description: 'Finalize copy for the 4-step onboarding wizard and quick start interactive tour.',
        status: TaskStatus.review,
        priority: TaskPriority.medium,
        projectId: p2Id,
        dueDate: now.subtract(const Duration(days: 1)), // Slight overdue for demo
        tags: ['Copywriting', 'Onboarding'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Draft value propositions', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Stakeholder signoff', isCompleted: false),
        ],
        estimatedMinutes: 60,
        spentMinutes: 45,
      ),

      // Done
      TaskModel(
        id: _uuid.v4(),
        title: 'Project Architecture & State Management Setup',
        description: 'Set up Provider architecture, data models, and local persistence layer.',
        status: TaskStatus.done,
        priority: TaskPriority.urgent,
        projectId: p1Id,
        dueDate: now.subtract(const Duration(days: 2)),
        completedAt: now.subtract(const Duration(days: 1)),
        tags: ['Architecture', 'Core'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Define data models', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Wire up reactive providers', isCompleted: true),
        ],
        estimatedMinutes: 180,
        spentMinutes: 160,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Brand Typography & Color System Guidelines',
        description: 'Finalize brand font weights, modular scale, and export brand guideline documentation.',
        status: TaskStatus.done,
        priority: TaskPriority.low,
        projectId: p2Id,
        dueDate: now.subtract(const Duration(days: 4)),
        completedAt: now.subtract(const Duration(days: 3)),
        tags: ['Brand', 'Design'],
        checklist: [
          ChecklistItem(id: _uuid.v4(), title: 'Font licensing verification', isCompleted: true),
          ChecklistItem(id: _uuid.v4(), title: 'Export Figma styles', isCompleted: true),
        ],
        estimatedMinutes: 90,
        spentMinutes: 75,
      ),
    ];

    // Seed Notes
    final notes = [
      NoteModel(
        id: _uuid.v4(),
        title: 'v2.0 Product Architecture Notes',
        content:
            'Key Focus Areas:\n• Sub-millisecond local latency with local-first persistence\n• Fluid 60fps animations on desktop\n• Native shortcuts (Ctrl+K, Ctrl+N)\n• Built-in Pomodoro telemetry for productivity tracking',
        projectId: p1Id,
        isPinned: true,
        colorValue: 0xFFEEF2FF,
        tags: ['Architecture', 'Vision', 'Specs'],
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      NoteModel(
        id: _uuid.v4(),
        title: 'Sprint Planning & Release Targets',
        content:
            'Sprint 14 Priorities:\n1. Finish Kanban interaction polish\n2. Complete dark mode palette testing\n3. Prepare demo video for stakeholders\n\nRelease Date: End of month.',
        projectId: p2Id,
        isPinned: true,
        colorValue: 0xFFFEF3C7,
        tags: ['Planning', 'Sprint'],
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      NoteModel(
        id: _uuid.v4(),
        title: 'API Rate Limiting & Caching Strategy',
        content:
            'Implement token bucket algorithm for public endpoints. Redis cache TTL: 300s for project metadata, 60s for task lists.',
        projectId: p3Id,
        isPinned: false,
        colorValue: 0xFFECFDF5,
        tags: ['Backend', 'API'],
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
    ];

    // Seed Pomodoro Sessions
    final pomodoroSessions = [
      PomodoroSession(
        id: _uuid.v4(),
        taskTitle: 'Project Architecture Setup',
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(hours: 6)),
      ),
      PomodoroSession(
        id: _uuid.v4(),
        taskTitle: 'Implement Interactive Kanban Drag & Drop',
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(hours: 3)),
      ),
      PomodoroSession(
        id: _uuid.v4(),
        taskTitle: 'Implement Interactive Kanban Drag & Drop',
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(hours: 1)),
      ),
    ];

    return WorkspaceData(
      projects: projects,
      tasks: tasks,
      notes: notes,
      pomodoroSessions: pomodoroSessions,
      pomodoroSettings: const PomodoroSettings(),
    );
  }
}
