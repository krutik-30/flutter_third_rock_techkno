import 'dart:convert';
import 'package:equatable/equatable.dart';

enum TaskStatus { pending, completed }

class TaskModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    this.status = TaskStatus.pending,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isCompleted => status == TaskStatus.completed;

  // ── JSON serialization for shared_preferences ──────────────
  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id:          json['id'] as String,
        title:       json['title'] as String,
        description: json['description'] as String? ?? '',
        status:      json['status'] == 'completed'
                       ? TaskStatus.completed
                       : TaskStatus.pending,
        dueDate:     json['dueDate'] != null
                       ? DateTime.parse(json['dueDate'] as String)
                       : null,
        createdAt:   DateTime.parse(json['createdAt'] as String),
        updatedAt:   DateTime.parse(json['updatedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id':          id,
        'title':       title,
        'description': description,
        'status':      status.name,
        'dueDate':     dueDate?.toIso8601String(),
        'createdAt':   createdAt.toIso8601String(),
        'updatedAt':   updatedAt.toIso8601String(),
      };

  // Encode/decode from shared_preferences string
  String toJsonString() => jsonEncode(toJson());

  factory TaskModel.fromJsonString(String str) =>
      TaskModel.fromJson(jsonDecode(str) as Map<String, dynamic>);

  TaskModel copyWith({
    String?     id,
    String?     title,
    String?     description,
    TaskStatus? status,
    DateTime?   dueDate,
    DateTime?   createdAt,
    DateTime?   updatedAt,
  }) =>
      TaskModel(
        id:          id          ?? this.id,
        title:       title       ?? this.title,
        description: description ?? this.description,
        status:      status      ?? this.status,
        dueDate:     dueDate     ?? this.dueDate,
        createdAt:   createdAt   ?? this.createdAt,
        updatedAt:   updatedAt   ?? this.updatedAt,
      );

  @override
  List<Object?> get props =>
      [id, title, description, status, dueDate, createdAt, updatedAt];
}
