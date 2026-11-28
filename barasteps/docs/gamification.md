# Gamification: the streak, done the guideline's way

BaraSteps follows "The streak rules": points, badges and leaderboards mean
nothing on their own. Before adding a mechanic, we run it through the filter
below. We add only what passes, in the order the guideline gives, and we kill
it if day-7 retention doesn't move.

The rules live in `packages/bara_domain`, the same code the app, server and
widgets use. Every rule has shared test cases in `test_vectors/`.

## 1. The filter, applied

Each mechanic gets the same three questions: why it works in the app it comes
from, why it might not work in BaraSteps, and what we would have to change.

| Mechanic | Why it works there | Why it might not work here | Change needed | Decision |
|---|---|---|---|---|
| **Daily streak** | Duolingo: one lesson a day is a small, repeatable action | Walking depends on weather, illness and work days, so a strict streak punishes real life | Make the action small (half the goal), add forgiveness, add no badges | **Add** |
| **Forgiveness (cozy day)** | Duolingo's Weekend Amulet: people offered it were 4% more likely to come back a week later | Too much forgiveness empties the streak of meaning | One automatic cozy day per Monday–Sunday week, covering a single missed day only | **Add first** |
| **At-risk notification** | It reaches people at the one moment it can change the outcome | Nagging leads people to turn notifications off; the design also promises quiet hours | Send only when the streak would really end tonight, before quiet hours, with rotating copy, two a day at most | **Add** |
| **Streak-length badges** ("2-week streak", "30-day streak") | Collectors like them | Badges rarely change behaviour, and the guideline says no badges | None | **Removed** from Milestones (C26) and from the reward rules |
| **Points / XP** | Duolingo's lessons involve real choices; BaraSteps has none to score | Points for steps are a second, meaningless number | None | **Skip** |
| **Leagues / leaderboard** | Leagues matched people of similar engagement and raised learning time 17% | They need a large active base; with tens of users they don't work | Revisit with the social update (screens 41–45) and only with similar-engagement matching | **Skip for v1** |
| **Journey postcards** | Not a streak mechanic: they make walking progress visible on a map | — | — | **Keep** (approved design; the streak never grants them) |

## 2. The rules, in the guideline's order

### 1. One small action counts
A day counts when `steps >= ceil(goal / 2)`. Nothing else counts: opening the
app, starting a walk, or sharing doesn't. A goal change applies from that day
onward and never changes earlier days. (`computeStreak`)

### 2. Forgiveness first
- Each local Monday–Sunday week has one automatic **cozy day**. It covers a
  missed day only when that day sits alone between a counted day and either a
  counted day or a still-pending today.
- A cozy day keeps the streak alive but doesn't add a day to it.
- The streak screen shows whether this week's cozy day is still free
  (`StreakResult.cozyAvailable`). When missing today would end the streak, it
  says that today's walk keeps the streak going instead. That happens when
  yesterday was already a cozy day, including on a Monday after a cozy
  Sunday.

### 3. Notify only when it's at risk
- **When the streak is at risk.** All three must be true:
  - Today isn't done yet.
  - The current streak is at least 1.
  - Missing today would end the streak. That happens when yesterday was
    already covered by a cozy day, or when this week's cozy day is used up.
    Otherwise a miss today is still covered, so nothing is sent.
- **When it is sent.** The streak ends at the next local midnight. The quiet
  hours promised at onboarding always win, so the check-in may only be sent in
  the 3 hours before quiet hours start. With the default quiet hours that is
  6–9 pm. Without quiet hours it is the last 3 hours before midnight.
  (`computeStreakRisk`, DST-safe)
- **What it says.** There are seven messages (`streakNudges`), all gentle. Each
  one says how few steps are left and never mentions the body or weight. The
  least recently shown message goes next, so the same one never appears twice
  in a row. (`pickNudge`)
- **How many.** The check-in goes out at most once a day, however often the
  background check runs, and there are no more than two notifications a day in
  total. While the streak is at risk and the check-in hasn't gone out, the
  second slot is kept for it. (`notificationAllowed`, `checkInSentToday`)
- **Quiet hours** can run overnight (21:00–08:00) or start at or after
  midnight (00:00–07:00). In the second case, the check-in still goes out in
  the last 3 hours before midnight.
- **Turning it off.** The check-in has its own switch in Preferences (E50).

### 4. Competition only with people
Skipped for v1 (see the filter above).

### 5. No points, badges or leaderboard
The streak is a plain count of days. The reward rules no longer take streak
milestones (`computeRewardGrants`).

## 3. Behind a flag, measured at day 7

### The holdout
- `StreakExperiment(key: 'streak_v1', startDay, state)` assigns each user to a
  bucket: `fnv1a32('streak_v1:' + lowercase(uid)) % 100`. Buckets below 50 go
  to treatment.
- The hash is identical in Dart, SQL, Swift and Kotlin, and is tested against
  published FNV-1a values.
- Users who signed up before `startDay` are not enrolled and keep the streak.
- `state` comes from remote config:
  - `running`: the 50/50 split applies.
  - `shipped`: everyone gets the streak.
  - `killed`: nobody gets it.
