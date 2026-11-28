// Runs every case in barasteps/test_vectors/*.json against bara_domain.
// The same files drive the pgTAP, Swift and Kotlin rule tests.
import 'dart:convert';
import 'dart:io';

import 'package:bara_domain/bara_domain.dart';
import 'package:test/test.dart';

typedef Json = Map<String, dynamic>;
typedef Runner = void Function(Json input, Json expected);

final Directory vectorsDir = Directory('../../test_vectors');

const Map<String, Runner> runners = {
  'local_day': runLocalDay,
  'provisional': runProvisional,
  'streak': runStreak,
  'journey': runJourney,
  'rewards': runRewards,
  'records': runRecords,
  'widget_snapshot': runWidgetSnapshot,
  'streak_risk': runStreakRisk,
  'streak_nudges': runStreakNudges,
  'notification_budget': runNotificationBudget,
  'experiment': runExperiment,
  'retention': runRetention,
  'experiment_metrics': runExperimentMetrics,
  'notification_log': runNotificationLog,
};

void main() {
  final files =
      vectorsDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('vector directory holds every suite', () {
    final suites = {
      for (final f in files)
        (jsonDecode(f.readAsStringSync()) as Json)['suite'] as String,
    };
    expect(suites, containsAll(runners.keys));
    expect(runners.keys, containsAll(suites));
  });

  for (final file in files) {
    final doc = jsonDecode(file.readAsStringSync()) as Json;
    final name = file.uri.pathSegments.last;
    group(name, () {
      test('header', () {
        expect(doc['version'], 1);
        expect(doc['description'], isA<String>());
        expect(doc['cases'], isNotEmpty);
      });
      final runner = runners[doc['suite']]!;
      for (final c in (doc['cases'] as List).cast<Json>()) {
        test(c['name'] as String, () {
          runner(c['input'] as Json, c['expected'] as Json);
        });
      }
    });
  }
}

// ---------------------------------------------------------------- helpers

CalendarDate d(Object? iso) => CalendarDate.parse(iso! as String);

DateTime instant(Object? iso) => DateTime.parse(iso! as String);

String isoInstant(DateTime t) =>
    '${t.toUtc().toIso8601String().substring(0, 19)}Z';

Map<CalendarDate, int> stepsMap(Object? json) => {
  for (final e in (json! as Json).entries) d(e.key): e.value as int,
};

GoalHistory goalHistory(Object? json) => GoalHistory([
  for (final g in (json! as List).cast<Json>())
    GoalChange(d(g['from']), g['goal'] as int),
]);

Journey journey(Object? json) {
  final j = json! as Json;
  return Journey(
    id: j['id'] as String,
    length: j['length'] as int,
    completionRewardId: j['completionRewardId'] as String?,
    waypoints: [
      for (final w in (j['waypoints'] as List).cast<Json>())
        Waypoint(
          id: w['id'] as String,
          at: w['at'] as int,
          rewardId: w['rewardId'] as String,
          name: w['name'] as String,
        ),
    ],
  );
}

// ---------------------------------------------------------------- runners

void runLocalDay(Json input, Json expected) {
  final zone = input['zone'] as String?;
  switch (input['op']) {
    case 'dayLength':
      final day = LocalDay(d(input['date']), zone!);
      expect(day.lengthMinutes, expected['minutes'], reason: 'minutes');
      expect(day.hourBucketCount, expected['buckets'], reason: 'buckets');
      expect(isoInstant(day.startInstant), expected['start'], reason: 'start');
    case 'fromInstant':
      final day = LocalDay.fromInstant(instant(input['instant']), zone!);
      expect(day.date.toIso(), expected['date']);
      expect(day.zoneId, zone);
      expect(day.containsInstant(instant(input['instant'])), isTrue);
    case 'resolveLocal':
      final t = resolveLocal(
        zone!,
        d(input['date']),
        input['hour'] as int,
        input['minute'] as int,
      );
      expect(isoInstant(t), expected['instant']);
    case 'addDays':
      expect(
        d(input['date']).addDays(input['days'] as int).toIso(),
        expected['date'],
      );
    case 'weekStart':
      final date = d(input['date']);
      expect(date.weekStart.toIso(), expected['date']);
      expect(date.isoWeekday, expected['isoWeekday']);
    default:
      fail('unknown local_day op ${input['op']}');
  }
}

void runProvisional(Json input, Json expected) {
  final day = LocalDay(d(input['day']), input['zone'] as String);
  final now = instant(input['now']);
  expect(isoInstant(finalAt(day)), expected['finalAt'], reason: 'finalAt');
  expect(isFinal(day, now), expected['final'], reason: 'final');
}

