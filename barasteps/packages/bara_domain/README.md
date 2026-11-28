# bara_domain

Pure Dart rules for BaraSteps (no Flutter imports). This package is the single
source of truth for step rules. The same rules are mirrored in SQL
(`sync_progress`, pgTAP) and in small Swift and Kotlin ports used by the
widgets, and every port is checked against the shared JSON vectors in
[`../../test_vectors/`](../../test_vectors/).

Only steps, distance and time. No body, weight or calorie concepts, ever.

```sh
dart pub get
dart analyze           # very_good_analysis, must be clean
dart test              # unit tests + every vector file
dart run coverage:test_with_coverage --branch-coverage
```

## Rules

### Day (`CalendarDate`, `LocalDay`)
- A day is a calendar date in the device's IANA zone, and the zone that produced
  it is stored with it (`LocalDay(date, zoneId)`). The same date in two zones is
  two different `LocalDay`s.
- Date arithmetic uses calendar fields only (`addDays`, `daysUntil`,
  `weekStart`), never durations, so DST and date-line jumps can't shift it.
  Weeks run Monday to Sunday.
- `LocalDay.fromInstant(t, zone)` gives the local date of `t`, using the zone's
  offset at that instant.
- `resolveLocal(zone, date, h, m)` turns a wall-clock time into an instant with
  a rule every port can copy:
  1. Read the wall time as if it were UTC (`L`).
  2. The candidate offsets are the zone's offsets at the instants `L−36h`, `L`
     and `L+36h`.
  3. An offset `o` is valid when the offset at instant `L−o` is `o`.
  4. If any candidate is valid, take the earliest valid instant (an ambiguous
     fall-back time resolves to its first occurrence).
  5. If none is valid, the time is in a gap. Return `L − min(candidates)`,
     which moves the time forward by the length of the gap.
- `lengthMinutes = start(D+1) − start(D)`, and
  `hourBucketCount = ceil(lengthMinutes / 60)`. That gives 24 on a normal day,
  23 on a spring-forward day and 25 on a fall-back day. Lord Howe's half-hour
  DST gives 1410 minutes (24 buckets) and 1470 minutes (25 buckets). A date
  skipped by a date-line change (Kiritimati, 1994-12-31) has 0 minutes and
  0 buckets.

### Provisional window (`finalAt`, `isFinal`)
- Day `D` becomes final at `resolveLocal(zone, D+2, 06:00)`, which leaves time
  for late Watch syncs.
- `isFinal(day, now)` is `now >= finalAt(day)`. Final days are never rewritten.

### Streak (`computeStreak`, `GoalHistory`)
- `qualifyAt(goal) = ceil(goal / 2)`, and a day qualifies when
  `steps >= qualifyAt`. The goal must be at least 1. A day with no data counts
  as 0 steps.
- **Goal changes** (`goal_history`) apply from the day they're set onward and
  never change earlier days. If several changes share a day, the last one in
  list order wins. Days before the first change use the first change's goal.
- **Today** is pending (`P`) until it qualifies. A pending day never breaks the
  streak.
- **Cozy day:** each local Monday–Sunday week has one automatic cozy day. It
  covers a missed day only when that day sits alone between a qualified day and
  a qualified day or a still-pending today. The week is the week of the missed
  day, and days are processed oldest first, so the first eligible miss in a
  week uses that week's cozy day. A missed yesterday is cozy while today is
  pending. If today then ends unqualified, the next evaluation sees two misses
  in a row, and neither is cozy.
- A cozy day keeps the run going but doesn't add to the count. `current` is
  the run that ends today, and `best` is the longest run in the range.
- The output is one status per day: `Q` qualified, `C` cozy, `M` missed,
  `P` today pending.
- The result also reports `cozyAvailable` (today's week hasn't used its cozy
  day; a tentative cozy day yesterday in the same week counts as used). It
  doesn't say whether a miss today is covered: after a cozy yesterday, today
  can't be cozy even when this is true, for example on a Monday after a cozy
  Sunday. Use the check-in's `atRisk` for that. It also reports `saved` (cozy days whose
  next day qualified, which excludes a tentative one) and `lost` (missed days
  that ended a run of at least one qualified day). These feed the "streaks
  saved / lost" metric.

### Streak check-in (`computeStreakRisk`, `pickNudge`, `notificationAllowed`)
See [`docs/gamification.md`](../../docs/gamification.md) for the reasoning.
- The streak is **at risk** only when three things hold: today is pending,
  `current >= 1`, and yesterday is cozy or today's week has used its cozy day.
  Otherwise a miss today is still covered.
