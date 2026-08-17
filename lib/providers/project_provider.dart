import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/project_model.dart';

class ProjectProvider extends ChangeNotifier {
  List<ProjectModel> _projects = [];
  String? _selectedProjectId; // null means 'All Projects'
  final Uuid _uuid = const Uuid();

  List<ProjectModel> get projects => _projects;
  String? get selectedProjectId => _selectedProjectId;

  ProjectModel? get selectedProject {
    if (_selectedProjectId == null) return null;
    return getProjectById(_selectedProjectId!);
  }

  void initialize(List<ProjectModel> initialProjects) {
    _projects = List.from(initialProjects);
    notifyListeners();
  }

  ProjectModel? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void selectProject(String? projectId) {
    _selectedProjectId = projectId;
    notifyListeners();
  }

  void addProject({
    required String name,
    String description = '',
    required int colorValue,
    String iconName = 'folder',
    DateTime? deadline,
    int memberCount = 1,
  }) {
    final newProject = ProjectModel(
      id: _uuid.v4(),
      name: name.trim(),
      description: description.trim(),
      colorValue: colorValue,
      iconName: iconName,
      deadline: deadline,
      memberCount: memberCount,
    );
    _projects.add(newProject);
    notifyListeners();
  }

  void updateProject(ProjectModel updatedProject) {
    final index = _projects.indexWhere((p) => p.id == updatedProject.id);
    if (index != -1) {
      _projects[index] = updatedProject;
      notifyListeners();
    }
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    if (_selectedProjectId == id) {
      _selectedProjectId = null;
    }
    notifyListeners();
  }
}