- **Control arm:** these users see no streak anywhere: home chip, streak screen,
  records, recaps, profile, widgets (the snapshot carries `streakOn: false`) and
  check-ins. Everything else (steps, goal, journeys, postcards) is identical.

### What to measure
These are allowlisted analytics events. They never include step counts or
other health values.

| Metric | Source | Event / query |
|---|---|---|
| **Day-7 retention by arm** (the one number) | `retainedOnDay(signupDay, activeDays, day: 7)`, where active means the app was opened that local day | `experiment_assigned {arm}` at signup; server query over app-open days |
| **Streaks saved vs lost** (is the forgiveness used?) | `StreakResult.saved` (cozy days that held) and `.lost` (streaks that broke) | `streak_saved`, `streak_lost {length_bucket}` emitted by `sync_progress` when a day becomes final |
| **Notifications turned off** (protect the channel) | `turnedOffNotifications(signupDay, toggles, day: 7)`: any E50 switch or the OS permission turned off between signup and day 7, even if turned back on. The app records each switch in `AppState.notificationToggles` | `notification_pref_changed {channel, on}` (channel `system` for the OS permission) |
| Check-in delivery | the planned check-in | `streak_checkin_sent {messageId}`, `streak_checkin_opened {messageId}` |

### Decide at day 7
- `summarizeExperiment(outcomes)` totals the three numbers per arm: users,
  retained on day 7, streaks saved, streaks lost, and users who turned a
  notification off. It returns plain counts, so the server and every port
  agree exactly. Rates and significance belong to the dashboard.
- Once both arms have enough day-7 data, compare their retention. Until then,
  hold the decision.
- `treatmentPercent` must be within 0–100. A bad remote value is rejected
  rather than silently putting everyone in one arm.
- **Kill it** (`state: killed`) if retention is flat or worse, like Duolingo's
  moves experiment. Also kill it if check-in opt-outs or OS notification
  disables rise clearly in treatment.
- **Ship it** (`state: shipped`) if treatment wins clearly.
- **Watch the forgiveness.** If `saved` is near zero, people aren't reaching
  the cozy-day situation; check `lost` before changing anything.

## 4. Where it lives

| Piece | Location |
|---|---|
| Rules | `packages/bara_domain/lib/src/{streak,streak_risk,nudges,experiment,rewards}.dart` |
| Shared vectors | `test_vectors/{streak,cozy_day,goal_changes,streak_risk,streak_nudges,notification_budget,notification_log,experiment,experiment_metrics,retention}.json` |
| App state | `app/lib/core/app_state.dart` (`streakOn`, `plannedCheckIn`, quiet hours) |
| Screens | C25 streak, C26 milestones, E50 preferences, A10 onboarding, and the holdout-aware B11, B12, B13, C21, C24, C27, C28 and E48 |
| Widgets | `WidgetSnapshot.streakOn` (optional, absent means true) in Dart, Kotlin and Swift |

## 5. Not done yet
- **Delivery.** The app plans the check-in (`plannedCheckIn`), but it doesn't
  deliver it yet. Delivery needs `flutter_local_notifications` with an inexact
  schedule at `sendAt`, cancelled when today counts. Cancellation comes from
  bara_health's background step updates (iOS hourly, Android every 15–30 min).
- **Server.** `sync_progress` must emit the saved/lost events, and the
  `retention` query must run per arm.
- **Remote config.** The `streak_v1` state and `startDay` need a remote-config
  source; today they are constants in `AppState`.
- **Re-checking at send time.** When a scheduled check-in fires, it must call
  `StreakRisk.shouldNotify(now)` again and respect `sendBefore`. Otherwise it
  can arrive after today already counts, or after quiet hours begin.
- **Persisting the counters.** The daily counts now live in a
  `NotificationLog` stamped with its local day. A log from another day reads
  as empty, so the counts reset at midnight with no timer. `nudgeHistory`, the
  log and `notificationToggles` are still in memory in the preview. The store
  build must persist them where the native background senders can read and
  write them too. Otherwise "never the same twice running" and "once a day"
  fail after a restart.
- **The two-a-day cap for other notifications.** The walk nudge, recap,
  friends and challenges notifications must go through
  `otherNotificationAllowed` once they are actually sent.
- **Morning notification.** It has no switch in E50; add a row for it.
- **Native widgets and the cozy day.**
  - The Swift and Kotlin widgets no longer say "N more keeps X days". Before
    today counts they show neutral progress, "N to today's walk", like the
    app's widget preview. But they show it on any open day with a streak:
    without knowing whether a cozy day would cover a miss, they can't show
    the plain "12-day streak" line the preview shows in that case.
  - Their midnight rollover can't tell whether the cozy day was used.
  - An optional snapshot key such as `missTodayEndsStreak` (written by the
    app) would fix both.
- **Social update (screens 41–45).**
  - E45 shows friends' cozy days and per-person kilometres in ranked order.
    Before that update ships, re-run the filter: it needs control-arm hiding
    and no ranking (rule 4).
- **High goals.** At a 20,000-step goal, a day counts at 10,000 steps, which
  is not "one small action". Consider capping the qualifying amount.