- `deadline` is the next local midnight.
- Quiet hours (`QuietHours`, minutes after midnight, `00:00`–`23:59`) come in
  two shapes:
  - **overnight** when `end < start`, for example 21:00–08:00 or 22:00–00:00;
  - **same-day** when `start < end`, for example 00:00–07:00, 00:30–08:00 or a
    22:00–23:30 block.

  A start equal to the end is rejected.
- `cutoff` is tonight's quiet start for overnight quiet hours, and the
  `deadline` otherwise. Same-day quiet hours end before midnight, so they never
  move the cutoff.
- The window is `[max(cutoff − 3h, today's quiet end), cutoff)`. For
  overnight quiet hours, today's quiet end is this morning's; for same-day
  ones, it's the end of today's block. The window is null when empty, which
  can happen only when a DST gap pushes the quiet end past the quiet start.
- `shouldNotify(now)` is `atRisk && windowStart <= now < windowEnd`.
- `pickNudge(catalog, history)` picks the least recently shown message: any
  message never shown comes first, in catalog order; after that, the one whose
  last showing is oldest. With two or more messages, the same one is never
  shown twice in a row. `streakNudges` holds the seven messages.
- `notificationAllowed` allows at most two notifications a day, and the
  check-in at most once a day. Callers pass `checkInSentToday`, because
  background checks run every 15–60 minutes inside the window, and without it
  each check would send the check-in again.
- While the streak is at risk and the check-in hasn't gone out, the last slot
  is kept for it. Once the check-in has gone out, that slot is free again.
- `NotificationLog(day, sent, checkInSent)` holds those two inputs, stamped
  with their local day:
  - `log.on(today)` is the log itself on the same day, and an empty log for
    any other day, earlier or later. So the counts reset at local midnight
    with no timer.
  - `log.record(today, kind)` adds one notification, and sets `checkInSent`
    for a check-in.
  - The app and the native background senders must share this rule.

### Holdout and retention (`StreakExperiment`, `fnv1a32`, `retainedOnDay`)
- `bucket = fnv1a32(key + ':' + lowercase(userId)) % 100`, where `fnv1a32` is
  32-bit FNV-1a over UTF-8, computed so it is exact on the web too.
- A user who signed up before `startDay` is `notEnrolled`. Otherwise
  `bucket < treatmentPercent` puts them in `treatment`, and the rest go to
  `control`.
- `enabledFor` is `true` when the state is `shipped`, `false` when it is
  `killed`, and `arm != control` while it is `running`.
- `treatmentPercent` must be within 0–100. Anything else throws
  `ArgumentError`, so a bad remote value can't put everyone in one arm.
- `retainedOnDay(signupDay, activeDays, day: 7)` is true when
  `signupDay + 7` is in `activeDays`. The signup day is day 0.
- `turnedOffNotifications(signupDay, toggles, day: 7)` is true when any
  `NotificationToggle` with `on == false` falls between the signup day and
  day 7, both inclusive. A toggle covers any in-app channel, or `system` for
  the OS permission. Switching back on later still counts.
- `summarizeExperiment(outcomes)` totals each `UserOutcome` (retained, streaks
  saved, streaks lost, notifications off) per arm, as plain counts. Users who
  aren't enrolled are left out.

### Journey (`Journey`, `computeJourneyProgress`)
- `rawSteps` is the sum of steps from `startDay` through `today`. The whole
  start day counts, and days after today are ignored.
- `progress = min(rawSteps, length)`, and the journey is `completed` when
  `progress >= length`.
- Waypoints are sorted by `(at, id)`. A waypoint is reached when
  `at <= progress`. `nextStop` is the first waypoint not yet reached, or null.
  A waypoint must satisfy `1 <= at <= length`, and its id must be unique.

### Rewards (`computeRewardGrants`, `newGrants`)
- Rewards are granted for each reached waypoint and for a completed journey
  that has a `completionRewardId`. The length of a streak never grants a reward:
  the guideline rules out points and badges for the streak.
- The result depends only on the input. It is sorted by `rewardId` and holds
  each `rewardId` once; when several sources grant the same reward, the
  smallest source string wins. Sources are `journey:<id>/<waypointId>` and
  `journey:<id>/complete`.
- `newGrants(computed, alreadyGranted)` returns what an
  `INSERT … ON CONFLICT DO NOTHING` would add.

### Records (`computeRecords`)
- **Best day:** the most steps in a day. On a tie, the earliest day wins.
- **Best week:** the highest Monday–Sunday total. On a tie, the earliest week
  wins.
- **Longest walk:** the longest by duration. Ties go to the walk with more
  steps, then the earlier day, then the smaller id.
