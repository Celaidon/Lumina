import 'package:flutter/material.dart';

import '../../models/study_subject.dart';
import '../../services/db_service.dart';
import '../../theme/celadon_theme.dart';
import '../../widgets/notebook_background.dart';
import '../../widgets/screen_header.dart';
import 'hour_row.dart';
import 'study_subject_row.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── SCREEN 2: STUDY HOURS ───────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  double _totalGoal = 6.0;
  double _totalActual = 0.0;
  bool _loading = true;

  final List<SubjectStudy> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final results = await Future.wait([
        DbService.loadStudySubjects(),
        DbService.loadPrefs(),
      ]);
      final raw = results[0] as List<Map<String, dynamic>>;
      final prefs = results[1] as Map<String, dynamic>;
      if (mounted) setState(() {
        _subjects
          ..clear()
          ..addAll(raw.map(SubjectStudy.fromMap));
        _totalGoal = (prefs['studyGoalHours'] as num?)?.toDouble() ?? 6.0;
        _syncTotalFromSubjects();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Derived ───────────────────────────────────────────────────────────────
  double get _subjectGoalSum => _subjects.fold(0.0, (s, e) => s + e.goalHours);
  double get _subjectActualSum => _subjects.fold(0.0, (s, e) => s + e.actualHours);
  double get _effectiveGoal => _totalGoal > 0 ? _totalGoal : 1;
  double get _progress => (_totalActual / _effectiveGoal).clamp(0.0, 2.0);

  // ── Motivational message based on progress ────────────────────────────────
  String get _motivationalMessage {
    final pct = _progress;
    if (pct >= 1.0) return '🌟 Amazing! You crushed your goal!';
    if (pct >= 0.75) return '💪 Almost there — keep pushing!';
    if (pct >= 0.50) return '📖 Halfway done — great progress!';
    if (pct >= 0.25) return '🌱 Good start — stay focused!';
    if (_totalActual > 0) return '☕ Every minute counts. Keep going!';
    return '✏️ Time to start studying!';
  }

  Color get _motivationalColor {
    final pct = _progress;
    if (pct >= 1.0) return const Color(0xFF4CAF50);
    if (pct >= 0.75) return CeladonColors.sage;
    if (pct >= 0.50) return const Color(0xFF6A8FA0);
    if (pct >= 0.25) return CeladonColors.terracotta;
    return CeladonColors.mutedSage;
  }

  String get _motivationalEmoji {
    final pct = _progress;
    if (pct >= 1.0) return '🎉';
    if (pct >= 0.75) return '🔥';
    if (pct >= 0.50) return '📚';
    if (pct >= 0.25) return '💡';
    return '⏰';
  }

  // ── Sync total from subjects ──────────────────────────────────────────────
  void _syncTotalFromSubjects() {
    setState(() {
      _totalActual = _subjectActualSum;
    });
  }

  // ── Editable number dialog ────────────────────────────────────────────────
  Future<double?> _editNumber(String label, double current) async {
    final ctrl = TextEditingController(text: current.toStringAsFixed(1));
    return showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CeladonColors.pageWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: CeladonColors.inkBrown)),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          style: const TextStyle(fontSize: 18, color: CeladonColors.inkBrown),
          decoration: InputDecoration(
            suffix: const Text('hrs', style: TextStyle(fontSize: 13, color: CeladonColors.mutedSage)),
            filled: true, fillColor: CeladonColors.cream,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CeladonColors.ruleLine)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CeladonColors.sage, width: 1.5)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: CeladonColors.mutedSage))),
          TextButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text) ?? current;
              Navigator.pop(ctx, val.clamp(0.0, 24.0));
            },
            child: const Text('Save', style: TextStyle(color: CeladonColors.sage, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _totalActual = _subjectActualSum;
    final pctDisplay = (_progress * 100).round().clamp(0, 200);
    final ct = context.ct;

    return Scaffold(
      backgroundColor: ct.bg,
      body: NotebookBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // ── Header ──────────────────────────────────────────────────
              const SliverToBoxAdapter(
                child: ScreenHeader(
                  eyebrow: 'STUDY TRACKER',
                  title: 'Today\'s Hours',
                ),
              ),

              // ── Circular progress + total goal/actual ──────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    decoration: BoxDecoration(
                      color: ct.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: ct.border),
                      boxShadow: [BoxShadow(color: ct.shadow, blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        // Ring
                        SizedBox(
                          width: 100, height: 100,
                          child: CustomPaint(
                            painter: ProgressRingPainter(
                              progress: _progress.clamp(0.0, 1.0),
                              trackColor: ct.border,
                              fillColor: _motivationalColor,
                            ),
                            child: Center(
                              child: Text(
                                '$pctDisplay%',
                                style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w800,
                                  color: _motivationalColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Goal
                              GestureDetector(
                                onTap: () async {
                                  final v = await _editNumber('Daily Study Goal', _totalGoal);
                                  if (v != null) {
                                    setState(() => _totalGoal = v);
                                    DbService.savePrefs({'studyGoalHours': v}).catchError((_) {});
                                  }
                                },
                                child: HourRow(
                                  label: 'Goal',
                                  hours: _totalGoal,
                                  color: ct.textPrimary,
                                  icon: Icons.flag_rounded,
                                  editable: true,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Actual
                              HourRow(
                                label: 'Studied',
                                hours: _totalActual,
                                color: _motivationalColor,
                                icon: Icons.timer_rounded,
                                editable: false,
                              ),
                              const SizedBox(height: 14),
                              // Motivational message
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                  color: _motivationalColor.withAlpha(20),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: _motivationalColor.withAlpha(60)),
                                ),
                                child: Row(
                                  children: [
                                    Text(_motivationalEmoji, style: const TextStyle(fontSize: 14)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _motivationalMessage,
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _motivationalColor),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Subject-wise header ─────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 20, 8),
                  child: Row(
                    children: [
                      const Text(
                        'BY SUBJECT',
                        style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: CeladonColors.mutedSage, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _addSubject,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: CeladonColors.sageLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 12, color: CeladonColors.sage),
                              SizedBox(width: 2),
                              Text('Add Subject', style: TextStyle(fontSize: 10, color: CeladonColors.sage, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Subject rows ────────────────────────────────────────────
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => StudySubjectRow(
                    study: _subjects[i],
                    onGoalTap: () async {
                      final v = await _editNumber('${_subjects[i].name} — Goal', _subjects[i].goalHours);
                      if (v != null) {
                        setState(() { _subjects[i].goalHours = v; _syncTotalFromSubjects(); });
                        DbService.saveStudySubject(_subjects[i].toMap()).catchError((_) {});
                      }
                    },
                    onActualTap: () async {
                      final v = await _editNumber('${_subjects[i].name} — Studied', _subjects[i].actualHours);
                      if (v != null) {
                        setState(() { _subjects[i].actualHours = v; _syncTotalFromSubjects(); });
                        DbService.saveStudySubject(_subjects[i].toMap()).catchError((_) {});
                      }
                    },
                    onDelete: () {
                      final name = _subjects[i].name;
                      setState(() { _subjects.removeAt(i); _syncTotalFromSubjects(); });
                      DbService.deleteStudySubject(name).catchError((_) {});
                    },
                  ),
                  childCount: _subjects.length,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }

  void _addSubject() async {
    final nameCtrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CeladonColors.pageWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Subject', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: CeladonColors.inkBrown)),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          style: const TextStyle(fontSize: 15, color: CeladonColors.inkBrown),
          decoration: InputDecoration(
            hintText: 'Subject name',
            hintStyle: const TextStyle(color: CeladonColors.mutedSage),
            filled: true, fillColor: CeladonColors.cream,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CeladonColors.ruleLine)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: CeladonColors.sage, width: 1.5)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: CeladonColors.mutedSage))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, nameCtrl.text.trim()),
            child: const Text('Add', style: TextStyle(color: CeladonColors.sage, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      const palette = [
        Color(0xFF7C9A7E), Color(0xFFD4956A), Color(0xFF6A8FA0),
        Color(0xFF9B8EA0), Color(0xFFA09B6A), Color(0xFFB07878),
      ];
      final newSubject = SubjectStudy(
        name: name,
        color: palette[_subjects.length % palette.length],
      );
      setState(() => _subjects.add(newSubject));
      DbService.saveStudySubject(newSubject.toMap()).catchError((_) {});
    }
  }
}
