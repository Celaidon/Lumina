import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../../services/db_service.dart';
import '../../theme/celadon_theme.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/add_button.dart';
import '../../widgets/notebook_background.dart';
import '../../widgets/screen_header.dart';
import 'add_task_sheet.dart';
import 'bear_widget.dart';
import 'compact_task_card.dart';
import 'progress_bar.dart';
import 'task_section_label.dart';
import 'water_reminder_card.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── SCREEN 1: TODAY ─────────────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final List<Task> _tasks = [];
  bool _loading = true;
  Timer? _cleanupTimer;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _cleanupTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        final expired = _tasks.where((t) => t.isExpiredCompleted).map((t) => t.id).toList();
        for (final id in expired) {
          DbService.deleteTask(id).catchError((_) {});
        }
        setState(() => _tasks.removeWhere((t) => t.isExpiredCompleted));
      }
    });
  }

  Future<void> _loadTasks() async {
    try {
      final raw = await DbService.loadTasks();
      final tasks = raw.map(Task.fromFirestore).toList();
      // Remove expired tasks
      final expired = tasks.where((t) => t.isExpiredCompleted).map((t) => t.id).toList();
      for (final id in expired) { DbService.deleteTask(id).catchError((_) {}); }
      if (mounted) setState(() {
        _tasks
          ..clear()
          ..addAll(tasks.where((t) => !t.isExpiredCompleted));
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _cleanupTimer?.cancel();
    super.dispose();
  }

  // ── Computed groups ───────────────────────────────────────────────────────
  List<Task> get _dailyTasks =>
      _tasks.where((t) => !t.isDone && isToday(t.dueDate)).toList();

  List<Task> get _completedTasks =>
      _tasks.where((t) => t.isDone && !t.isExpiredCompleted).toList();

  List<Task> get _weeklyTasks => _tasks
      .where((t) => !t.isDone && isThisWeek(t.dueDate) && !isToday(t.dueDate))
      .toList();

  List<Task> get _monthlyTasks => _tasks
      .where((t) => !t.isDone && isThisMonth(t.dueDate) && !isThisWeek(t.dueDate))
      .toList();

  // ── Actions ───────────────────────────────────────────────────────────────
  void _toggleTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final task = _tasks[idx];
    final nowDone = !task.isDone;
    final updated = Task(
      id: task.id, title: task.title, subject: task.subject,
      isDone: nowDone, priority: task.priority, dueDate: task.dueDate,
      completedAt: nowDone ? DateTime.now() : null,
    );
    setState(() => _tasks[idx] = updated);
    DbService.saveTask(updated.toFirestore()).catchError((_) {});
  }

  void _deleteTask(String id) {
    setState(() => _tasks.removeWhere((t) => t.id == id));
    DbService.deleteTask(id).catchError((_) {});
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddTaskSheet(
        onAdd: (title, subject, priority, dueDate) {
          final newTask = Task(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: title, subject: subject,
            priority: priority, dueDate: dueDate,
          );
          setState(() => _tasks.add(newTask));
          DbService.saveTask(newTask.toFirestore()).catchError((_) {});
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    if (_loading) {
      return Scaffold(
        backgroundColor: ct.bg,
        body: Center(child: CircularProgressIndicator(color: ct.sage)),
      );
    }
    final now = DateTime.now();
    final todayAll = _tasks.where((t) => isToday(t.dueDate)).toList();
    final todayDone = todayAll.where((t) => t.isDone).length;

    return Scaffold(
      backgroundColor: ct.bg,
      body: NotebookBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ────────────────────────────────────────────────────
              ScreenHeader(
                eyebrow: _weekdayFull(now.weekday).toUpperCase(),
                title: '${now.day} ${_monthShort(now.month)}',
                todayTasks: _dailyTasks,
              ),

              // ── Today's progress ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(64, 14, 20, 0),
                child: ProgressBar(done: todayDone, total: todayAll.length),
              ),

              const SizedBox(height: 10),

              // ── Main split ────────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ─ LEFT: scrollable task panel in Stack (brown border) ─
                      Expanded(
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: ct.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: ct.border,
                                  width: 1.8,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: ct.shadow,
                                    blurRadius: 10,
                                    offset: const Offset(2, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(19),
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 60),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [

                                      // TODAY ────────────────────────────────
                                      TaskSectionLabel(
                                        label: 'TODAY',
                                        count: _dailyTasks.length,
                                        color: CeladonColors.terracotta,
                                      ),
                                      if (_dailyTasks.isEmpty)
                                        const EmptySection(message: 'All done! 🎉'),
                                      ..._dailyTasks.map((t) => CompactTaskCard(
                                            task: t,
                                            onToggle: () => _toggleTask(t.id),
                                            onDelete: () => _deleteTask(t.id),
                                          )),

                                      // COMPLETED ────────────────────────────
                                      if (_completedTasks.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        TaskSectionLabel(
                                          label: 'DONE',
                                          count: _completedTasks.length,
                                          color: CeladonColors.sage,
                                          subtitle: '· clears in 24h',
                                        ),
                                        ..._completedTasks.map((t) => CompactTaskCard(
                                              task: t,
                                              onToggle: () => _toggleTask(t.id),
                                              onDelete: () => _deleteTask(t.id),
                                            )),
                                      ],

                                      // THIS WEEK ────────────────────────────
                                      if (_weeklyTasks.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        TaskSectionLabel(
                                          label: 'THIS WEEK',
                                          count: _weeklyTasks.length,
                                          color: const Color(0xFF6A8FA0),
                                        ),
                                        ..._weeklyTasks.map((t) => CompactTaskCard(
                                              task: t,
                                              onToggle: () => _toggleTask(t.id),
                                              onDelete: () => _deleteTask(t.id),
                                            )),
                                      ],

                                      // THIS MONTH ───────────────────────────
                                      if (_monthlyTasks.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        TaskSectionLabel(
                                          label: 'THIS MONTH',
                                          count: _monthlyTasks.length,
                                          color: const Color(0xFF9B8EA0),
                                        ),
                                        ..._monthlyTasks.map((t) => CompactTaskCard(
                                              task: t,
                                              onToggle: () => _toggleTask(t.id),
                                              onDelete: () => _deleteTask(t.id),
                                            )),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // ─ + button pinned bottom-right inside the panel ──
                            Positioned(
                              bottom: 12,
                              right: 12,
                              child: AddButton(onTap: _showAddSheet),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // ─ RIGHT: Bear + quote + water (fixed narrow width) ────
                      SizedBox(
                        width: 148,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: const [
                            Expanded(child: BearWidget()),
                            SizedBox(height: 6),
                            WaterReminderCard(),
                            SizedBox(height: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  String _weekdayFull(int d) =>
      ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][d];
  String _monthShort(int m) =>
      ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];
}
