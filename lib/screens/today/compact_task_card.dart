import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../../theme/celadon_theme.dart';
import '../../widgets/pressable.dart';

// ─── COMPACT TASK CARD (left panel) ──────────────────────────────────────────

class CompactTaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  const CompactTaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<CompactTaskCard> createState() => _CompactTaskCardState();
}

class _CompactTaskCardState extends State<CompactTaskCard> with SingleTickerProviderStateMixin {
  late final AnimationController _checkCtrl;
  late final Animation<double> _checkPop;

  @override
  void initState() {
    super.initState();
    _checkCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
    _checkPop = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.easeOut)), weight: 60),
    ]).animate(_checkCtrl);
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    super.dispose();
  }

  void _handleToggle() {
    // Only pop when transitioning into "done" — undoing doesn't need the flourish
    if (!widget.task.isDone) _checkCtrl.forward(from: 0);
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final ct = context.ct;
    return Dismissible(
      key: Key('cmp-\${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFD96060),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 16),
      ),
      child: Pressable(
        hoverScale: 1.015,
        onTap: _handleToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: task.isDone
                ? ct.border.withAlpha(60)
                : ct.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: task.isDone
                  ? ct.border
                  : task.priority.color.withAlpha(60),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: AnimatedBuilder(
                  animation: _checkPop,
                  builder: (context, child) => Transform.scale(scale: _checkPop.value, child: child),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 16, height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: task.isDone ? ct.sage : Colors.transparent,
                      border: Border.all(
                        color: task.isDone ? ct.sage : ct.textSecondary,
                        width: 1.5,
                      ),
                    ),
                    child: task.isDone
                        ? const Icon(Icons.check_rounded, size: 9, color: Colors.white)
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: task.isDone ? ct.textSecondary : ct.textPrimary,
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                        decorationColor: ct.textSecondary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          width: 5, height: 5,
                          decoration: BoxDecoration(
                            color: task.priority.color.withAlpha(task.isDone ? 100 : 200),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            task.subject,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 9.5, color: ct.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
