import 'package:flutter/material.dart';

import '../models/day_event.dart';
import '../models/task.dart';
import '../state/calendar_state.dart';
import '../theme/celadon_theme.dart';
import 'full_calendar_modal.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ─── MINI CALENDAR WIDGET (tilted, on every screen) ──────────────────────────
// ═══════════════════════════════════════════════════════════════════════════════

class MiniCalendarWidget extends StatefulWidget {
  final List<Task> todayTasks;
  const MiniCalendarWidget({super.key, this.todayTasks = const []});

  @override
  State<MiniCalendarWidget> createState() => _MiniCalendarWidgetState();
}

class _MiniCalendarWidgetState extends State<MiniCalendarWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _tiltCtrl;
  late final Animation<double> _tilt;

  static const _restAngle = -0.06; // subtle tilt — like placed on a desk
  static const _pressAngle = -0.01; // nearly straightens when pressed

  @override
  void initState() {
    super.initState();
    _tiltCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _tilt = Tween<double>(begin: _restAngle, end: _pressAngle)
        .animate(CurvedAnimation(parent: _tiltCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _tiltCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calState = CalendarStateInherited.of(context);
    final now = DateTime.now();
    final todayEvent = calState.eventFor(now);

    return GestureDetector(
      onTapDown: (_) => _tiltCtrl.forward(),
      onTapUp: (_) => _tiltCtrl.reverse(),
      onTapCancel: () => _tiltCtrl.reverse(),
      onTap: () => _openFullCalendar(context),
      child: AnimatedBuilder(
        animation: _tilt,
        builder: (context, child) => Transform.rotate(angle: _tilt.value, child: child),
        child: Container(
          width: 115,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7A4F2D), Color(0xFF4A2E14)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4A2E14).withAlpha(100),
                blurRadius: 16,
                offset: const Offset(4, 8),
              ),
              BoxShadow(
                color: Colors.white.withAlpha(30),
                blurRadius: 2,
                offset: const Offset(-1, -1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Month name — big serif like reference
              Text(
                _monthName(now.month).toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: CeladonColors.calCream,
                  letterSpacing: 2.5,
                ),
              ),
              const SizedBox(height: 6),
              // Mini month grid
              _MiniMonthGrid(now: now, calState: calState),
              const SizedBox(height: 8),
              // Today's date big
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${now.day}',
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _weekdayShort(now.weekday),
                          style: const TextStyle(
                            fontSize: 8,
                            color: CeladonColors.calCream,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        if (todayEvent != null)
                          Text(
                            todayEvent.label,
                            style: TextStyle(
                              fontSize: 7,
                              color: todayEvent.color,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (widget.todayTasks.isNotEmpty)
                          Text(
                            '${widget.todayTasks.length} tasks',
                            style: const TextStyle(
                              fontSize: 7,
                              color: CeladonColors.calCream,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              // Tap hint
              const Text(
                'tap to open',
                style: TextStyle(
                  fontSize: 7,
                  color: CeladonColors.calCream,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFullCalendar(BuildContext context) {
    // Capture calState BEFORE the dialog opens — the dialog is pushed onto a
    // new Navigator route above CalendarStateInherited, so InheritedWidget
    // lookup would fail inside the modal.
    final calState = CalendarStateInherited.of(context);
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Calendar',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (ctx, anim, __) => FullCalendarModal(calState: calState),
      transitionBuilder: (ctx, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
        return ScaleTransition(scale: curved, child: child);
      },
    );
  }

  String _monthName(int m) =>
      ['', 'January', 'February', 'March', 'April', 'May', 'June',
       'July', 'August', 'September', 'October', 'November', 'December'][m];
  String _weekdayShort(int d) =>
      ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d];
}

class _MiniMonthGrid extends StatelessWidget {
  final DateTime now;
  final CalendarState calState;
  const _MiniMonthGrid({required this.now, required this.calState});

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(now.year, now.month, 1);
    // offset: Mon=0 ... Sun=6
    int offset = firstDay.weekday - 1;
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      children: [
        // Day labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: dayLabels.map((l) => SizedBox(
            width: 13,
            child: Text(l,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 6.5, color: CeladonColors.calCream, fontWeight: FontWeight.w600)),
          )).toList(),
        ),
        Container(height: 0.5, color: CeladonColors.calCream.withAlpha(80), margin: const EdgeInsets.symmetric(vertical: 3)),
        // Day cells
        ...() {
          final totalCells = offset + daysInMonth;
          final rows = (totalCells / 7).ceil();
          return List.generate(rows, (row) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (col) {
                final cellIndex = row * 7 + col;
                final dayNum = cellIndex - offset + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return const SizedBox(width: 13, height: 11);
                }
                final isToday = dayNum == now.day;
                final d = DateTime(now.year, now.month, dayNum);
                final event = calState.eventFor(d);

                return _MiniDayCell(
                  dayNum: dayNum,
                  isToday: isToday,
                  event: event,
                );
              }),
            );
          });
        }(),
      ],
    );
  }
}

// ── Mini calendar day cell with hover glow
class _MiniDayCell extends StatefulWidget {
  final int dayNum;
  final bool isToday;
  final DayEvent? event;
  const _MiniDayCell({required this.dayNum, required this.isToday, required this.event});

  @override
  State<_MiniDayCell> createState() => _MiniDayCellState();
}

class _MiniDayCellState extends State<_MiniDayCell> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scale = Tween<double>(begin: 1.0, end: 1.45)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) { setState(() => _hovered = true); _ctrl.forward(); },
      onExit:  (_) { setState(() => _hovered = false); _ctrl.reverse(); },
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
        child: SizedBox(
          width: 13,
          height: 13,
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.isToday)
                  Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                      color: _hovered ? Colors.white : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: _hovered
                          ? [BoxShadow(color: Colors.white.withAlpha(160), blurRadius: 6)]
                          : null,
                    ),
                  )
                else if (widget.event != null)
                  Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                      color: widget.event!.color.withAlpha(_hovered ? 230 : 180),
                      shape: BoxShape.circle,
                      boxShadow: _hovered
                          ? [BoxShadow(color: widget.event!.color.withAlpha(140), blurRadius: 5)]
                          : null,
                    ),
                  )
                else if (_hovered)
                  Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      shape: BoxShape.circle,
                    ),
                  ),
                Text(
                  '${widget.dayNum}',
                  style: TextStyle(
                    fontSize: 6.5,
                    fontWeight: widget.isToday ? FontWeight.w800 : FontWeight.w400,
                    color: widget.isToday
                        ? const Color(0xFF4A2E14)
                        : widget.event != null
                            ? Colors.white
                            : CeladonColors.calCream,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
