import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/utils/date_utils.dart';

void main() {
  // Fixed "today" for every case: a Wednesday, mid-afternoon.
  final today = DateTime(2026, 7, 15, 14, 30);
  DateTime daysAgo(int n, {int hour = 9}) =>
      DateTime(2026, 7, 15 - n, hour); // July has 31 days; n ≤ 14 stays in July

  group('daysBetween', () {
    test('same calendar day is 0 regardless of time', () {
      expect(
        daysBetween(DateTime(2026, 7, 15, 23, 59), DateTime(2026, 7, 15, 0, 1)),
        0,
      );
    });

    test('late night to early next morning is 1 day', () {
      expect(
        daysBetween(DateTime(2026, 7, 14, 23, 59), DateTime(2026, 7, 15, 0, 1)),
        1,
      );
    });

    test('crosses month boundary correctly', () {
      expect(daysBetween(DateTime(2026, 6, 30), DateTime(2026, 7, 2)), 2);
    });
  });

  group('computeStreak — basics', () {
    test('no activity → 0', () {
      expect(computeStreak([], today), 0);
    });

    test('only today → 1', () {
      expect(computeStreak([daysAgo(0)], today), 1);
    });

    test('today and yesterday → 2', () {
      expect(computeStreak([daysAgo(1), daysAgo(0)], today), 2);
    });

    test('five consecutive days ending today → 5', () {
      expect(
        computeStreak([for (var i = 0; i < 5; i++) daysAgo(i)], today),
        5,
      );
    });

    test('duplicate entries on the same day count once', () {
      expect(
        computeStreak(
          [daysAgo(0, hour: 8), daysAgo(0, hour: 20), daysAgo(1)],
          today,
        ),
        2,
      );
    });

    test('unsorted input works', () {
      expect(
        computeStreak([daysAgo(0), daysAgo(2), daysAgo(1)], today),
        3,
      );
    });
  });

  group('computeStreak — mercy rule', () {
    test('one missed day inside the chain is bridged, not counted', () {
      // Active D-3, D-2, missed D-1, active today → 3 active days.
      expect(
        computeStreak([daysAgo(3), daysAgo(2), daysAgo(0)], today),
        3,
      );
    });

    test('multiple separate single-day gaps are each bridged', () {
      // D-6, miss, D-4, miss, D-2, miss?, today — every gap is exactly 2.
      expect(
        computeStreak([daysAgo(6), daysAgo(4), daysAgo(2), daysAgo(0)], today),
        4,
      );
    });

    test('two consecutive missed days inside history break the chain', () {
      // D-5, D-4, miss D-3 & D-2, D-1, today → only D-1 + today count.
      expect(
        computeStreak(
          [daysAgo(5), daysAgo(4), daysAgo(1), daysAgo(0)],
          today,
        ),
        2,
      );
    });
  });

  group('computeStreak — relative to today', () {
    test('last activity yesterday (today pending) keeps the streak', () {
      expect(computeStreak([daysAgo(2), daysAgo(1)], today), 2);
    });

    test('last activity 2 days ago → paused but retained', () {
      expect(computeStreak([daysAgo(3), daysAgo(2)], today), 2);
    });

    test('last activity 3 days ago → two full missed days → 0', () {
      expect(computeStreak([daysAgo(4), daysAgo(3)], today), 0);
    });

    test('future-dated activity is ignored', () {
      expect(
        computeStreak([daysAgo(0), DateTime(2026, 7, 20)], today),
        1,
      );
    });
  });

  group('computeStreak — day boundaries', () {
    test('23:59 yesterday + 00:01 today are consecutive days', () {
      expect(
        computeStreak(
          [DateTime(2026, 7, 14, 23, 59), DateTime(2026, 7, 15, 0, 1)],
          today,
        ),
        2,
      );
    });

    test('month boundary chain: June 30 + July 1 + July 2', () {
      expect(
        computeStreak(
          [DateTime(2026, 6, 30), DateTime(2026, 7, 1), DateTime(2026, 7, 2)],
          DateTime(2026, 7, 2, 10),
        ),
        3,
      );
    });
  });

  group('streakStatus', () {
    test('no activity → broken', () {
      expect(streakStatus([], today), StreakStatus.broken);
    });

    test('activity today → active', () {
      expect(streakStatus([daysAgo(0)], today), StreakStatus.active);
    });

    test('activity yesterday, none today → still active', () {
      expect(streakStatus([daysAgo(1)], today), StreakStatus.active);
    });

    test('last activity 2 days ago → paused', () {
      expect(streakStatus([daysAgo(2)], today), StreakStatus.paused);
    });

    test('last activity 3 days ago → broken', () {
      expect(streakStatus([daysAgo(3)], today), StreakStatus.broken);
    });
  });
}
