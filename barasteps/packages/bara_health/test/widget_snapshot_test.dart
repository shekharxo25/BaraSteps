import 'dart:convert';
import 'dart:io';

import 'package:bara_health/bara_health.dart';
import 'package:flutter_test/flutter_test.dart';

/// A bara_domain v1 snapshot (same shape as test_vectors/widget_snapshot.json).
Map<String, Object?> _snap({
  String day = '2026-11-26',
  int steps = 3999,
  int goal = 8000,
  int streak = 12,
  int journey = 20000,
  int journeyLength = 50000,
  int? nextStopAt = 25000,
  String pose = 'walking',
}) => {
  'v': 1,
  'day': day,
  'zone': 'Europe/London',
  'steps': steps,
  'distance': steps * 0.75,
  'goal': goal,
  'qualifyAt': (goal + 1) ~/ 2,
  'streakBeforeToday': streak,
  'journeyStepsBeforeToday': journey,
  'journeyLength': journeyLength,
  'nextStopAt': nextStopAt,
  'nextStopName': nextStopAt == null ? null : 'Clover Hill',
  'baraPose': pose,
  'updatedAt': '2026-11-26T14:03:00Z',
};

final _now = DateTime.utc(2026, 11, 26, 16, 5, 9, 450);

Map<String, Object?>? _apply(
  Map<String, Object?> json, {
  String day = '2026-11-26',
  int steps = 4100,
  double distance = 3000,
}) => SnapshotPatch.applyTotals(
  json,
  day: day,
  zone: 'Asia/Kolkata',
  steps: steps,
  distance: distance,
  now: _now,
);

