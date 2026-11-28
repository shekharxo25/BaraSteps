import 'dart:async';

import 'package:flutter/services.dart';

import 'day.dart';
import 'messages.g.dart';
import 'step_source.dart';

/// Canned health situations from plan section 11.
enum FakeHealthScenario {
  /// Everything granted, data present.
  granted,

  /// User declined. Android reports denied; iOS can't tell (unknown).
  denied,

  /// Steps granted, distance and background read declined (Android).
  partial,

  /// iPhone and Watch both recorded; the store already deduplicated.
  watchAndPhone,

  /// iOS hides read denial: HealthKit returns 0 while CMPedometer has steps.
  zeroButPedometer,

  /// Phone locked: health store unreadable, reads throw a
  /// `PlatformException` with code [BaraHealthErrorCodes.healthLocked].
  lockedDevice,

  /// Android 9–13 without Health Connect installed.
  needsInstall,
}

/// In-memory [StepSource] for tests and previews.
class FakeStepSource implements StepSource {
  FakeStepSource({
    this.scenario = FakeHealthScenario.granted,
    DateTime Function()? clock,
    this.timeZone = 'Europe/London',
    this.strideMeters = 0.75,
    Map<String, int>? stepsByDay,
  }) : _clock = clock ?? DateTime.now,
       stepsByDay = stepsByDay ?? {};

  FakeHealthScenario scenario;
  final String timeZone;
  final double strideMeters;

  /// Steps per `yyyy-MM-dd` day. Missing days read as 0.
  final Map<String, int> stepsByDay;
  final DateTime Function() _clock;

  final _liveWalk = StreamController<LiveWalkSample>.broadcast();
  final _refreshes = StreamController<BackgroundRefreshEvent>.broadcast();

  int authorizationRequests = 0;
  BackgroundConfig? backgroundConfig;
  LiveWalkSample? _walk;

  String get today => BaraDay.format(_clock());

  /// Whether a live walk is running.
  bool get isWalking => _walk != null;

  /// Push a live-walk sample with [steps] since the walk started.
  void emitWalkSteps(int steps) {
    final walk = _walk;
    if (walk == null) throw StateError('No live walk running');
    final now = _clock().millisecondsSinceEpoch;
    _walk = LiveWalkSample(
      startedAtEpochMs: walk.startedAtEpochMs,
      elapsedMs: now - walk.startedAtEpochMs,
      steps: steps,
      distanceMeters: steps * strideMeters,
      distanceEstimated: true,
    );
    _liveWalk.add(_walk!);
  }

  /// Simulate a native background refresh while the app is alive.
  Future<void> emitBackgroundRefresh() async {
    final locked = scenario == FakeHealthScenario.lockedDevice;
    _refreshes.add(
      BackgroundRefreshEvent(
        atEpochMs: _clock().millisecondsSinceEpoch,
        today: locked ? null : _totalsFor(today),
        snapshotWritten: !locked,
        widgetsReloaded: !locked,
        healthLocked: locked,
      ),
    );
  }

  Future<void> dispose() async {
    await _liveWalk.close();
    await _refreshes.close();
  }

  @override
  Future<AvailabilityResult> availability() async => AvailabilityResult(
    status: scenario == FakeHealthScenario.needsInstall
        ? HealthAvailability.needsInstall
        : HealthAvailability.available,
    backgroundReadSupported: scenario != FakeHealthScenario.partial,
    pedometerAvailable: true,
  );

  @override
  Future<AuthorizationResult> requestAuthorization() async {
    authorizationRequests++;
    return authorizationStatus();
  }

  @override
  Future<AuthorizationResult> authorizationStatus() async =>
      switch (scenario) {
        FakeHealthScenario.denied => AuthorizationResult(
          steps: PermissionState.denied,
          distance: PermissionState.denied,
          backgroundRead: PermissionState.denied,
          activityRecognition: PermissionState.denied,
        ),
        FakeHealthScenario.partial => AuthorizationResult(
          steps: PermissionState.granted,
          distance: PermissionState.denied,
          backgroundRead: PermissionState.denied,
          activityRecognition: PermissionState.granted,
        ),
        FakeHealthScenario.zeroButPedometer => AuthorizationResult(
          steps: PermissionState.unknown,
          distance: PermissionState.unknown,
          backgroundRead: PermissionState.granted,
          activityRecognition: PermissionState.granted,
        ),
        FakeHealthScenario.needsInstall => AuthorizationResult(
          steps: PermissionState.denied,
          distance: PermissionState.denied,
          backgroundRead: PermissionState.denied,
          activityRecognition: PermissionState.unknown,
        ),
        _ => AuthorizationResult(
          steps: PermissionState.granted,
          distance: PermissionState.granted,
          backgroundRead: PermissionState.granted,
          activityRecognition: PermissionState.granted,
        ),
      };

