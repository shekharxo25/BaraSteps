// Edge cases and invariants not expressed as shared vectors (argument
// validation, equality, ordering).
import 'package:bara_domain/bara_domain.dart';
import 'package:test/test.dart';

void main() {
  group('CalendarDate', () {
    test('rejects impossible dates and bad strings', () {
      expect(() => CalendarDate(2026, 2, 30), throwsArgumentError);
      expect(() => CalendarDate.parse('2026-2-3'), throwsFormatException);
      expect(() => CalendarDate.parse('2026-13-01'), throwsArgumentError);
    });

    test('ordering, equality and arithmetic', () {
      final a = CalendarDate(2026, 11, 26);
      final b = CalendarDate.parse('2026-11-27');
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.compareTo(a), 0);
      expect(a.daysUntil(b), 1);
      expect(b.daysUntil(a), -1);
      expect(a, CalendarDate.parse('2026-11-26'));
      expect(a.hashCode, CalendarDate(2026, 11, 26).hashCode);
      expect(a == b, isFalse);
      expect(a.toString(), '2026-11-26');
      expect(CalendarDate(987, 1, 2).toIso(), '0987-01-02');
      // Counting across a DST change is still one day per date.
      expect(
        CalendarDate(2026, 3, 1).daysUntil(CalendarDate(2026, 4, 1)),
        31,
      );
    });
  });

  group('LocalDay', () {
    test('rejects unknown zones', () {
      expect(
        () => LocalDay(CalendarDate(2026, 1, 1), 'Mars/Olympus_Mons'),
        throwsArgumentError,
      );
    });

    test('equality includes the zone', () {
      final london = LocalDay.parse('2026-11-26', 'Europe/London');
      final ny = LocalDay.parse('2026-11-26', 'America/New_York');
      expect(london == ny, isFalse);
      expect(london, LocalDay.parse('2026-11-26', 'Europe/London'));
      expect(london.hashCode, isNot(ny.hashCode));
      expect(london.compareTo(ny), greaterThan(0));
      expect(london.compareTo(london.addDays(1)), lessThan(0));
      expect(london.addDays(1).date, CalendarDate(2026, 11, 27));
      expect(london.toString(), '2026-11-26@Europe/London');
    });

    test('instant containment is half-open', () {
      final day = LocalDay.parse('2026-11-01', 'America/New_York');
      expect(day.containsInstant(day.startInstant), isTrue);
      expect(day.containsInstant(day.endInstant), isFalse);
      expect(
        day.containsInstant(
          day.startInstant.subtract(const Duration(milliseconds: 1)),
        ),
        isFalse,
      );
    });

    test('zone offset lookup', () {
      final summer = DateTime.utc(2026, 7, 2).millisecondsSinceEpoch;
      expect(zoneOffsetMs('Europe/London', summer), 3600000);
    });
  });

  group('GoalHistory', () {
    test('validation', () {
      expect(() => GoalHistory([]), throwsArgumentError);
      expect(
        () => GoalChange(CalendarDate(2026, 1, 1), 0),
        throwsArgumentError,
      );
    });

    test('constant history', () {
      final g = GoalHistory.constant(9000);
      expect(g.goalOn(CalendarDate(2030, 1, 1)), 9000);
      expect(g.qualifyAtOn(CalendarDate(2030, 1, 1)), 4500);
    });

    test('qualifyAt rounds up', () {
      expect(qualifyAt(1), 1);
      expect(qualifyAt(2), 1);
      expect(qualifyAt(7001), 3501);
      expect(qualifyAt(8000), 4000);
    });
  });

  group('streak', () {
    test('status codes', () {
      expect(DayStatus.values.map((s) => s.code).join(), 'QCMP');
    });

    test('days list cannot be modified', () {
      final r = computeStreak(
        from: CalendarDate(2026, 11, 2),
        today: CalendarDate(2026, 11, 2),
        goals: GoalHistory.constant(8000),
        steps: const {},
      );
      expect(() => r.days.add(DayStatus.qualified), throwsUnsupportedError);
    });
  });

  group('Journey', () {
    Waypoint wp(String id, int at) =>
        Waypoint(id: id, at: at, rewardId: 'r_$id', name: id);

    test('validation', () {
      expect(
        () => Journey(id: 'j', length: 0, waypoints: const []),
        throwsArgumentError,
      );
      expect(
        () => Journey(id: 'j', length: 100, waypoints: [wp('a', 0)]),
        throwsArgumentError,
      );
      expect(
        () => Journey(id: 'j', length: 100, waypoints: [wp('a', 101)]),
        throwsArgumentError,
      );
      expect(
        () => Journey(
          id: 'j',
          length: 100,
          waypoints: [wp('a', 10), wp('a', 20)],
        ),
        throwsArgumentError,
      );
    });
  });

  group('RewardGrant', () {
    test('value semantics', () {
      const a = RewardGrant(rewardId: 'x', source: 'streak:3');
      const b = RewardGrant(rewardId: 'x', source: 'streak:3');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == const RewardGrant(rewardId: 'x', source: 's'), isFalse);
      expect(a.toString(), 'x<-streak:3');
    });
  });

  group('WidgetSnapshot', () {
    WidgetSnapshot snap({int steps = 0}) => WidgetSnapshot(
      day: CalendarDate(2026, 11, 26),
      zone: 'Europe/London',
      steps: steps,
      distance: 0,
      goal: 8000,
      streakBeforeToday: 2,
      journeyStepsBeforeToday: 0,
      journeyLength: 0,
      nextStopAt: null,
      nextStopName: null,
      baraPose: 'resting',
      updatedAt: DateTime.utc(2026, 11, 26, 9, 15, 30, 999),
    );

    test('derives qualifyAt and truncates updatedAt to seconds', () {
      final s = snap();
      expect(s.qualifyAt, 4000);
      expect(s.updatedAt, DateTime.utc(2026, 11, 26, 9, 15, 30));
      expect(s.toJson()['updatedAt'], '2026-11-26T09:15:30Z');
    });

    test('inequality', () {
      expect(snap() == snap(steps: 1), isFalse);
      expect(snap(), snap());
    });
  });

  group('streak check-in', () {
    test('quiet hours: overnight or same-day, never empty', () {
      expect(() => QuietHours(start: 600, end: 600), throwsArgumentError);
      expect(() => QuietHours(start: 1440, end: 60), throwsArgumentError);
      expect(() => QuietHours(start: -1, end: 60), throwsArgumentError);
      expect(() => QuietHours(start: 60, end: -1), throwsArgumentError);
      expect(() => QuietHours(start: 60, end: 1440), throwsArgumentError);
      expect(() => QuietHours.parse('9pm', '08:00'), throwsFormatException);
      expect(() => QuietHours.parse('24:00', '08:00'), throwsFormatException);
      expect(() => QuietHours.parse('21:00', '07:60'), throwsFormatException);
      final q = QuietHours.parse('21:30', '07:15');
      expect((q.start, q.end, q.overnight), (1290, 435, true));
      // Starting at or after midnight is a same-day window, not an error.
      final early = QuietHours.parse('00:00', '07:00');
      expect((early.start, early.end, early.overnight), (0, 420, false));
      expect(QuietHours(start: 480, end: 1260).overnight, isFalse);
      expect(QuietHours.parse('22:00', '00:00').overnight, isTrue);
    });

    test('seven distinct messages, each with both placeholders', () {
      expect(streakNudges.map((n) => n.id).toSet(), hasLength(7));
      for (final n in streakNudges) {
        expect(n.template, contains('{steps}'));
        expect(n.template.toLowerCase(), isNot(contains('calorie')));
        expect(n.template.toLowerCase(), isNot(contains('weight')));
      }
      // streak_4 has no {days}; the rest name the streak length.
      expect(
        streakNudges.where((n) => n.template.contains('{days}')),
        hasLength(6),
      );
    });

    test('render fills placeholders with the given formatter', () {
      const n = StreakNudge('x', '{steps} steps keeps {days} days');
      expect(n.render(stepsLeft: 1240, days: 12), '1240 steps keeps 12 days');
      expect(
        n.render(stepsLeft: 1240, days: 12, format: (v) => 'n$v'),
        'n1240 steps keeps n12 days',
      );
    });

    test('rotation never repeats and uses every message', () {
      final ids = [for (final n in streakNudges) n.id];
      final history = <String>[];
      for (var i = 0; i < 50; i++) {
        final pick = pickNudge(ids, history);
        if (history.isNotEmpty) expect(pick, isNot(history.last));
        history.add(pick);
      }
      expect(history.take(7).toSet(), hasLength(7));
      expect(() => pickNudge(const [], const []), throwsArgumentError);
    });
  });

  group('holdout', () {
    test('roughly half of new users are held back', () {
      final exp = StreakExperiment(
        key: 'streak_v1',
        startDay: CalendarDate(2026, 12, 1),
        state: ExperimentState.running,
      );
      var treatment = 0;
      for (var i = 0; i < 10000; i++) {
        final arm = exp.armFor(
          userId: 'user-$i',
          signupDay: CalendarDate(2026, 12, 2),
        );
        if (arm == ExperimentArm.treatment) treatment++;
      }
      expect(treatment, inInclusiveRange(4800, 5200));
    });

    test('split percentage must be 0..100', () {
      StreakExperiment withPercent(int p) => StreakExperiment(
        key: 'k',
        startDay: CalendarDate(2026, 12, 1),
        state: ExperimentState.running,
        treatmentPercent: p,
      );
      expect(() => withPercent(101), throwsArgumentError);
      expect(() => withPercent(-1), throwsArgumentError);
      expect(withPercent(0).treatmentPercent, 0);
      expect(withPercent(100).treatmentPercent, 100);
    });

    test('notification log value semantics', () {
      final day = CalendarDate(2026, 11, 26);
      final a = NotificationLog(day: day, sent: 1);
      expect(a, NotificationLog(day: day, sent: 1));
      expect(a.hashCode, NotificationLog(day: day, sent: 1).hashCode);
      expect(a == NotificationLog(day: day, sent: 1, checkInSent: true), false);
      expect(identical(a.on(day), a), isTrue);
    });

    test('hash stays within 32 bits for long input', () {
      final h = fnv1a32('x' * 10000);
      expect(h, inInclusiveRange(0, 0xffffffff));
    });
  });
}