void runStreak(Json input, Json expected) {
  final result = computeStreak(
    from: d(input['from']),
    today: d(input['today']),
    goals: goalHistory(input['goalHistory']),
    steps: stepsMap(input['steps']),
  );
  expect(result.codes, expected['days'], reason: 'days');
  expect(result.current, expected['current'], reason: 'current');
  expect(result.best, expected['best'], reason: 'best');
  expect(result.cozyAvailable, expected['cozyAvailable'], reason: 'cozy');
  expect(result.saved, expected['saved'], reason: 'saved');
  expect(result.lost, expected['lost'], reason: 'lost');
}

Json? stopJson(Waypoint? w) =>
    w == null ? null : {'id': w.id, 'at': w.at, 'name': w.name};

void runJourney(Json input, Json expected) {
  final p = computeJourneyProgress(
    journey: journey(input['journey']),
    startDay: d(input['startDay']),
    today: d(input['today']),
    steps: stepsMap(input['steps']),
  );
  expect(p.rawSteps, expected['rawSteps'], reason: 'rawSteps');
  expect(p.progress, expected['progress'], reason: 'progress');
  expect(p.completed, expected['completed'], reason: 'completed');
  expect(p.reached.map((w) => w.id), expected['reached'], reason: 'reached');
  expect(stopJson(p.nextStop), expected['nextStop'], reason: 'nextStop');
  expect(p.stepsToNextStop, expected['stepsToNextStop'], reason: 'toNext');
}

void runRewards(Json input, Json expected) {
  final day = CalendarDate(2026, 1, 1);
  List<RewardGrant> compute() => computeRewardGrants(
    journeys: [
      for (final j in (input['journeys'] as List).cast<Json>())
        computeJourneyProgress(
          journey: journey(j['journey']),
          startDay: day,
          today: day,
          steps: {day: j['rawSteps'] as int},
        ),
    ],
  );
  final grants = compute();
  expect(
    [
      for (final g in grants) {'rewardId': g.rewardId, 'source': g.source},
    ],
    expected['grants'],
  );
  // Idempotent: same input, same set; granting twice adds nothing.
  expect(compute(), grants);
  final already = (input['alreadyGranted'] as List).cast<String>();
  expect(
    newGrants(grants, already).map((g) => g.rewardId),
    expected['newGrants'],
  );
  expect(newGrants(grants, grants.map((g) => g.rewardId)), isEmpty);
}

void runRecords(Json input, Json expected) {
  final r = computeRecords(
    steps: stepsMap(input['steps']),
    walks: [
      for (final w in (input['walks'] as List).cast<Json>())
        WalkSummary(
          id: w['id'] as String,
          day: d(w['day']),
          durationSec: w['durationSec'] as int,
          steps: w['steps'] as int,
        ),
    ],
  );
  final bestDay = r.bestDay;
  final bestWeek = r.bestWeek;
  expect(
    bestDay == null
        ? null
        : {'date': bestDay.date.toIso(), 'steps': bestDay.steps},
    expected['bestDay'],
  );
  expect(
    bestWeek == null
        ? null
        : {'weekStart': bestWeek.date.toIso(), 'steps': bestWeek.steps},
    expected['bestWeek'],
  );
  expect(r.longestWalk?.id, expected['longestWalk']);
}

void runWidgetSnapshot(Json input, Json expected) {
  final json = input['snapshot'] as Json;
  final error = expected['error'] as String?;
  if (error != null) {
    expect(
      () => WidgetSnapshot.fromJson(json),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'message', error),
      ),
    );
    return;
  }
  final s = WidgetSnapshot.fromJson(json);
  expect(streakIncludingToday(s), expected['streakIncludingToday']);
  expect(journeyProgress(s), expected['journeyProgress']);
  expect(s.streakOn, expected['streakOn']);
  // Canonical round trip (snapshots written before streakOn are not).
  if (json.containsKey('streakOn')) expect(s.toJson(), json);
  final again = WidgetSnapshot.fromJson(
    jsonDecode(jsonEncode(s.toJson())) as Json,
  );
  expect(again, s);
  expect(again.hashCode, s.hashCode);
}

String? isoOrNull(DateTime? t) => t == null ? null : isoInstant(t);

