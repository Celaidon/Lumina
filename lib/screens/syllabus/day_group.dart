import 'package:flutter/material.dart';

import '../../models/syllabus_models.dart';
import '../../theme/celadon_theme.dart';

// ─── DAY GROUP ────────────────────────────────────────────────────────────────

class DayGroup extends StatelessWidget {
  final int day;
  final bool isCurrent;
  final List<SyllabusChapter> chapters;
  final List<SyllabusChapter> allChapters;
  final Color color;
  final void Function(SyllabusChapter ch) onToggle;

  const DayGroup({
    super.key,
    required this.day,
    required this.isCurrent,
    required this.chapters,
    required this.allChapters,
    required this.color,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final allDone = chapters.every((c) => c.isDone);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day pill
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isCurrent ? color : (allDone ? color.withAlpha(20) : context.ct.bg),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isCurrent ? color : context.ct.border),
            ),
            child: Column(
              children: [
                Text(
                  'Day',
                  style: TextStyle(fontSize: 8, color: isCurrent ? Colors.white70 : context.ct.textSecondary),
                ),
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: isCurrent ? Colors.white : (allDone ? color : context.ct.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Chapter list for this day
          Expanded(
            child: Column(
              children: chapters.map((ch) {
                return GestureDetector(
                  onTap: () => onToggle(ch),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: ch.isDone ? color.withAlpha(15) : context.ct.bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ch.isDone ? color.withAlpha(60) : context.ct.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 16, height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ch.isDone ? color : Colors.transparent,
                            border: Border.all(color: ch.isDone ? color : CeladonColors.mutedSage, width: 1.5),
                          ),
                          child: ch.isDone ? const Icon(Icons.check_rounded, size: 9, color: Colors.white) : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ch.title,
                                style: TextStyle(
                                  fontSize: 11.5, fontWeight: FontWeight.w600,
                                  color: ch.isDone ? context.ct.textSecondary : context.ct.textPrimary,
                                  decoration: ch.isDone ? TextDecoration.lineThrough : null,
                                  decorationColor: context.ct.textSecondary,
                                ),
                              ),
                              if (ch.description.isNotEmpty)
                                Text(
                                  ch.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 9.5, color: context.ct.textSecondary),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
