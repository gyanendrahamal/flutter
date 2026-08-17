import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';

class NotesProvider extends ChangeNotifier {
  List<NoteModel> _notes = [];
  String _searchQuery = '';
  String? _projectFilter;
  final Uuid _uuid = const Uuid();

  List<NoteModel> get allNotes => _notes;
  String get searchQuery => _searchQuery;
  String? get projectFilter => _projectFilter;

  void initialize(List<NoteModel> initialNotes) {
    _notes = List.from(initialNotes);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setProjectFilter(String? projectId) {
    _projectFilter = projectId;
    notifyListeners();
  }

  List<NoteModel> get filteredNotes {
    return _notes.where((note) {
      if (_projectFilter != null && note.projectId != _projectFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final matchTitle = note.title.toLowerCase().contains(_searchQuery);
        final matchContent = note.content.toLowerCase().contains(_searchQuery);
        final matchTags =
            note.tags.any((t) => t.toLowerCase().contains(_searchQuery));
        if (!matchTitle && !matchContent && !matchTags) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<NoteModel> get pinnedNotes =>
      filteredNotes.where((n) => n.isPinned).toList();

  List<NoteModel> get otherNotes =>
      filteredNotes.where((n) => !n.isPinned).toList();

  void addNote({
    required String title,
    required String content,
    String? projectId,
    bool isPinned = false,
    int colorValue = 0xFFFFFFFF,
    List<String> tags = const [],
  }) {
    final note = NoteModel(
      id: _uuid.v4(),
      title: title.trim(),
      content: content.trim(),
      projectId: projectId,
      isPinned: isPinned,
      colorValue: colorValue,
      tags: tags,
    );
    _notes.insert(0, note);
    notifyListeners();
  }

  void updateNote(NoteModel updatedNote) {
    final index = _notes.indexWhere((n) => n.id == updatedNote.id);
    if (index != -1) {
      _notes[index] = updatedNote.copyWith(updatedAt: DateTime.now());
      notifyListeners();
    }
  }

  void togglePin(String noteId) {
    final index = _notes.indexWhere((n) => n.id == noteId);
    if (index != -1) {
      final note = _notes[index];
      _notes[index] = note.copyWith(isPinned: !note.isPinned);
      notifyListeners();
    }
  }

  void deleteNote(String noteId) {
    _notes.removeWhere((n) => n.id == noteId);
    notifyListeners();
  }
}