- Days with 0 steps and walks with 0 duration never set a record.

### Widget snapshot (`WidgetSnapshot`)
The snapshot is versioned JSON (`v: 1`), stored in the iOS App Group and in
Android SharedPreferences:

| key | type | meaning |
|---|---|---|
| `v` | int | schema version; readers reject any other version |
| `day` | `YYYY-MM-DD` | local day the numbers belong to |
| `zone` | string | IANA zone that produced `day` |
| `steps` | int | today's steps |
| `distance` | number | today's distance in metres |
| `goal` | int ≥ 1 | today's goal |
| `qualifyAt` | int | `ceil(goal/2)`; must match `goal` |
| `streakBeforeToday` | int | streak through yesterday (yesterday is cozy if eligible) |
| `journeyStepsBeforeToday` | int | journey steps before today |
| `journeyLength` | int | active journey length; `0` = no journey |
| `nextStopAt` | int \| null | journey steps at the next stop |
| `nextStopName` | string \| null | next stop's name |
| `baraPose` | string | pose key for the widget art |
| `updatedAt` | `YYYY-MM-DDTHH:MM:SSZ` | write time, UTC, whole seconds |
| `streakOn` | bool, optional | `false` for the holdout's control arm, so widgets show no streak; absent means `true` |

The widgets use two functions, ported line for line to Swift and Kotlin:

```dart
int streakIncludingToday(s) => s.streakBeforeToday + (s.steps >= s.qualifyAt ? 1 : 0);
int journeyProgress(s)      => min(s.journeyStepsBeforeToday + s.steps, s.journeyLength);
```

`fromJson` rejects bad input with a `FormatException` whose message is
`unsupported_version` or `invalid_field:<key>`.

## Test vector format

Each `test_vectors/*.json` file looks like this:

```json
{
  "suite": "streak",
  "version": 1,
  "description": "what the suite covers and its input/expected shape",
  "cases": [
    { "name": "…", "input": { … }, "expected": { … } }
  ]
}
```

- `suite` selects the runner. Several files can share a suite; for example,
  `streak.json`, `cozy_day.json` and `goal_changes.json` all use `streak`.
- Dates are `YYYY-MM-DD`, instants are UTC `YYYY-MM-DDTHH:MM:SSZ`, and step maps
  are `{ "YYYY-MM-DD": steps }`.
- Each file's `description` states the exact input and expected shape.

| file | suite | covers |
|---|---|---|
| `local_day.json` | `local_day` | day length and buckets, instant→day, gap and overlap resolution, calendar ops (New York, London, Lord Howe, Kiritimati, Pago Pago) |
| `provisional.json` | `provisional` | `finalAt` / `isFinal` across DST and the date line |
| `streak.json` | `streak` | thresholds, pending today, empty ranges, best vs current, saved / lost |
| `cozy_day.json` | `streak` | cozy-day eligibility, one per week, week boundaries |
| `goal_changes.json` | `streak` | goal history ordering, non-retroactive changes |
| `journey.json` | `journey` | thresholds, overflow cap, waypoint ordering |
| `rewards.json` | `rewards` | grants, dedupe, idempotency, `newGrants` |
| `records.json` | `records` | best day and week, longest walk, tie-breaks |
| `widget_snapshot.json` | `widget_snapshot` | widget math, canonical round trip, error codes, `streakOn` |
| `streak_risk.json` | `streak_risk` | at-risk rule, check-in window, overnight and same-day quiet hours, DST and date-line zones |
| `streak_nudges.json` | `streak_nudges` | message rotation (least recently shown, never twice running) |
| `notification_budget.json` | `notification_budget` | two a day, check-in once a day, last slot kept for the check-in |
| `notification_log.json` | `notification_log` | daily counts, midnight reset, check-in flag |
| `experiment.json` | `experiment` | FNV-1a (published values), bucket and arm, remote state, split range |
| `experiment_metrics.json` | `experiment_metrics` | notifications turned off, per-arm summary |
| `retention.json` | `retention` | day-N retention |

`test/vectors_test.dart` loads every file in the directory. It fails if a file
names an unknown suite, or if any suite has no file.

## Notes for other ports and the repo setup
- Zone data comes from `package:timezone` (`latest_all`, which includes
  historical rules). Swift and Kotlin use the OS tz database, so a tzdata
  version gap could change results for future DST rule changes. Keep the vectors
  on settled dates.
- Once the root `barasteps/pubspec.yaml` workspace exists, add
  `resolution: workspace` to this package.
- On Windows, `dart test` fails with "Failed to canonicalize path … (122)" when
  the checkout path is very long (more than about 200 characters). Use a shorter
  checkout path.
