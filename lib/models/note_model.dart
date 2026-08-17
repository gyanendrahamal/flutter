import 'package:flutter/material.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String? projectId;
  final bool isPinned;
  final int colorValue;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.projectId,
    this.isPinned = false,
    this.colorValue = 0xFFFFFFFF,
    this.tags = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'projectId': projectId,
        'isPinned': isPinned,
        'colorValue': colorValue,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String? ?? '',
        projectId: json['projectId'] as String?,
        isPinned: json['isPinned'] as bool? ?? false,
        colorValue: json['colorValue'] as int? ?? 0xFFFFFFFF,
        tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
            [],
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
            : DateTime.now(),
      );

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? projectId,
    bool? isPinned,
    int? colorValue,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      projectId: projectId ?? this.projectId,
      isPinned: isPinned ?? this.isPinned,
      colorValue: colorValue ?? this.colorValue,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