void main() {
  group('SnapshotPatch.applyTotals', () {
    test('same day: updates only owned keys, keeps the rest', () {
      final before = _snap();
      final after = _apply(before)!;
      expect(after.keys.toSet(), before.keys.toSet());
      for (final key in before.keys) {
        if (!SnapshotPatch.ownedKeys.contains(key)) {
          expect(after[key], before[key], reason: key);
        }
      }
      expect(after['steps'], 4100);
      expect(after['distance'], 3000.0);
      expect(after['zone'], 'Asia/Kolkata');
      expect(after['updatedAt'], '2026-11-26T16:05:09Z');
      expect(after['baraPose'], 'walking');
      expect(after['streakBeforeToday'], 12);
    });

    test('keeps keys it does not know (forward compatible)', () {
      final after = _apply(_snap()..['futureField'] = 'x')!;
      expect(after['futureField'], 'x');
    });

    test('reaching the goal switches pose to goalReached', () {
      expect(_apply(_snap(), steps: 8000)!['baraPose'], 'goalReached');
    });

    test('rollover from a qualifying yesterday grows streak and journey', () {
      final after = _apply(
        _snap(day: '2026-11-25', steps: 4000),
        steps: 0,
        distance: 0,
      )!;
      expect(after['day'], '2026-11-26');
      expect(after['streakBeforeToday'], 13);
      expect(after['journeyStepsBeforeToday'], 24000);
      expect(after['baraPose'], 'resting');
    });

    test('rollover from a non-qualifying day leaves the streak (cozy)', () {
      final after = _apply(
        _snap(day: '2026-11-25', steps: 3999),
        steps: 0,
        distance: 0,
      )!;
      expect(after['streakBeforeToday'], 12);
      expect(after['journeyStepsBeforeToday'], 23999);
    });

    test('rollover without an active journey keeps journey steps at 0', () {
      final after = _apply(
        _snap(day: '2026-11-25', journey: 0, journeyLength: 0),
        steps: 0,
        distance: 0,
      )!;
      expect(after['journeyStepsBeforeToday'], 0);
    });

    test('a gap of several days adds nothing', () {
      final after = _apply(_snap(day: '2026-11-20', steps: 9000))!;
      expect(after['streakBeforeToday'], 12);
      expect(after['journeyStepsBeforeToday'], 20000);
    });

    test('refuses other versions and malformed snapshots', () {
      expect(_apply(_snap()..['v'] = 2), isNull);
      expect(_apply(_snap()..remove('v')), isNull);
      expect(_apply(_snap()..['steps'] = '10'), isNull);
      expect(_apply(_snap()..remove('journeyLength')), isNull);
    });
  });

  group('SnapshotPatch.shouldReload', () {
    test('first write and day change always reload', () {
      expect(SnapshotPatch.shouldReload(null, _snap()), isTrue);
      expect(
        SnapshotPatch.shouldReload(_snap(), _snap(day: '2026-11-27')),
        isTrue,
      );
    });

    test('small step changes do not reload; 50 or more do', () {
      expect(
        SnapshotPatch.shouldReload(_snap(steps: 1000), _snap(steps: 1049)),
        isFalse,
      );
      expect(
        SnapshotPatch.shouldReload(_snap(steps: 1000), _snap(steps: 1050)),
        isTrue,
      );
      expect(
        SnapshotPatch.shouldReload(
          _snap(steps: 1000),
          _snap(steps: 1020),
          stepDelta: 10,
        ),
        isTrue,
      );
    });

    test('crossing qualifyAt, goal or the next stop reloads', () {
      expect(
        SnapshotPatch.shouldReload(_snap(steps: 3999), _snap(steps: 4000)),
        isTrue,
      );
      expect(
        SnapshotPatch.shouldReload(_snap(steps: 7990), _snap(steps: 8001)),
        isTrue,
      );
      expect(
        SnapshotPatch.shouldReload(
          _snap(steps: 4990, journey: 20000, goal: 20000),
          _snap(steps: 5001, journey: 20000, goal: 20000),
        ),
        isTrue,
      );
    });

    test('a pose change reloads', () {
      expect(
        SnapshotPatch.shouldReload(_snap(), _snap(pose: 'sleepy')),
        isTrue,
      );
    });
  });

  test('updatedAt is UTC whole seconds with a Z', () {
    expect(
      SnapshotPatch.formatUpdatedAt(DateTime.utc(2026, 1, 2, 3, 4, 5, 999)),
      '2026-01-02T03:04:05Z',
    );
  });

  // Cross-check against the shared vectors owned by bara_domain.
  final vectors = File('../../test_vectors/widget_snapshot.json');
  group('test_vectors/widget_snapshot.json', () {
    final cases = vectors.existsSync()
        ? ((jsonDecode(vectors.readAsStringSync()) as Map<String, Object?>)['cases']!
                  as List<Object?>)
              .cast<Map<String, Object?>>()
        : const <Map<String, Object?>>[];

    for (final c in cases) {
      final snapshot =
          (c['input']! as Map<String, Object?>)['snapshot']!
              as Map<String, Object?>;
      final expected = c['expected']! as Map<String, Object?>;
      final valid = expected.containsKey('streakIncludingToday');
      if (!valid) {
        final error = expected['error'];
        if (error == 'unsupported_version' ||
            const [
              'invalid_field:steps',
            ].contains(error)) {
          test('${c['name']}: writer refuses to patch', () {
            expect(_apply(snapshot, day: snapshot['day']! as String), isNull);
          });
        }
        continue;
      }
      test('${c['name']}: same-day patch keeps the schema', () {
        final day = snapshot['day']! as String;
        final patched = _apply(snapshot, day: day, steps: 1, distance: 1)!;
        expect(patched.keys.toSet(), snapshot.keys.toSet());
        expect(patched['v'], 1);
        expect(patched['qualifyAt'], snapshot['qualifyAt']);
        expect(
          DateTime.parse(patched['updatedAt']! as String).isUtc,
          isTrue,
        );
      });
    }

    test('vectors file is present', () {
      expect(cases, isNotEmpty);
    }, skip: vectors.existsSync() ? false : 'bara_domain vectors not found');
  });

  test('store constants match the native code', () {
    expect(WidgetSnapshotStore.key, 'bara.widgetSnapshot');
    expect(WidgetSnapshotStore.androidPreferencesName, 'HomeWidgetPreferences');
    expect(WidgetSnapshotStore.iosAppGroupInfoKey, 'BaraAppGroup');
  });
}
