# BaraWidgets (iOS)

WidgetKit extension for BaraSteps: Home Screen and StandBy (systemSmall/Medium/Large),
Lock Screen (accessoryCircular/Rectangular/Inline), the walk Live Activity (Lock Screen +
Dynamic Island) and, on iOS 18+, the Start walk control. Design source: the canvas boards
W1–W5 and `Widget.dc.html`.

**Status: written on Windows, not yet compiled.** The rules underneath
(`packages/bara_widget_core_swift`) build and pass `swift test` against the shared
`test_vectors`; everything in this folder needs its first Xcode build.

## Layout

| Path | What |
|---|---|
| `BaraWidgetsBundle.swift` | `@main` WidgetBundle |
| `Timeline/` | `BaraProvider` (reads the App Group snapshot, schedules entries at now, 07:30, 12:00, 17:00, 21:30 and midnight), `BaraEntry`, the design's four sample entries |
| `Home/` | `BaraHomeWidget`: small / medium / large, week bars, next-stop card, not-connected state |
| `LockScreen/` | `BaraLockScreenWidget`: circular / rectangular / inline |
| `LiveActivity/` | `WalkLiveActivity`: Lock Screen banner + Dynamic Island regions |
| `Control/` | iOS 18 `StartWalkControl` |
| `Components/` | palettes per rendering mode, Dynamic Type text styles, ring, trail, chip, Bara art, surface and scene |
| `Shared/` | `StartWalkIntent`, Pause/Resume/End `LiveActivityIntent`s, `WalkActivityUpdater`, `WalkCommandBridge`. **Compiled into Runner too** |

One type per file; Swift 6 language mode for the extension (the script sets
`SWIFT_VERSION = 6.0` and generated asset symbols, so images are `Image(.paw)`);
iOS 17.0 deployment target with iOS 18 APIs behind `#available`.
| `Generated/BaraTokens.swift` | generated from `design/tokens.json` (`dart run tool/gen_tokens.dart`); never edit |
| `Assets.xcassets` | Bara poses, scenes, one-colour glyph and paw (see Assets) |
| `Info.plist`, `BaraWidgets.entitlements`, `PrivacyInfo.xcprivacy` | per-flavor App Group via `$(BARA_APP_GROUP)`; UserDefaults reasons CA92.1 + 1C8F.1 |

Rules, copy, VoiceOver labels, the time-of-day schedule and the snapshot model live in
`packages/bara_widget_core_swift` (product `BaraWidgetCore`), shared with the Runner app.

Runner side (also in this repo): `Runner/Runner.entitlements` (HealthKit + background
delivery, Sign in with Apple, App Groups), `Runner/PrivacyInfo.xcprivacy`, the Info.plist keys
from plan section 8, `Runner/BaraWalkChannel.swift` (method channel `barasteps/walk`,
registered in `AppDelegate`), and flavors in `ios/Flavors/*.xcconfig` +
`ios/Flutter/<Config>-<flavor>.xcconfig`.

## First build on a Mac

1. Xcode 26+, Flutter at the repo's pinned version, Ruby with the xcodeproj gem:
   `gem install xcodeproj` (1.27 or newer).
2. Identifiers (developer.apple.com): App IDs `com.barasteps.barasteps`,
   `com.barasteps.barasteps.widgets` and the `.dev` / `.stg` variants of both; App Groups
   `group.com.barasteps.barasteps`, `.dev`, `.stg`. Enable HealthKit, Sign in with Apple and
   App Groups on the app IDs, App Groups on the widget IDs. If the prefix differs, change it
   in `ios/Flavors/{dev,stg,prod}.xcconfig` only.
3. From `app/`: `flutter pub get` (writes `ios/Flutter/Generated.xcconfig`).
4. From the repo root: `ruby tool/ios/add_widget_target.rb`. It adds the flavors and
   schemes, the BaraWidgets target, links `BaraWidgetCore` to both targets, embeds the
   extension and moves "Embed Foundation Extensions" above Flutter's "Run Script"
   (avoids "Cycle inside Runner"). It's idempotent. **Run it before building**: `AppDelegate`
   references `BaraWalkChannel`, which only joins the Runner target through the script.
5. Open `ios/Runner.xcworkspace`, set the Team on Runner and BaraWidgets (Signing &
   Capabilities; automatic signing picks up the entitlements files).
6. Build and run: `flutter run --flavor dev` (device; HealthKit and Live Activities need
   one). Then `flutter build ios --flavor prod --release` once to check archive settings.
7. Check in Xcode: the `#Preview`s in each view file (all four design entries), every
   rendering mode (Home Screen full colour/dark/tinted, StandBy day/night, Lock Screen),
   Dynamic Island compact/minimal/expanded, and VoiceOver labels.

If `flutter build` complains about a cycle, confirm in Runner > Build Phases that
"Embed Foundation Extensions" sits above "Run Script" and "Thin Binary".

## Assets

- `bara_<pose>.imageset` (waking, walking, goal, sleeping, resting, encouraging) and
  `scene_small` / `scene_wide`: **interim** PNG renders of the vector Bara and scenes
  (`tool/render_widget_art.ps1`, 471 KB). Replace with the illustrator's @2x/@3x WebP at the
  same names; keep the catalog under the 1.2 MB budget (W5).
- `bara_glyph`, `bara_glyph_sleepy`, `paw`: vector SVG template images (sources in
  `design/art/`). The glyph uses even-odd cut-outs, no masks, so CoreSVG renders it.
- **Paw symbol (to do on a Mac):** accessoryInline and the Control render custom SF Symbols
  best. In the SF Symbols app: File > New Symbol from Template, paste `design/art/paw.svg`'s
  paths into the Regular-M (and Ultralight/Black) layers, export, drag the `.svg` into
  `Assets.xcassets` as `bara.paw.symbolset`, then switch `Image("paw")` in `Paw`,
  `InlineView` and `StartWalkControl` to `Image("bara.paw")` / `Label("Start walk", image: "bara.paw")`.

## Data and refresh

- Reads `bara.widgetSnapshot` (JSON string, schema v1 owned by `bara_domain`) from
  `UserDefaults(suiteName: <Info.plist BaraAppGroup>)`; optional `bara.widgetWeek` side-car
  for the Large widget's week. Never queries HealthKit.
- Writers reload timelines: the app (via `home_widget`), bara_health's background-delivery
  handler (`SnapshotPatch.shouldReload`: ≥50 steps, crossing half-goal/goal/stop, new day).
- Entries pre-scheduled through the day change Bara's pose and the scene light without
  data; at midnight the next entry shows a fresh day (0 steps, streak as before today).

## Live Activity flow

The app starts it (`barasteps/walk` `startActivity`) and pushes step updates
(`updateActivity`). Pause / Resume / End are `LiveActivityIntent`s that run in the app's
process: they update the activity directly and leave a command in the App Group
(`bara.walkCommand`) plus a Darwin notification, which `BaraWalkChannel` forwards to Dart as
`onWalkCommand`. On a cold start Dart calls `takePendingCommand`.
