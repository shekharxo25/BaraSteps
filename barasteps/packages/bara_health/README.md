# bara_health

BaraSteps' in-house health plugin (plan section 4). One native code path for
the app, background wake-ups and the widgets:

- **iOS:** HealthKit, read-only `stepCount` + `distanceWalkingRunning`, via
  `HKStatisticsQuery` / `HKStatisticsCollectionQuery` with `.cumulativeSum`
  (deduplicates iPhone and Watch). `HKObserverQuery` + hourly background
  delivery handled in pure Swift. CMPedometer for live walks and as a
  cross-check when HealthKit returns zero (`suspectedDenied`).
- **Android:** Health Connect (`androidx.health.connect:connect-client:1.1.0`,
  pinned) with `aggregate` reads, a 15-minute WorkManager refresh, the
  step-counter sensor as fallback, and a foreground service of type `health`
  for live walks.
- **Dart:** `StepSource` interface, `BaraHealth` implementation,
  `FakeStepSource` (`package:bara_health/testing.dart`), and `SnapshotPatch`,
  the reference for how native writers update the widget snapshot.

No location, ever. No writes to Health. No `permission_handler`.

## Dart API

```dart
final StepSource health = BaraHealth();
await health.availability();          // available / needsInstall / notSupported
await health.requestAuthorization();  // after the primer screen
final today = await health.todayTotals();
final month = await health.dailyTotals(BaraDay.add(today.day, -29), today.day);
final hours = await health.hourlySteps(today.day);    // 23/24/25 buckets
await health.enableBackgroundUpdates(BackgroundConfig(strideMeters: 0.75, reloadStepDelta: 50));
await health.startLiveWalk(LiveWalkOptions(...));     // samples on health.liveWalkUpdates
health.backgroundRefreshes.listen(...);               // refreshes while the app is alive
```

Days are `yyyy-MM-dd` strings in the device's current zone; every
`DayTotals` carries the IANA zone that produced it. Errors arrive as
`PlatformException` with a code from `BaraHealthErrorCodes`
(`healthLocked`, `unavailable`, `notAuthorized`, `noActivity`, `badDay`).

`PermissionState.unknown` on iOS steps/distance is expected: HealthKit never
reveals read denial. Use `DayTotals.suspectedDenied` (HealthKit zero while
CMPedometer saw steps) to show the gentle banner.

## Widget snapshot

The JSON format is owned by `bara_domain` (`WidgetSnapshot`, schema `v: 1`,
vectors in `test_vectors/widget_snapshot.json`): `v, day, zone, steps,
distance, goal, qualifyAt, streakBeforeToday, journeyStepsBeforeToday,
journeyLength, nextStopAt, nextStopName, baraPose, updatedAt`
(`updatedAt` = `yyyy-MM-ddTHH:mm:ssZ`). The app writes it (through
`home_widget`) under the key `bara.widgetSnapshot`:

| Platform | Store |
|---|---|
| iOS | `UserDefaults(suiteName:)` of the App Group named by Info.plist `BaraAppGroup` |
| Android | SharedPreferences `HomeWidgetPreferences` (the file `home_widget` uses) |

This plugin's native writers (iOS background delivery, Android WorkManager
job, Android live-walk service) never create a snapshot. They patch only
`day, zone, steps, distance, baraPose, updatedAt` and, at midnight rollover,
`streakBeforeToday` (+1 if yesterday qualified; otherwise left for the app,
since a cozy day may bridge it) and `journeyStepsBeforeToday` (+yesterday's
steps when `journeyLength > 0`). Every other key is kept as written; a
snapshot with another `v` is left alone. Widgets reload only when
`SnapshotPatch.shouldReload` says so (first write, new day, ≥50 steps, or
crossing `qualifyAt`, `goal` or `nextStopAt`, or a pose change).

The Dart `SnapshotPatch` in `lib/src/widget_snapshot.dart` is the reference;
Swift (`WidgetSnapshot.swift`) and Kotlin (`WidgetSnapshot.kt`) mirror it.
Tests run it against the shared vectors.

## App setup — iOS

1. `AppDelegate.application(_:didFinishLaunchingWithOptions:)`:
   ```swift
   import bara_health
   BaraHealthBackground.register()
   ```
   (Needed even with Flutter's implicit engine: plugins register later.)
2. Runner entitlements: HealthKit,
   `com.apple.developer.healthkit.background-delivery`, App Groups.
3. Runner Info.plist: `NSHealthShareUsageDescription`,
   `NSHealthUpdateUsageDescription` (required although we never write),
   `NSMotionUsageDescription`, and `BaraAppGroup` = the App Group id.
4. Deployment target iOS 17. Swift Package Manager is the supported path
   (`ios/bara_health/Package.swift`); the podspec is a fallback only.
5. The widget extension reads the snapshot; it never queries HealthKit.

## App setup — Android

1. `MainActivity : FlutterFragmentActivity()` (the permission UI needs a
   `ComponentActivity`). `minSdk 28`.
2. The plugin manifest already declares the permissions, the
   permissions-rationale activity, the `ViewPermissionUsageActivity` alias,
   the `<queries>` entry for Health Connect and the `health` foreground
   service. Review the merged manifest.
3. Override `bara_health_rationale_*` strings for final copy and add
   `<meta-data android:name="com.barasteps.bara_health.PRIVACY_POLICY_URL" android:value="https://…"/>`
   inside `<application>` to show a privacy-policy button.
4. The Glance widget receiver must handle the broadcast
   `com.barasteps.bara_health.ACTION_SNAPSHOT_UPDATED` (sent with
   `setPackage(packageName)`) and call `updateAll`:
   ```xml
   <receiver android:name=".widget.BaraWidgetReceiver" android:exported="false">
     <intent-filter>
       <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
       <action android:name="com.barasteps.bara_health.ACTION_SNAPSHOT_UPDATED" />
     </intent-filter>
     ...
   </receiver>
   ```
5. Request `POST_NOTIFICATIONS` (Android 13+) before a live walk so the
   ongoing-walk notification is visible; the plugin doesn't request it.

## Regenerating Pigeon code

```
dart run pigeon --input pigeons/health_api.dart
```

On Windows with a very long checkout path `dart run` can fail to create its
temp directory; run the entrypoint directly instead:
`dart --packages=.dart_tool/package_config.json <pub-cache>/hosted/pub.dev/pigeon-27.3.0/bin/pigeon.dart --input pigeons/health_api.dart`.

## Status

- Dart: `flutter analyze` clean, `flutter test` passing (fake, Pigeon codec round-trip, snapshot patch incl. shared vectors).
- Android: compiles in `example/` (`flutter build apk --debug`). Not yet run on a device.
- iOS: **unverified**; written without a Mac. First Mac build must compile it,
  then the section 4 device checks apply.
