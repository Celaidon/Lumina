import 'package:flutter/material.dart';

import '../../models/task.dart';
import '../../theme/celadon_theme.dart';

// ─── ADD TASK SHEET ───────────────────────────────────────────────────────────

class AddTaskSheet extends StatefulWidget {
  /// Called with (title, subject, priority, dueDate) when the user taps add.
  final void Function(String title, String subject, Priority priority, DateTime dueDate) onAdd;
  const AddTaskSheet({super.key, required this.onAdd});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleCtrl = TextEditingController();
  final _customSubjectCtrl = TextEditingController();
  String _subject = 'General';
  bool _useCustomSubject = false;
  Priority _priority = Priority.medium;
  late DateTime _dueDate;

  final _subjects = [
    'General', 'Mathematics', 'Physics', 'Chemistry',
    'English Lit', 'History', 'Biology', 'CS',
  ];

  @override
  void initState() {
    super.initState();
    _dueDate = DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _customSubjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: ThemeData(
          colorScheme: const ColorScheme.light(
            primary: CeladonColors.sage,
            onPrimary: Colors.white,
            surface: CeladonColors.pageWhite,
            onSurface: CeladonColors.inkBrown,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  bool get _isToday {
    final now = DateTime.now();
    return _dueDate.year == now.year &&
        _dueDate.month == now.month &&
        _dueDate.day == now.day;
  }

  String get _dateLabel {
    if (_isToday) return 'Today';
    final tom = DateTime.now().add(const Duration(days: 1));
    if (_dueDate.year == tom.year && _dueDate.month == tom.month && _dueDate.day == tom.day) {
      return 'Tomorrow';
    }
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${_dueDate.day} ${months[_dueDate.month]}';
  }

  String get _effectiveSubject =>
      _useCustomSubject && _customSubjectCtrl.text.trim().isNotEmpty
          ? _customSubjectCtrl.text.trim()
          : _subject;

  void _submit() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    widget.onAdd(title, _effectiveSubject, _priority, _dueDate);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: CeladonColors.pageWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: CeladonColors.ruleLine,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'New Task',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: CeladonColors.inkBrown),
            ),
            const SizedBox(height: 16),

            // ── Task title ───────────────────────────────────────────────
            TextField(
              controller: _titleCtrl,
              autofocus: true,
              style: const TextStyle(fontSize: 15, color: CeladonColors.inkBrown),
              decoration: InputDecoration(
                hintText: 'What do you need to do?',
                hintStyle: const TextStyle(color: CeladonColors.mutedSage),
                filled: true, fillColor: CeladonColors.cream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: CeladonColors.ruleLine),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: CeladonColors.ruleLine),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: CeladonColors.sage, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),

            // ── Date + Priority row ───────────────────────────────────────
            Row(
              children: [
                GestureDetector(
                  onTap: _pickDate,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: _isToday ? CeladonColors.cream : CeladonColors.sageLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isToday ? CeladonColors.ruleLine : CeladonColors.sage,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: _isToday ? CeladonColors.mutedSage : CeladonColors.sage,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _dateLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _isToday ? CeladonColors.inkBrown : CeladonColors.sage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                for (final p in Priority.values)
                  GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: _priority == p ? p.color.withAlpha(30) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _priority == p ? p.color : CeladonColors.ruleLine,
                        ),
                      ),
                      child: Text(
                        p.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: _priority == p ? FontWeight.w600 : FontWeight.w400,
                          color: _priority == p ? p.color : CeladonColors.mutedSage,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Subject ───────────────────────────────────────────────────
            Row(
              children: [
                const Text(
                  'Subject:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: CeladonColors.inkBrown,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() {
                    _useCustomSubject = !_useCustomSubject;
                    if (!_useCustomSubject) _customSubjectCtrl.clear();
                  }),
                  child: Text(
                    _useCustomSubject ? '← Use preset' : 'Type custom ✏️',
                    style: const TextStyle(
                      fontSize: 11,
                      color: CeladonColors.terracotta,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_useCustomSubject)
              TextField(
                controller: _customSubjectCtrl,
                style: const TextStyle(fontSize: 13, color: CeladonColors.inkBrown),
                decoration: InputDecoration(
                  hintText: 'e.g. Art, Drama, Sports...',
                  hintStyle: const TextStyle(color: CeladonColors.mutedSage, fontSize: 12),
                  filled: true, fillColor: CeladonColors.cream,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: CeladonColors.ruleLine),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: CeladonColors.ruleLine),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: CeladonColors.terracotta, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              )
            else
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _subjects.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final s = _subjects[i];
                    final sel = s == _subject;
                    return GestureDetector(
                      onTap: () => setState(() => _subject = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? CeladonColors.sage : CeladonColors.cream,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? CeladonColors.sage : CeladonColors.ruleLine,
                          ),
                        ),
                        child: Text(
                          s,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                            color: sel ? Colors.white : CeladonColors.inkBrown,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 20),

            // ── Add button ────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: CeladonColors.sage,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  _isToday ? 'Add to Today' : 'Schedule for $_dateLabel',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
