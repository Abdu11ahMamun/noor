/// Pure date helpers for streak computation. No DB access, no side effects.
///
/// Streak semantics (master spec Part 3, "mercy rule"; TRACKER C.3):
/// - A calendar day counts toward the streak if it has at least one session.
/// - ONE missed day between two active days does NOT break the chain — the
///   streak pauses and continues when the user returns. The missed day itself
///   never adds to the count.
/// - TWO or more consecutive missed days break the chain (streak resets to 0).
/// - Relative to "today": the streak is alive if the last active day is today
///   or yesterday; paused if it was the day before yesterday (yesterday was
///   missed, today is still in progress); reset only when two FULL days have
///   been missed (last activity 3+ days ago).
library;

/// Strips the time component, keeping the local calendar date.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole calendar days from [from] to [to] (positive when [to] is later).
/// Computed via UTC midnights so results are immune to offset shifts.
int daysBetween(DateTime from, DateTime to) =>
    _utcDate(to).difference(_utcDate(from)).inDays;

/// Calendar date as UTC midnight — makes day arithmetic exact.
DateTime _utcDate(DateTime d) => DateTime.utc(d.year, d.month, d.day);

enum StreakStatus {
  /// Last activity was today or yesterday — the chain is healthy.
  active,

  /// Yesterday was missed (last activity two days ago). The flame greys out
  /// but the count is retained: returning today continues the chain.
  paused,

  /// Two or more full days missed — streak is 0.
  broken,
}

/// Current streak length given the set of days with activity.
///
/// [activityDays] may contain duplicates and any time-of-day; only the
/// calendar date matters. Days after [today] are ignored.
int computeStreak(Iterable<DateTime> activityDays, DateTime today) {
  final t = _utcDate(today);
  final days = activityDays
      .map(_utcDate)
      .where((d) => !d.isAfter(t))
      .toSet()
      .toList()
    ..sort();
  if (days.isEmpty) return 0;

  // Two full missed days (yesterday + the day before) → reset.
  if (t.difference(days.last).inDays >= 3) return 0;

  // Walk backward through active days. A gap of 1 is consecutive days; a gap
  // of 2 bridges exactly one missed day (mercy). A gap of 3+ breaks the chain.
  var streak = 1;
  for (var i = days.length - 1; i > 0; i--) {
    if (days[i].difference(days[i - 1]).inDays <= 2) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}

/// Health of the streak relative to [today]. See [StreakStatus].
StreakStatus streakStatus(Iterable<DateTime> activityDays, DateTime today) {
  final t = _utcDate(today);
  final days = activityDays
      .map(_utcDate)
      .where((d) => !d.isAfter(t))
      .toSet()
      .toList()
    ..sort();
  if (days.isEmpty) return StreakStatus.broken;

  final gap = t.difference(days.last).inDays;
  if (gap >= 3) return StreakStatus.broken;
  if (gap == 2) return StreakStatus.paused;
  return StreakStatus.active;
}