  @override
  Future<DayTotals> todayTotals() async => _read(today);

  @override
  Future<List<DayTotals>> dailyTotals(String fromDay, String toDay) async {
    if (fromDay.compareTo(toDay) > 0) {
      throw ArgumentError('fromDay $fromDay is after toDay $toDay');
    }
    return [for (final day in BaraDay.range(fromDay, toDay)) _read(day)];
  }

  @override
  Future<List<HourBucket>> hourlySteps(String day) async {
    _throwIfLocked();
    final start = BaraDay.parse(day);
    final end = BaraDay.parse(BaraDay.add(day, 1));
    final hours = <DateTime>[];
    // Walk real hours so DST days give 23 or 25 buckets.
    for (var t = start; t.isBefore(end); t = t.add(const Duration(hours: 1))) {
      hours.add(t);
    }
    final total = _totalsFor(day).steps;
    final per = hours.isEmpty ? 0 : total ~/ hours.length;
    final remainder = total - per * hours.length;
    return [
      for (var i = 0; i < hours.length; i++)
        HourBucket(
          startEpochMs: hours[i].millisecondsSinceEpoch,
          steps: per + (i == hours.length - 1 ? remainder : 0),
        ),
    ];
  }

  @override
  Future<void> startLiveWalk(LiveWalkOptions options) async {
    if (_walk != null) return;
    _walk = LiveWalkSample(
      startedAtEpochMs: _clock().millisecondsSinceEpoch,
      elapsedMs: 0,
      steps: 0,
      distanceMeters: 0,
      distanceEstimated: true,
    );
  }

  @override
  Future<LiveWalkSample?> stopLiveWalk() async {
    final walk = _walk;
    _walk = null;
    return walk;
  }

  @override
  Stream<LiveWalkSample> get liveWalkUpdates => _liveWalk.stream;

  @override
  Stream<BackgroundRefreshEvent> get backgroundRefreshes => _refreshes.stream;

  @override
  Future<bool> enableBackgroundUpdates(BackgroundConfig config) async {
    backgroundConfig = config;
    return scenario != FakeHealthScenario.partial &&
        scenario != FakeHealthScenario.denied;
  }

  @override
  Future<bool> openInstallOrUpdate() async =>
      scenario == FakeHealthScenario.needsInstall;

  @override
  Future<bool> openHealthSettings() async => true;

  void _throwIfLocked() {
    if (scenario == FakeHealthScenario.lockedDevice) {
      throw PlatformException(
        code: BaraHealthErrorCodes.healthLocked,
        message: 'Health data is locked',
      );
    }
  }

  DayTotals _read(String day) {
    _throwIfLocked();
    return _totalsFor(day);
  }

  DayTotals _totalsFor(String day) {
    final recorded = stepsByDay[day] ?? 0;
    DayTotals totals({
      required int steps,
      required TotalsSource source,
      bool estimated = false,
      bool suspectedDenied = false,
    }) => DayTotals(
      day: day,
      timeZone: timeZone,
      steps: steps,
      distanceMeters: steps * strideMeters,
      distanceEstimated: estimated,
      source: source,
      suspectedDenied: suspectedDenied,
    );

    return switch (scenario) {
      FakeHealthScenario.granted ||
      FakeHealthScenario.watchAndPhone => totals(
        steps: recorded,
        source: TotalsSource.healthStore,
      ),
      FakeHealthScenario.partial => totals(
        steps: recorded,
        source: TotalsSource.healthStore,
        estimated: true,
      ),
      FakeHealthScenario.zeroButPedometer => totals(
        steps: recorded,
        source: TotalsSource.pedometer,
        suspectedDenied: recorded > 0,
      ),
      FakeHealthScenario.denied ||
      FakeHealthScenario.needsInstall => totals(
        steps: recorded,
        source: TotalsSource.stepCounter,
        estimated: true,
      ),
      FakeHealthScenario.lockedDevice => totals(
        steps: recorded,
        source: TotalsSource.healthStore,
      ),
    };
  }
}
