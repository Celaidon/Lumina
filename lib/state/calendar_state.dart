import 'package:flutter/material.dart';

import '../models/day_event.dart';
import '../services/db_service.dart';

// ─── CALENDAR STATE (shared across screens) ──────────────────────────────────

class CalendarState extends ChangeNotifier {
  final Map<String, DayEvent> _events = {};
  DateTime _focusedMonth = DateTime.now();

  String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  DayEvent? eventFor(DateTime d) => _events[_key(d)];

  void setEvent(DateTime d, DayEvent event) {
    final k = _key(d);
    _events[k] = event;
    notifyListeners();
    // Persist to Firestore (fire-and-forget)
    DbService.saveCalendarEvent(k, {
      'key': k,
      'type': event.type.index,
      'customLabel': event.customLabel,
    }).catchError((_) {});
  }

  void clearEvent(DateTime d) {
    final k = _key(d);
    _events.remove(k);
    notifyListeners();
    DbService.deleteCalendarEvent(k).catchError((_) {});
  }

  DateTime get focusedMonth => _focusedMonth;
  void setFocusedMonth(DateTime m) {
    _focusedMonth = m;
    notifyListeners();
  }

  /// Load all events from Firestore for this user.
  Future<void> loadFromFirestore() async {
    try {
      final raw = await DbService.loadCalendarEvents();
      for (final m in raw) {
        final k = m['key'] as String;
        final type = DayType.values[(m['type'] as int?) ?? 0];
        final label = m['customLabel'] as String?;
        _events[k] = DayEvent(type: type, customLabel: label);
      }
      notifyListeners();
    } catch (_) {}
  }
}

class CalendarStateInherited extends InheritedNotifier<CalendarState> {
  const CalendarStateInherited({super.key, required CalendarState state, required super.child})
      : super(notifier: state);

  static CalendarState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CalendarStateInherited>()!.notifier!;
  }
}

/// Provides a fresh [CalendarState] to its [child] subtree, loading events
/// from Firestore on init. Renamed from the original private
/// `_CalendarStateProvider` so it can be shared across files.
class CalendarStateProvider extends StatefulWidget {
  final Widget child;
  const CalendarStateProvider({super.key, required this.child});

  @override
  State<CalendarStateProvider> createState() => _CalendarStateProviderState();
}

class _CalendarStateProviderState extends State<CalendarStateProvider> {
  final CalendarState _state = CalendarState();

  @override
  void initState() {
    super.initState();
    // Load calendar events from Firestore for the current user
    _state.loadFromFirestore();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CalendarStateInherited(state: _state, child: widget.child);
  }
}
