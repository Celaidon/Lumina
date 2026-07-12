import 'package:flutter/material.dart';

import '../../models/study_subject.dart';
import '../../theme/celadon_theme.dart';

// ─── STUDY SUBJECT ROW ───────────────────────────────────────────────────────

class StudySubjectRow extends StatelessWidget {
  final SubjectStudy study;
  final VoidCallback onGoalTap;
  final VoidCallback onActualTap;
  final VoidCallback onDelete;
  const StudySubjectRow({super.key, required this.study, required this.onGoalTap, required this.onActualTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final pct = study.goalHours > 0 ? (study.actualHours / study.goalHours).clamp(0.0, 1.0) : 0.0;
    final metGoal = study.actualHours >= study.goalHours && study.goalHours > 0;

    return Dismissible(
      key: Key('study-${study.name}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFD96060),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 18),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.ct.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: metGoal ? study.color.withAlpha(120) : context.ct.border),
          boxShadow: [BoxShadow(color: context.ct.shadow, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name + badge
            Row(
              children: [
                Container(
                  width: 4, height: 18,
                  decoration: BoxDecoration(color: study.color, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    study.name,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.ct.textPrimary),
                  ),
                ),
                if (metGoal)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('✓ Done', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF4CAF50))),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 5,
                backgroundColor: context.ct.border,
                valueColor: AlwaysStoppedAnimation(study.color),
              ),
            ),
            const SizedBox(height: 10),
            // Goal / Actual tappable row
            Row(
              children: [
                GestureDetector(
                  onTap: onGoalTap,
                  child: SubjectHourChip(label: 'Goal', hours: study.goalHours, color: CeladonColors.mutedSage),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onActualTap,
                  child: SubjectHourChip(label: 'Studied', hours: study.actualHours, color: study.color),
                ),
                const Spacer(),
                Text(
                  '${(pct * 100).round()}%',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: study.color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SubjectHourChip extends StatelessWidget {
  final String label;
  final double hours;
  final Color color;
  const SubjectHourChip({super.key, required this.label, required this.hours, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(fontSize: 10, color: color)),
          Text('${hours.toStringAsFixed(1)}h', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(width: 2),
          Icon(Icons.edit_rounded, size: 9, color: color.withAlpha(120)),
        ],
      ),
    );
  }
}