void runStreakRisk(Json input, Json expected) {
  final zone = input['zone'] as String;
  final today = d(input['today']);
  final streak = computeStreak(
    from: d(input['from']),
    today: today,
    goals: goalHistory(input['goalHistory']),
    steps: stepsMap(input['steps']),
  );
  final quiet = input['quiet'] as Json?;
  final risk = computeStreakRisk(
    streak: streak,
    today: LocalDay(today, zone),
    quiet: quiet == null
        ? null
        : QuietHours.parse(quiet['start'] as String, quiet['end'] as String),
  );
  expect(risk.atRisk, expected['atRisk'], reason: 'atRisk');
  expect(isoInstant(risk.deadline), expected['deadline'], reason: 'deadline');
  expect(isoOrNull(risk.windowStart), expected['windowStart'], reason: 'from');
  expect(isoOrNull(risk.windowEnd), expected['windowEnd'], reason: 'to');
  expect(
    risk.shouldNotify(instant(input['now'])),
    expected['notifyNow'],
    reason: 'notifyNow',
  );
}

void runStreakNudges(Json input, Json expected) {
  final rawCatalog = input['catalog'];
  final catalog = rawCatalog == 'default'
      ? [for (final n in streakNudges) n.id]
      : (rawCatalog as List).cast<String>();
  final history = (input['history'] as List).cast<String>();
  final pick = pickNudge(catalog, history);
  expect(pick, expected['pick']);
  if (catalog.length > 1 && history.isNotEmpty) {
    expect(pick, isNot(history.last), reason: 'never twice running');
  }
}

void runNotificationBudget(Json input, Json expected) {
  expect(
    notificationAllowed(
      kind: NotificationKind.values.byName(input['kind'] as String),
      sentToday: input['sentToday'] as int,
      riskPending: input['riskPending'] as bool,
      checkInSentToday: input['checkInSentToday'] as bool,
    ),
    expected['allowed'],
  );
}

void runExperiment(Json input, Json expected) {
  switch (input['op']) {
    case 'fnv1a32':
      expect(fnv1a32(input['text'] as String), expected['hash']);
    case 'arm':
      StreakExperiment build() => StreakExperiment(
        key: input['key'] as String,
        startDay: d(input['startDay']),
        state: ExperimentState.values.byName(input['state'] as String),
        treatmentPercent: input['treatmentPercent'] as int,
      );
      if (expected['error'] == 'invalid_treatment_percent') {
        expect(build, throwsArgumentError);
        return;
      }
      final exp = build();
      final userId = input['userId'] as String;
      final signup = d(input['signupDay']);
      expect(exp.bucketOf(userId), expected['bucket'], reason: 'bucket');
      expect(
        exp.armFor(userId: userId, signupDay: signup).name,
        expected['arm'],
        reason: 'arm',
      );
      expect(
        exp.enabledFor(userId: userId, signupDay: signup),
        expected['enabled'],
        reason: 'enabled',
      );
    default:
      fail('unknown experiment op ${input['op']}');
  }
}

void runRetention(Json input, Json expected) {
  expect(
    retainedOnDay(
      signupDay: d(input['signupDay']),
      activeDays: [for (final a in input['activeDays'] as List) d(a)],
      day: input['day'] as int,
    ),
    expected['retained'],
  );
}

Json armJson(ArmSummary s) => {
  'users': s.users,
  'retained': s.retained,
  'saved': s.streaksSaved,
  'lost': s.streaksLost,
  'notificationsOff': s.notificationsOff,
};

void runExperimentMetrics(Json input, Json expected) {
  switch (input['op']) {
    case 'notificationsOff':
      expect(
        turnedOffNotifications(
          signupDay: d(input['signupDay']),
          toggles: [
            for (final t in (input['toggles'] as List).cast<Json>())
              NotificationToggle(
                day: d(t['day']),
                channel: t['channel'] as String,
                on: t['on'] as bool,
              ),
          ],
          day: input['day'] as int,
        ),
        expected['off'],
      );
    case 'summary':
      final s = summarizeExperiment([
        for (final o in (input['outcomes'] as List).cast<Json>())
          UserOutcome(
            arm: ExperimentArm.values.byName(o['arm'] as String),
            retained: o['retained'] as bool,
            streaksSaved: o['saved'] as int,
            streaksLost: o['lost'] as int,
            notificationsOff: o['notificationsOff'] as bool,
          ),
      ]);
      expect(armJson(s.treatment), expected['treatment'], reason: 'treatment');
      expect(armJson(s.control), expected['control'], reason: 'control');
    default:
      fail('unknown experiment_metrics op ${input['op']}');
  }
}

void runNotificationLog(Json input, Json expected) {
  final l = input['log'] as Json;
  final today = d(input['today']);
  var log = NotificationLog(
    day: d(l['day']),
    sent: l['sent'] as int,
    checkInSent: l['checkInSent'] as bool,
  ).on(today);
  for (final kind in (input['record'] as List).cast<String>()) {
    log = log.record(today, NotificationKind.values.byName(kind));
  }
  expect({
    'day': log.day.toIso(),
    'sent': log.sent,
    'checkInSent': log.checkInSent,
  }, expected);
}
