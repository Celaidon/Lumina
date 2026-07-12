import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/celadon_theme.dart';
import 'mini_calendar_widget.dart';
import 'profile_avatar.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── SCREEN HEADER WITH MINI CALENDAR ────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

/// Reusable header row: mini calendar on left, title content on right
class ScreenHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final List<Task> todayTasks;
  final Widget? subtitle;

  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.todayTasks = const [],
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MiniCalendarWidget(todayTasks: todayTasks),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow,
                    style: TextStyle(
                      fontSize: 11,
                      color: ct.terracotta,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: ct.textPrimary,
                      height: 1.1,
                    ),
                  ),
                  if (subtitle != null) ...[const SizedBox(height: 4), subtitle!],
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: ProfileAvatar(),
          ),
        ],
      ),
    );
  }
}
