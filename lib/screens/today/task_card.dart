import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../../theme/celadon_theme.dart';

// ─── TASK CARD ───────────────────────────────────────────────────────────────

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  const TaskCard({super.key, required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text('·', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: task.priority.color.withAlpha(180), fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: task.isDone ? CeladonColors.ruleLine.withAlpha(120) : CeladonColors.pageWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: task.isDone ? CeladonColors.ruleLine : task.priority.color.withAlpha(60),
                  ),
                  boxShadow: task.isDone ? [] : [const BoxShadow(color: CeladonColors.softShadow, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22, height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: task.isDone ? CeladonColors.sage : Colors.transparent,
                        border: Border.all(
                          color: task.isDone ? CeladonColors.sage : CeladonColors.mutedSage,
                          width: 1.5,
                        ),
                      ),
                      child: task.isDone ? const Icon(Icons.check_rounded, size: 13, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.title, style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600,
                            color: task.isDone ? CeladonColors.mutedSage : CeladonColors.inkBrown,
                            decoration: task.isDone ? TextDecoration.lineThrough : null,
                            decorationColor: CeladonColors.mutedSage,
                            height: 1.3,
                          )),
                          const SizedBox(height: 3),
                          Text(task.subject, style: const TextStyle(fontSize: 11, color: CeladonColors.mutedSage, letterSpacing: 0.3)),
                        ],
                      ),
                    ),
                    if (!task.isDone)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: task.priority.color.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(task.priority.label,
                            style: TextStyle(fontSize: 10, color: task.priority.color, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
