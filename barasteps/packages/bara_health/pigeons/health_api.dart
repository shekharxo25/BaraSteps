// Pigeon definition for the bara_health plugin.
//
// Regenerate after editing (from packages/bara_health):
//   dart run pigeon --input pigeons/health_api.dart
//
// Conventions shared by every platform:
// - A "day" is a calendar date string `yyyy-MM-dd` in the device's *current*
//   time zone. Each result carries the IANA zone that produced it.
// - Distances are metres. Instants are epoch milliseconds (UTC).
// - Health access is read-only. No location, ever.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    dartOptions: DartOptions(),
    dartPackageName: 'bara_health',
    kotlinOut:
        'android/src/main/kotlin/com/barasteps/bara_health/Messages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.barasteps.bara_health',
      errorClassName: 'BaraHealthFlutterError',
    ),
    swiftOut: 'ios/bara_health/Sources/bara_health/Messages.g.swift',
    swiftOptions: SwiftOptions(errorClassName: 'BaraHealthPigeonError'),
    copyrightHeader: 'pigeons/copyright.txt',
  ),
)
/// Whether the platform health store can be used at all.
enum HealthAvailability {
  /// HealthKit / Health Connect is usable.
  available,

  /// Android 9–13 without the Health Connect app, or an outdated provider.
  /// Call [BaraHealthHostApi.openInstallOrUpdate] to send the user to Play.
  needsInstall,

  /// The device can never provide health data (e.g. some iPads, old Android).
  notSupported,
}

/// Result of a permission request or check for one permission.
enum PermissionState {
  granted,
  denied,

  /// The platform does not reveal the answer. HealthKit never reveals read
  /// denial; use [DayTotals.suspectedDenied] as the signal instead.
  unknown,
}

/// Where a total came from.
enum TotalsSource {
  /// HealthKit statistics / Health Connect aggregate (deduplicated).
  healthStore,

  /// iOS CMPedometer (fallback when HealthKit returns nothing).
  pedometer,

  /// Android TYPE_STEP_COUNTER snapshots (fallback without Health Connect).
  stepCounter,

  /// Nothing could be read.
  none,
}

class AvailabilityResult {
  AvailabilityResult({
    required this.status,
    required this.backgroundReadSupported,
    required this.pedometerAvailable,
  });

  HealthAvailability status;

  /// iOS: always true (background delivery). Android: the
  /// READ_HEALTH_DATA_IN_BACKGROUND feature-availability check.
  bool backgroundReadSupported;

  /// CMPedometer step counting (iOS) / step-counter sensor (Android).
  bool pedometerAvailable;
}

class AuthorizationResult {
  AuthorizationResult({
    required this.steps,
    required this.distance,
    required this.backgroundRead,
    required this.activityRecognition,
  });

  PermissionState steps;
  PermissionState distance;

  /// Android READ_HEALTH_DATA_IN_BACKGROUND (denied when the feature is
  /// unavailable). iOS: granted once background delivery is enabled.
  PermissionState backgroundRead;

  /// Android ACTIVITY_RECOGNITION / iOS Motion & Fitness.
  PermissionState activityRecognition;
}

class DayTotals {
  DayTotals({
    required this.day,
    required this.timeZone,
    required this.steps,
    required this.distanceMeters,
    required this.distanceEstimated,
    required this.source,
    required this.suspectedDenied,
  });

  /// `yyyy-MM-dd` in [timeZone].
  String day;

  /// IANA zone id that produced [day].
  String timeZone;
  int steps;
  double distanceMeters;

  /// True when distance is steps × stride (Android without a Health Connect
  /// distance, or a fallback source without distance).
  bool distanceEstimated;
  TotalsSource source;

  /// iOS: HealthKit returned zero while CMPedometer saw steps, so read access
  /// was probably denied. The totals then come from the pedometer.
  bool suspectedDenied;
}

class HourBucket {
  HourBucket({required this.startEpochMs, required this.steps});

  /// Start of the hour (local hours; a DST day has 23 or 25 buckets).
  int startEpochMs;
  int steps;
}

class LiveWalkSample {
  LiveWalkSample({
    required this.startedAtEpochMs,
    required this.elapsedMs,
    required this.steps,
    required this.distanceMeters,
    required this.distanceEstimated,
  });

  int startedAtEpochMs;
  int elapsedMs;

  /// Steps since the walk started.
  int steps;
  double distanceMeters;
  bool distanceEstimated;
}

class LiveWalkOptions {
  LiveWalkOptions({
    required this.strideMeters,
    required this.notificationTitle,
    required this.notificationText,
  });

  /// Used when the sensor gives no distance (Android step counter).
  double strideMeters;

  /// Android ongoing-walk notification copy (localised by the app).
  String notificationTitle;
  String notificationText;
}

class BackgroundConfig {
  BackgroundConfig({
    required this.strideMeters,
    required this.reloadStepDelta,
  });

  /// Android distance estimate when Health Connect has no distance.
  double strideMeters;

  /// Reload widgets only when steps moved at least this much (default 50) or
  /// a goal / streak / journey-stop threshold was crossed.
  int reloadStepDelta;
}

class BackgroundRefreshEvent {
  BackgroundRefreshEvent({
    required this.atEpochMs,
    required this.today,
    required this.snapshotWritten,
    required this.widgetsReloaded,
    required this.healthLocked,
  });

  int atEpochMs;

  /// Null when nothing could be read (e.g. phone locked).
  DayTotals? today;
  bool snapshotWritten;
  bool widgetsReloaded;

  /// iOS errorDatabaseInaccessible: the last snapshot was kept.
  bool healthLocked;
}

@HostApi()
abstract class BaraHealthHostApi {
  AvailabilityResult availability();

  /// Shows the platform permission UI (HealthKit sheet + Motion prompt on iOS;
  /// Health Connect contract + ACTIVITY_RECOGNITION on Android).
  @async
  AuthorizationResult requestAuthorization();

  /// Current permission state without prompting.
  @async
  AuthorizationResult authorizationStatus();

  @async
  DayTotals todayTotals();

  /// Inclusive range of days, oldest first. Used for the 30-day backfill.
  @async
  List<DayTotals> dailyTotals(String fromDay, String toDay);

  @async
  List<HourBucket> hourlySteps(String day);

  @async
  void startLiveWalk(LiveWalkOptions options);

  /// Returns the final sample, or null if no walk was running.
  @async
  LiveWalkSample? stopLiveWalk();

  /// iOS: enableBackgroundDelivery(.hourly) for stepCount.
  /// Android: schedules the 15-minute WorkManager refresh.
  @async
  bool enableBackgroundUpdates(BackgroundConfig config);

  /// Android: opens Play to install/update Health Connect. iOS: false.
  bool openInstallOrUpdate();

  /// Opens the Health app (iOS) / Health Connect data screen (Android).
  bool openHealthSettings();
}

@FlutterApi()
abstract class BaraHealthEventsApi {
  void onLiveWalkUpdate(LiveWalkSample sample);

  /// Fired when a background refresh ran while the Flutter engine was alive.
  void onBackgroundRefresh(BackgroundRefreshEvent event);
}
