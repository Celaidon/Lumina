import 'package:flutter/material.dart';

import '../../models/syllabus_models.dart';
import '../../theme/celadon_theme.dart';
import 'day_group.dart';

// ─── SYLLABUS CARD (expandable) ───────────────────────────────────────────────

class SyllabusCard extends StatefulWidget {
  final SyllabusSubject subject;
  final void Function(int chapterIndex) onToggleChapter;
  final VoidCallback onDelete;
  const SyllabusCard({super.key, required this.subject, required this.onToggleChapter, required this.onDelete});

  @override
  State<SyllabusCard> createState() => _SyllabusCardState();
}

class _SyllabusCardState extends State<SyllabusCard> {
  bool _expanded = false;

  String get _progressMessage {
    final p = widget.subject.progress;
    if (p >= 1.0) return '🎉 Syllabus complete!';
    if (p >= 0.75) return '🔥 Almost done — final stretch!';
    if (p >= 0.5) return '💪 Halfway through!';
    if (p > 0) return '🌱 Making progress...';
    return '📚 Ready to start';
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.subject;
    final pct = (sub.progress * 100).round();

    return Dismissible(
      key: Key('syl-${sub.name}-${sub.createdAt.millisecondsSinceEpoch}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFD96060),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 10),
        decoration: BoxDecoration(
          color: context.ct.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sub.color.withAlpha(100)),
          boxShadow: [BoxShadow(color: context.ct.shadow, blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (tappable to expand)
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 5, height: 22,
                          decoration: BoxDecoration(color: sub.color, borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(sub.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.ct.textPrimary)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: sub.color.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${sub.completedCount}/${sub.chapters.length}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: sub.color),
                          ),
                        ),
                        const SizedBox(width: 6),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: context.ct.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: sub.progress,
                        minHeight: 5,
                        backgroundColor: context.ct.border,
                        valueColor: AlwaysStoppedAnimation(sub.color),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          _progressMessage,
                          style: TextStyle(fontSize: 10, color: sub.color, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Text(
                          '$pct% · ${sub.totalDays} days',
                          style: TextStyle(fontSize: 10, color: context.ct.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Expanded day-by-day roadmap
            if (_expanded) ...[
              Container(height: 1, color: context.ct.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Group chapters by assigned day
                    for (int day = 1; day <= sub.totalDays; day++)
                      if (sub.chapters.any((c) => c.assignedDay == day))
                        DayGroup(
                          day: day,
                          isCurrent: day == sub.currentDay,
                          chapters: sub.chapters.where((c) => c.assignedDay == day).toList(),
                          allChapters: sub.chapters,
                          color: sub.color,
                          onToggle: (ch) {
                            final idx = sub.chapters.indexOf(ch);
                            if (idx >= 0) widget.onToggleChapter(idx);
                          },
                        ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
