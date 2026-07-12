import 'package:flutter/material.dart';

/// A single subject entry with goal hours and actual studied hours.
class SubjectStudy {
  final String name;
  final Color color;
  double goalHours;
  double actualHours;

  SubjectStudy({
    required this.name,
    required this.color,
    this.goalHours = 1.0,
    this.actualHours = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'colorValue': color.toARGB32(),
    'goalHours': goalHours,
    'actualHours': actualHours,
  };

  factory SubjectStudy.fromMap(Map<String, dynamic> m) => SubjectStudy(
    name: m['name'] as String,
    color: Color(m['colorValue'] as int),
    goalHours: (m['goalHours'] as num).toDouble(),
    actualHours: (m['actualHours'] as num).toDouble(),
  );
}
