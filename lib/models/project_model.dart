import 'package:flutter/material.dart';

class ProjectModel {
  final String id;
  final String name;
  final String description;
  final int colorValue;
  final String iconName;
  final DateTime? deadline;
  final int memberCount;
  final DateTime createdAt;

  ProjectModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.colorValue,
    this.iconName = 'folder',
    this.deadline,
    this.memberCount = 1,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorValue': colorValue,
        'iconName': iconName,
        'deadline': deadline?.toIso8601String(),
        'memberCount': memberCount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        colorValue: json['colorValue'] as int? ?? 0xFF4F46E5,
        iconName: json['iconName'] as String? ?? 'folder',
        deadline: json['deadline'] != null
            ? DateTime.tryParse(json['deadline'] as String)
            : null,
        memberCount: json['memberCount'] as int? ?? 1,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
            : DateTime.now(),
      );

  ProjectModel copyWith({
    String? id,
    String? name,
    String? description,
    int? colorValue,
    String? iconName,
    DateTime? deadline,
    int? memberCount,
    DateTime? createdAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      deadline: deadline ?? this.deadline,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
