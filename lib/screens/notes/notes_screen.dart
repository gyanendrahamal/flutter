import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/note_model.dart';
import '../../providers/notes_provider.dart';
import '../../providers/project_provider.dart';
import '../../widgets/common/custom_badge.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/search_input.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  void _showNoteDialog(BuildContext context, {NoteModel? existingNote}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => _NoteEditorDialog(existingNote: existingNote),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notesProvider = context.watch<NotesProvider>();
    final projectProvider = context.watch<ProjectProvider>();

    final pinnedNotes = notesProvider.pinnedNotes;
    final otherNotes = notesProvider.otherNotes;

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
                SizedBox(
                  width: 260,
                  child: SearchInput(
                    hintText: 'Search notes by keyword or tag...',
                    value: notesProvider.searchQuery,
                    showShortcut: false,
                    onChanged: (val) => notesProvider.setSearchQuery(val),
                    onClear: () => notesProvider.setSearchQuery(''),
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
                      value: notesProvider.projectFilter,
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
                      onChanged: (val) => notesProvider.setProjectFilter(val),
                    ),
                  ),
                ),

                const Spacer(),
                CustomButton(
                  label: 'New Note',
                  icon: Icons.add_rounded,
                  isDense: true,
                  onPressed: () => _showNoteDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Notes List
          Expanded(
            child: (pinnedNotes.isEmpty && otherNotes.isEmpty)
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.note_alt_outlined,
                          size: 40,
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No notes found',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Pinned Notes
                        if (pinnedNotes.isNotEmpty) ...[
                          Row(
                            children: [
                              const Icon(Icons.push_pin_rounded,
                                  size: 16, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Text(
                                'PINNED NOTES',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildNotesGrid(context, pinnedNotes, isDark),
                          const SizedBox(height: 24),
                        ],

                        // Other Notes
                        if (otherNotes.isNotEmpty) ...[
                          if (pinnedNotes.isNotEmpty)
                            Text(
                              'ALL NOTES',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: isDark
                                    ? AppColors.darkTextMuted
                                    : AppColors.lightTextMuted,
                              ),
                            ),
                          if (pinnedNotes.isNotEmpty) const SizedBox(height: 12),
                          _buildNotesGrid(context, otherNotes, isDark),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesGrid(
      BuildContext context, List<NoteModel> notes, bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1100
            ? 3
            : (constraints.maxWidth > 700 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
          ),
          itemCount: notes.length,
          itemBuilder: (ctx, index) {
            final note = notes[index];
            return _NoteCard(
              note: note,
              onTap: () => _showNoteDialog(context, existingNote: note),
            );
          },
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onTap;

  const _NoteCard({required this.note, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notesProvider = context.read<NotesProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final project = note.projectId != null
        ? projectProvider.getProjectById(note.projectId!)
        : null;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Color(note.colorValue),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      note.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 16,
                      color: note.isPinned
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: note.isPinned ? 'Unpin Note' : 'Pin Note',
                    onPressed: () => notesProvider.togglePin(note.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Content snippet
              Expanded(
                child: Text(
                  note.content,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ),

              const SizedBox(height: 8),
              // Footer meta (Tags, Project, Date)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (project != null)
                    Row(
                      children: [
                        ProjectDot(color: project.color, size: 6),
                        const SizedBox(width: 4),
                        Text(
                          project.name,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.darkTextMuted
                                : AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    )
                  else
                    const SizedBox(),
                  Text(
                    DateFormat('MMM d').format(note.updatedAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteEditorDialog extends StatefulWidget {
  final NoteModel? existingNote;

  const _NoteEditorDialog({this.existingNote});

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _tagsController;
  String? _projectId;
  late int _colorValue;
  late bool _isPinned;

  final List<int> _noteColorOptions = [
    0xFFFFFFFF, // Pure White
    0xFFEEF2FF, // Indigo Tint
    0xFFFEF3C7, // Amber Tint
    0xFFECFDF5, // Emerald Tint
    0xFFFCE7F3, // Pink Tint
    0xFFE0F2FE, // Sky Tint
  ];

  @override
  void initState() {
    super.initState();
    final n = widget.existingNote;
    _titleController = TextEditingController(text: n?.title ?? '');
    _contentController = TextEditingController(text: n?.content ?? '');
    _tagsController = TextEditingController(text: n?.tags.join(', ') ?? '');
    _projectId = n?.projectId;
    _colorValue = n?.colorValue ?? 0xFFFFFFFF;
    _isPinned = n?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final notesProvider = context.read<NotesProvider>();
    final tags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (widget.existingNote != null) {
      final updated = widget.existingNote!.copyWith(
        title: title,
        content: _contentController.text.trim(),
        projectId: _projectId,
        isPinned: _isPinned,
        colorValue: _colorValue,
        tags: tags,
      );
      notesProvider.updateNote(updated);
    } else {
      notesProvider.addNote(
        title: title,
        content: _contentController.text.trim(),
        projectId: _projectId,
        isPinned: _isPinned,
        colorValue: _colorValue,
        tags: tags,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final projectProvider = context.watch<ProjectProvider>();
    final isEdit = widget.existingNote != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 580,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEdit ? 'Edit Note' : 'Create Note',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        _isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        color: _isPinned ? AppColors.primary : null,
                      ),
                      onPressed: () => setState(() => _isPinned = !_isPinned),
                    ),
                    if (isEdit)
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: AppColors.danger),
                        onPressed: () {
                          context
                              .read<NotesProvider>()
                              .deleteNote(widget.existingNote!.id);
                          Navigator.of(context).pop();
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),

            // Note Title
            TextField(
              controller: _titleController,
              autofocus: !isEdit,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                hintText: 'Note Title...',
              ),
            ),
            const SizedBox(height: 14),

            // Project Selector & Note Color
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    initialValue: _projectId,
                    hint: const Text('Link to Project (Optional)'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('No Project'),
                      ),
                      ...projectProvider.projects.map((p) {
                        return DropdownMenuItem<String?>(
                          value: p.id,
                          child: Row(
                            children: [
                              ProjectDot(color: p.color, size: 8),
                              const SizedBox(width: 8),
                              Text(p.name),
                            ],
                          ),
                        );
                      }),
                    ],
                    onChanged: (v) => setState(() => _projectId = v),
                    decoration: const InputDecoration(),
                  ),
                ),
                const SizedBox(width: 14),
                // Color Picker Row
                Wrap(
                  spacing: 6,
                  children: _noteColorOptions.map((c) {
                    final isSelected = _colorValue == c;
                    return InkWell(
                      onTap: () => setState(() => _colorValue = c),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.lightBorder,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Note Content
            TextField(
              controller: _contentController,
              maxLines: 7,
              decoration: const InputDecoration(
                hintText: 'Write your notes, project specs, ideas...',
              ),
            ),
            const SizedBox(height: 14),

            // Tags
            TextField(
              controller: _tagsController,
              decoration: const InputDecoration(
                hintText: 'Tags (e.g. specs, sprint, meeting)',
              ),
            ),
            const SizedBox(height: 20),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButton(
                  label: 'Cancel',
                  variant: CustomButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 10),
                CustomButton(
                  label: isEdit ? 'Save Changes' : 'Create Note',
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
