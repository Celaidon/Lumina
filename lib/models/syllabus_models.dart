import 'package:flutter/material.dart';

/// A chapter/topic extracted from a syllabus.
class SyllabusChapter {
  final String title;
  final String description;
  bool isDone;
  int assignedDay; // 1-based day number in the plan

  SyllabusChapter({
    required this.title,
    this.description = '',
    this.isDone = false,
    this.assignedDay = 1,
  });
}

/// A subject with its parsed syllabus and roadmap.
class SyllabusSubject {
  final String name;
  final Color color;
  final int totalDays;
  final List<SyllabusChapter> chapters;
  final DateTime createdAt;

  SyllabusSubject({
    required this.name,
    required this.color,
    required this.totalDays,
    required this.chapters,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  int get completedCount => chapters.where((c) => c.isDone).length;
  double get progress => chapters.isEmpty ? 0 : completedCount / chapters.length;
  int get currentDay {
    final elapsed = DateTime.now().difference(createdAt).inDays + 1;
    return elapsed.clamp(1, totalDays);
  }
}
