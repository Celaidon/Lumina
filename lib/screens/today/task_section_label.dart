import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';

// ─── TASK SECTION LABEL ───────────────────────────────────────────────────────

class TaskSectionLabel extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final String? subtitle;
  const TaskSectionLabel({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 3, height: 13,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: color.withAlpha(28),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '\$count',
              style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w700),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(width: 4),
            Text(
              subtitle!,
              style: TextStyle(fontSize: 9, color: ct.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── EMPTY SECTION PLACEHOLDER ────────────────────────────────────────────────

class EmptySection extends StatelessWidget {
  final String message;
  const EmptySection({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            fontSize: 11,
            color: context.ct.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}
