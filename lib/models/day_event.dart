import 'package:flutter/material.dart';

enum DayType { normal, holiday, workday, custom }

class DayEvent {
  final DayType type;
  final String? customLabel;
  const DayEvent({required this.type, this.customLabel});

  Color get color {
    switch (type) {
      case DayType.holiday:  return const Color(0xFFD4956A);
      case DayType.workday:  return const Color(0xFF7C9A7E);
      case DayType.custom:   return const Color(0xFF9B8EA0);
      case DayType.normal:   return Colors.transparent;
    }
  }

  String get label {
    switch (type) {
      case DayType.holiday:  return 'Holiday';
      case DayType.workday:  return 'Work Day';
      case DayType.custom:   return customLabel ?? 'Event';
      case DayType.normal:   return '';
    }
  }

  IconData get icon {
    switch (type) {
      case DayType.holiday:  return Icons.beach_access_rounded;
      case DayType.workday:  return Icons.work_outline_rounded;
      case DayType.custom:   return Icons.star_border_rounded;
      case DayType.normal:   return Icons.circle;
    }
  }
}
