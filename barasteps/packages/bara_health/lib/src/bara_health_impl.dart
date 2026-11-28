import 'dart:async';

import 'package:flutter/services.dart';

import 'day.dart';
import 'messages.g.dart';
import 'step_source.dart';

/// [StepSource] backed by the native plugin (HealthKit / Health Connect).
class BaraHealth implements StepSource, BaraHealthEventsApi {
  /// [hostApi] and [binaryMessenger] are injectable for tests.
  BaraHealth({BaraHealthHostApi? hostApi, BinaryMessenger? binaryMessenger})
    : _host = hostApi ?? BaraHealthHostApi(binaryMessenger: binaryMessenger) {
    BaraHealthEventsApi.setUp(this, binaryMessenger: binaryMessenger);
    _messenger = binaryMessenger;
  }

  final BaraHealthHostApi _host;
  BinaryMessenger? _messenger;
  final _liveWalk = StreamController<LiveWalkSample>.broadcast();
  final _refreshes = StreamController<BackgroundRefreshEvent>.broadcast();

  /// Stops listening for native events.
  Future<void> dispose() async {
    BaraHealthEventsApi.setUp(null, binaryMessenger: _messenger);
    _messenger = null;
    await _liveWalk.close();
    await _refreshes.close();
  }

  @override
  Future<AvailabilityResult> availability() => _host.availability();

  @override
  Future<AuthorizationResult> requestAuthorization() =>
      _host.requestAuthorization();

  @override
  Future<AuthorizationResult> authorizationStatus() =>
      _host.authorizationStatus();

  @override
  Future<DayTotals> todayTotals() => _host.todayTotals();

  @override
  Future<List<DayTotals>> dailyTotals(String fromDay, String toDay) {
    // Validate before crossing the channel so bad input fails in Dart.
    BaraDay.parse(fromDay);
    BaraDay.parse(toDay);
    if (fromDay.compareTo(toDay) > 0) {
      throw ArgumentError('fromDay $fromDay is after toDay $toDay');
    }
    return _host.dailyTotals(fromDay, toDay);
  }

  @override
  Future<List<HourBucket>> hourlySteps(String day) {
    BaraDay.parse(day);
    return _host.hourlySteps(day);
  }

  @override
  Future<void> startLiveWalk(LiveWalkOptions options) =>
      _host.startLiveWalk(options);

  @override
  Future<LiveWalkSample?> stopLiveWalk() => _host.stopLiveWalk();

  @override
  Stream<LiveWalkSample> get liveWalkUpdates => _liveWalk.stream;

  @override
  Stream<BackgroundRefreshEvent> get backgroundRefreshes => _refreshes.stream;

  @override
  Future<bool> enableBackgroundUpdates(BackgroundConfig config) =>
      _host.enableBackgroundUpdates(config);

  @override
  Future<bool> openInstallOrUpdate() => _host.openInstallOrUpdate();

  @override
  Future<bool> openHealthSettings() => _host.openHealthSettings();

  // BaraHealthEventsApi (called by the native side).

  @override
  void onLiveWalkUpdate(LiveWalkSample sample) {
    if (!_liveWalk.isClosed) _liveWalk.add(sample);
  }

  @override
  void onBackgroundRefresh(BackgroundRefreshEvent event) {
    if (!_refreshes.isClosed) _refreshes.add(event);
  }
}
