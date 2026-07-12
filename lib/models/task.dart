import 'package:flutter/material.dart';

enum Priority {
  high('High', Color(0xFFD4956A)),
  medium('Medium', Color(0xFF7C9A7E)),
  low('Low', Color(0xFFB8C4BB));

  final String label;
  final Color color;
  const Priority(this.label, this.color);
}

class Task {
  final String id;
  final String title;
  final String subject;
  final bool isDone;
  final Priority priority;
  /// null means today
  final DateTime? dueDate;
  /// set when task is marked done
  final DateTime? completedAt;

  Task({
    required this.id,
    required this.title,
    required this.subject,
    this.isDone = false,
    this.priority = Priority.medium,
    this.dueDate,
    this.completedAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? subject,
    bool? isDone,
    Priority? priority,
    DateTime? dueDate,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  /// Serialize to Firestore.
  Map<String, dynamic> toFirestore() => {
    'id': id,
    'title': title,
    'subject': subject,
    'isDone': isDone,
    'priority': priority.index,
    'dueDate': dueDate?.millisecondsSinceEpoch,
    'completedAt': completedAt?.millisecondsSinceEpoch,
  };

  /// Deserialize from Firestore.
  factory Task.fromFirestore(Map<String, dynamic> m) => Task(
    id: m['id'] as String,
    title: m['title'] as String,
    subject: m['subject'] as String,
    isDone: (m['isDone'] as bool?) ?? false,
    priority: Priority.values[(m['priority'] as int?) ?? 1],
    dueDate: m['dueDate'] != null ? DateTime.fromMillisecondsSinceEpoch(m['dueDate'] as int) : null,
    completedAt: m['completedAt'] != null ? DateTime.fromMillisecondsSinceEpoch(m['completedAt'] as int) : null,
  );

  /// True when done AND completed more than 24 h ago.
  bool get isExpiredCompleted {
    if (!isDone || completedAt == null) return false;
    return DateTime.now().difference(completedAt!).inHours >= 24;
  }
}
