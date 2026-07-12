import 'package:flutter/material.dart';

import '../models/day_event.dart';
import '../state/calendar_state.dart';
import '../theme/celadon_theme.dart';
import 'pressable.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── FULL CALENDAR MODAL ─────────────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

class FullCalendarModal extends StatefulWidget {
  final CalendarState calState;
  const FullCalendarModal({super.key, required this.calState});

  @override
  State<FullCalendarModal> createState() => _FullCalendarModalState();
}

class _FullCalendarModalState extends State<FullCalendarModal> {
  late DateTime _month;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _month = DateTime(DateTime.now().year, DateTime.now().month);
    // Listen for changes from _DayDetailPanel so the grid re-renders
    widget.calState.addListener(_onCalStateChanged);
  }

  void _onCalStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.calState.removeListener(_onCalStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use the CalendarState passed in from the parent context (captured before
    // the dialog was pushed, so it's always valid).
    final calState = widget.calState;
    final now = DateTime.now();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7A4F2D), Color(0xFF3D2010)],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(80), blurRadius: 32, offset: const Offset(0, 12)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                    icon: const Icon(Icons.chevron_left_rounded, color: CeladonColors.calCream, size: 28),
                  ),
                  Column(
                    children: [
                      Text(
                        _monthName(_month.month).toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: CeladonColors.calCream,
                          letterSpacing: 4,
                        ),
                      ),
                      Text(
                        '${_month.year}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: CeladonColors.calCream,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                    icon: const Icon(Icons.chevron_right_rounded, color: CeladonColors.calCream, size: 28),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Divider(color: CeladonColors.calCream, thickness: 0.5),
            ),

            // ── Day labels ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((l) => SizedBox(
                  width: 36,
                  child: Text(l,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: CeladonColors.calCream,
                      letterSpacing: 0.5,
                    )),
                )).toList(),
              ),
            ),
            const SizedBox(height: 8),

            // ── Day grid ──
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildGrid(calState, now),
              ),
            ),

            // ── Selected day panel ──
            if (_selectedDay != null)
              _DayDetailPanel(
                day: _selectedDay!,
                calState: calState,
                onClose: () => setState(() => _selectedDay = null),
                onChanged: () => setState(() {}),
              ),

            const SizedBox(height: 16),

            // ── Legend ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: const Color(0xFFD4956A), label: 'Holiday'),
                  const SizedBox(width: 16),
                  _LegendDot(color: const Color(0xFF7C9A7E), label: 'Work Day'),
                  const SizedBox(width: 16),
                  _LegendDot(color: const Color(0xFF9B8EA0), label: 'Event'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(CalendarState calState, DateTime now) {
    final firstDay = DateTime(_month.year, _month.month, 1);
    final offset = firstDay.weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final totalCells = offset + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return Column(
      children: List.generate(rows, (row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (col) {
              final cellIndex = row * 7 + col;
              final dayNum = cellIndex - offset + 1;
              if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox(width: 36, height: 36);

              final d = DateTime(_month.year, _month.month, dayNum);
              final isToday = d.day == now.day && d.month == now.month && d.year == now.year;
              final isSelected = _selectedDay != null &&
                  d.day == _selectedDay!.day &&
                  d.month == _selectedDay!.month &&
                  d.year == _selectedDay!.year;
              final event = calState.eventFor(d);

              return Pressable(
                hoverScale: 1.15,
                onTap: () => setState(() => _selectedDay = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : isToday
                            ? Colors.white.withAlpha(40)
                            : event != null
                                ? event.color.withAlpha(120)
                                : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isToday && !isSelected
                        ? Border.all(color: Colors.white, width: 1.5)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '$dayNum',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 15,
                        fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected
                            ? const Color(0xFF4A2E14)
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  String _monthName(int m) =>
      ['', 'January', 'February', 'March', 'April', 'May', 'June',
       'July', 'August', 'September', 'October', 'November', 'December'][m];
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: CeladonColors.calCream)),
      ],
    );
  }
}

// ─── DAY DETAIL PANEL (inside modal) ─────────────────────────────────────────

class _DayDetailPanel extends StatefulWidget {
  final DateTime day;
  final CalendarState calState;
  final VoidCallback onClose;
  final VoidCallback onChanged;

  const _DayDetailPanel({
    required this.day,
    required this.calState,
    required this.onClose,
    required this.onChanged,
  });

  @override
  State<_DayDetailPanel> createState() => _DayDetailPanelState();
}

class _DayDetailPanelState extends State<_DayDetailPanel> {
  final TextEditingController _customCtrl = TextEditingController();
  bool _showCustomInput = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.calState.eventFor(widget.day);
    if (existing?.type == DayType.custom) {
      _customCtrl.text = existing?.customLabel ?? '';
    }
  }

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.calState.eventFor(widget.day);
    final d = widget.day;
    final months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${d.day} ${months[d.month]}',
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onClose,
                child: const Icon(Icons.close_rounded, color: CeladonColors.calCream, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Type buttons
          Row(
            children: [
              _TypeBtn(label: '🏖 Holiday', active: event?.type == DayType.holiday,
                activeColor: const Color(0xFFD4956A),
                onTap: () { widget.calState.setEvent(d, const DayEvent(type: DayType.holiday)); setState(() => _showCustomInput = false); widget.onChanged(); }),
              const SizedBox(width: 8),
              _TypeBtn(label: '💼 Work', active: event?.type == DayType.workday,
                activeColor: const Color(0xFF7C9A7E),
                onTap: () { widget.calState.setEvent(d, const DayEvent(type: DayType.workday)); setState(() => _showCustomInput = false); widget.onChanged(); }),
              const SizedBox(width: 8),
              _TypeBtn(label: '✏️ Custom', active: event?.type == DayType.custom,
                activeColor: const Color(0xFF9B8EA0),
                onTap: () { setState(() => _showCustomInput = true); widget.onChanged(); }),
            ],
          ),
          // Custom input
          if (_showCustomInput) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customCtrl,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'e.g. Exam, Competition, Trip...',
                      hintStyle: TextStyle(color: Colors.white.withAlpha(120), fontSize: 12),
                      filled: true,
                      fillColor: Colors.white.withAlpha(20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.white.withAlpha(60)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.white.withAlpha(60)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    if (_customCtrl.text.trim().isNotEmpty) {
                      widget.calState.setEvent(d, DayEvent(type: DayType.custom, customLabel: _customCtrl.text.trim()));
                      setState(() => _showCustomInput = false);
                      widget.onChanged();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9B8EA0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ],
          // Clear button
          if (event != null && !_showCustomInput) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                widget.calState.clearEvent(d);
                widget.onChanged();
              },
              child: Text(
                'Clear day',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withAlpha(150),
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.white.withAlpha(100),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _TypeBtn({required this.label, required this.active, required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      hoverScale: 1.06,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.white.withAlpha(20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? activeColor : Colors.white.withAlpha(60)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: active ? Colors.white : Colors.white.withAlpha(180),
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
