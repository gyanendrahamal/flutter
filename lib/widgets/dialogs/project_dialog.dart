import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/project_model.dart';
import '../../providers/project_provider.dart';
import '../common/custom_button.dart';

class ProjectDialog extends StatefulWidget {
  final ProjectModel? existingProject;

  const ProjectDialog({super.key, this.existingProject});

  static Future<void> show(BuildContext context, {ProjectModel? existingProject}) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => ProjectDialog(existingProject: existingProject),
    );
  }

  @override
  State<ProjectDialog> createState() => _ProjectDialogState();
}

class _ProjectDialogState extends State<ProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late int _selectedColor;
  DateTime? _deadline;
  int _memberCount = 1;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProject;
    _nameController = TextEditingController(text: p?.name ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _selectedColor = p?.colorValue ?? AppColors.projectColors.first.toARGB32();
    _deadline = p?.deadline;
    _memberCount = p?.memberCount ?? 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final projectProvider = context.read<ProjectProvider>();
    final isEdit = widget.existingProject != null;

    if (isEdit) {
      final updated = widget.existingProject!.copyWith(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        colorValue: _selectedColor,
        deadline: _deadline,
        memberCount: _memberCount,
      );
      projectProvider.updateProject(updated);
    } else {
      projectProvider.addProject(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        colorValue: _selectedColor,
        deadline: _deadline,
        memberCount: _memberCount,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.existingProject != null;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 520,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Project' : 'Create New Project',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Project Name
              Text(
                'Project Name',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                autofocus: !isEdit,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Project name is required' : null,
                decoration: const InputDecoration(
                  hintText: 'e.g. Mobile App Redesign',
                ),
              ),
              const SizedBox(height: 16),

              // Color Palette Selector
              Text(
                'Color Theme',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppColors.projectColors.map((color) {
                  final isSelected = _selectedColor == color.toARGB32();
                  return InkWell(
                    onTap: () => setState(() => _selectedColor = color.toARGB32()),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: isDark ? Colors.white : Colors.black87,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Deadline & Team Members
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Deadline',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _deadline ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setState(() => _deadline = picked);
                            }
                          },
                          child: Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSurface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _deadline != null
                                      ? DateFormat('MMM dd, yyyy').format(_deadline!)
                                      : 'No deadline',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _deadline != null
                                        ? (isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary)
                                        : (isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.lightTextMuted),
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Team Members',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          initialValue: _memberCount.toString(),
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final count = int.tryParse(v);
                            if (count != null && count > 0) {
                              _memberCount = count;
                            }
                          },
                          decoration: const InputDecoration(
                            suffixText: 'members',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                'Description',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Brief summary of project goals...',
                ),
              ),

              const Divider(height: 28),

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
                    label: isEdit ? 'Save Changes' : 'Create Project',
                    icon: isEdit ? Icons.check_rounded : Icons.add_rounded,
                    onPressed: _submit,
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
