// ─── DATE HELPERS ────────────────────────────────────────────────────────────

/// Returns true when [date] falls on today (or is null, meaning "today").
bool isToday(DateTime? date) {
  if (date == null) return true;
  final now = DateTime.now();
  return date.year == now.year && date.month == now.month && date.day == now.day;
}

/// Returns true when [date] falls within the current Mon–Sun week.
bool isThisWeek(DateTime? date) {
  if (date == null) return false;
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final weekStart = startOfToday.subtract(Duration(days: now.weekday - 1));
  final weekEnd = weekStart.add(const Duration(days: 7));
  return !date.isBefore(weekStart) && date.isBefore(weekEnd);
}

/// Returns true when [date] falls within the current calendar month.
bool isThisMonth(DateTime? date) {
  if (date == null) return false;
  final now = DateTime.now();
  return date.year == now.year && date.month == now.month;
}
