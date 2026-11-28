import 'messages.g.dart';

/// `PlatformException.code` values the native side uses.
abstract final class BaraHealthErrorCodes {
  /// iOS errorDatabaseInaccessible: the phone is locked. Keep the last value.
  static const String healthLocked = 'healthLocked';

  /// The health store isn't available (see [StepSource.availability]).
  static const String unavailable = 'unavailable';

  /// A needed runtime permission (e.g. ACTIVITY_RECOGNITION) is missing.
  static const String notAuthorized = 'notAuthorized';

  /// Android: no foreground Activity to show the permission UI from.
  static const String noActivity = 'noActivity';

  /// A day string was not `yyyy-MM-dd`.
  static const String badDay = 'badDay';
}

/// Everything the app needs from the platform health store.
///
/// [BaraHealth] talks to HealthKit / Health Connect; `FakeStepSource`
/// (from `package:bara_health/testing.dart`) is for tests. Days are
/// `yyyy-MM-dd` strings in the device's current zone (see `BaraDay`).
abstract interface class StepSource {
  Future<AvailabilityResult> availability();

  /// Shows the platform permission UI. Call after the design's primer screen.
  Future<AuthorizationResult> requestAuthorization();

  /// Current permission state without prompting.
  Future<AuthorizationResult> authorizationStatus();

  Future<DayTotals> todayTotals();

  /// Inclusive range, oldest first (the 30-day backfill).
  Future<List<DayTotals>> dailyTotals(String fromDay, String toDay);

  /// Hourly buckets for [day]; 23 or 25 on DST days.
  Future<List<HourBucket>> hourlySteps(String day);

  Future<void> startLiveWalk(LiveWalkOptions options);

  /// Returns the final sample, or null if no walk was running.
  Future<LiveWalkSample?> stopLiveWalk();

  /// Samples while a live walk runs.
  Stream<LiveWalkSample> get liveWalkUpdates;

  /// Background refreshes that ran while the app was alive.
  Stream<BackgroundRefreshEvent> get backgroundRefreshes;

  /// iOS hourly background delivery / Android 15-minute refresh.
  Future<bool> enableBackgroundUpdates(BackgroundConfig config);

  /// Android 9–13: open Play to install or update Health Connect.
  Future<bool> openInstallOrUpdate();

  /// Opens the Health app / Health Connect.
  Future<bool> openHealthSettings();
}
