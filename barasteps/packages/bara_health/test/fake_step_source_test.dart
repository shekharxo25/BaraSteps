import 'package:bara_health/bara_health.dart';
import 'package:bara_health/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 26, 15, 30);
  FakeStepSource fake(FakeHealthScenario s, {Map<String, int>? steps}) =>
      FakeStepSource(scenario: s, clock: () => now, stepsByDay: steps);

  test('granted: today and 30-day backfill come from the health store', () async {
    final source = fake(
      FakeHealthScenario.granted,
      steps: {'2026-11-26': 6420, '2026-10-28': 100},
    );
    final today = await source.todayTotals();
    expect(today.day, '2026-11-26');
    expect(today.steps, 6420);
    expect(today.distanceMeters, closeTo(4815, 0.1));
    expect(today.source, TotalsSource.healthStore);
    expect(today.suspectedDenied, isFalse);

    final days = await source.dailyTotals(
      BaraDay.add(source.today, -29),
      source.today,
    );
    expect(days, hasLength(30));
    expect(days.first.day, '2026-10-28');
    expect(days.first.steps, 100);
    expect(days.last.steps, 6420);
  });

  test('denied: permissions denied, fallback to step counter', () async {
    final source = fake(FakeHealthScenario.denied, steps: {'2026-11-26': 900});
    final auth = await source.requestAuthorization();
    expect(source.authorizationRequests, 1);
    expect(auth.steps, PermissionState.denied);
    expect((await source.todayTotals()).source, TotalsSource.stepCounter);
    expect(
      await source.enableBackgroundUpdates(
        BackgroundConfig(strideMeters: 0.7, reloadStepDelta: 50),
      ),
      isFalse,
    );
  });

  test('partial: steps only, distance estimated, no background read', () async {
    final source = fake(FakeHealthScenario.partial);
    final auth = await source.authorizationStatus();
    expect(auth.steps, PermissionState.granted);
    expect(auth.distance, PermissionState.denied);
    expect((await source.availability()).backgroundReadSupported, isFalse);
    expect((await source.todayTotals()).distanceEstimated, isTrue);
  });

  test('zero-but-pedometer flags suspected denial', () async {
    final source = fake(
      FakeHealthScenario.zeroButPedometer,
      steps: {'2026-11-26': 1200},
    );
    expect(
      (await source.authorizationStatus()).steps,
      PermissionState.unknown,
    );
    final today = await source.todayTotals();
    expect(today.suspectedDenied, isTrue);
    expect(today.source, TotalsSource.pedometer);
  });

  test('locked device: reads throw healthLocked, refresh keeps snapshot', () async {
    final source = fake(FakeHealthScenario.lockedDevice);
    await expectLater(
      source.todayTotals(),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          BaraHealthErrorCodes.healthLocked,
        ),
      ),
    );
    final events = <BackgroundRefreshEvent>[];
    final sub = source.backgroundRefreshes.listen(events.add);
    await source.emitBackgroundRefresh();
    await pumpEventQueue();
    expect(events.single.healthLocked, isTrue);
    expect(events.single.today, isNull);
    expect(events.single.snapshotWritten, isFalse);
    await sub.cancel();
  });

  test('needs install: availability and install intent', () async {
    final source = fake(FakeHealthScenario.needsInstall);
    expect(
      (await source.availability()).status,
      HealthAvailability.needsInstall,
    );
    expect(await source.openInstallOrUpdate(), isTrue);
  });

  test('hourly buckets: 24 normally, sum to the day total', () async {
    final source = fake(FakeHealthScenario.granted, steps: {'2026-11-26': 2401});
    final hours = await source.hourlySteps('2026-11-26');
    expect(hours, hasLength(24));
    expect(hours.fold<int>(0, (a, h) => a + h.steps), 2401);
  });

  test('live walk: start, samples, stop', () async {
    final source = fake(FakeHealthScenario.granted);
    final samples = <LiveWalkSample>[];
    final sub = source.liveWalkUpdates.listen(samples.add);
    expect(source.isWalking, isFalse);
    await source.startLiveWalk(
      LiveWalkOptions(
        strideMeters: 0.75,
        notificationTitle: 'Walking with Bara',
        notificationText: 'Tap to return',
      ),
    );
    expect(source.isWalking, isTrue);
    source
      ..emitWalkSteps(10)
      ..emitWalkSteps(25);
    await pumpEventQueue();
    expect(samples.map((s) => s.steps), [10, 25]);
    final last = await source.stopLiveWalk();
    expect(last?.steps, 25);
    expect(await source.stopLiveWalk(), isNull);
    expect(() => source.emitWalkSteps(1), throwsStateError);
    await sub.cancel();
    await source.dispose();
  });

  test('reversed range throws', () {
    final source = fake(FakeHealthScenario.granted);
    expect(
      () => source.dailyTotals('2026-11-26', '2026-11-01'),
      throwsArgumentError,
    );
  });
}
