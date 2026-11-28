import 'package:bara_domain/bara_domain.dart';
import 'package:flutter/widgets.dart';

import 'art.dart';

/// Demo state for the preview build. The persona matches the canvas:
/// Maya, goal 8,000, 5,862 steps so far today, a 12-day streak (best 21),
/// on the Hot Spring Trail (16,480 of 25,000, Lantern Bath next).
///
/// The streak, cozy day, streak check-in and holdout all come from
/// `bara_domain` (the same rules the server, widgets and tests use), run on
/// a simulated step history. In the store build the history comes from
/// `bara_health`.
class AppState extends ChangeNotifier {
  AppState() : _history = _demoHistory();

  String name = 'Maya';
  String email = 'maya@example.com';
  int stepsToday = 5862;
  double kmToday = 4.4;
  int journeySteps = 16480;
  final int journeyLength = 25000;

  // ---------------------------------------------------------------- streak

  /// The preview's "today" and zone (the canvas persona's day).
  final CalendarDate today = CalendarDate(2026, 11, 26);
  final String zone = 'Europe/London';

  /// First day the streak counts from (the persona's signup day).
  static final CalendarDate streakFrom = CalendarDate(2026, 9, 1);

  /// Steps for every day before today.
  final Map<CalendarDate, int> _history;

  /// Goal changes apply from the day they're set onward.
  final List<GoalChange> _goalChanges = [GoalChange(streakFrom, 8000)];

  int get goal => _goalChanges.last.goal;

  StreakResult? _streakCache;

  /// Streak through today, from the shared rules.
  StreakResult get streakResult => _streakCache ??= computeStreak(
        from: streakFrom,
        today: today,
        goals: GoalHistory(_goalChanges),
        steps: {..._history, today: stepsToday},
      );

  /// Current streak (qualified days; cozy days bridge but don't count).
  int get streak => streakResult.current;

  /// Longest streak so far.
  int get bestStreak => streakResult.best;

  /// This week's cozy day hasn't been used yet.
  bool get cozyAvailable => streakResult.cozyAvailable;

  /// Yesterday was covered by a cozy day (still tentative while today is
  /// open). A cozy day needs a counted day before it, so today can't be one.
  bool get yesterdayCozy {
    final d = streakResult.days;
    return d.length > 1 && d[d.length - 2] == DayStatus.cozy;
  }

  /// Missing today would end the streak: yesterday was already a cozy day,
  /// or this week's cozy day is used. Same test as the check-in's at-risk
  /// rule, without the "today still open" part. Note `cozyAvailable` alone
  /// is not enough: on a Monday after a cozy Sunday, this week's cozy day is
  /// free but can't cover today.
  bool get missTodayEndsStreak => streak > 0 && (yesterdayCozy || !cozyAvailable);

  /// Streak status of [day] (between [streakFrom] and [today]).
  DayStatus statusOn(CalendarDate day) => streakResult.days[streakFrom.daysUntil(day)];

  /// Statuses of the last [n] days, oldest first, ending today.
  List<DayStatus> lastDays(int n) {
    final days = streakResult.days;
    return days.sublist(days.length - n);
  }

  // ---------------------------------------------------------------- holdout

  /// The streak holdout (remote config in the store build).
  static final StreakExperiment streakExperiment = StreakExperiment(
    key: 'streak_v1',
    startDay: CalendarDate(2026, 12, 1),
    state: ExperimentState.running,
  );

  /// Stable user id (Supabase uid in the store build).
  String userId = 'preview-user';

  /// The persona signed up before the experiment, so she keeps the streak.
  CalendarDate signupDay = streakFrom;

  /// Preview-only override so designers can see the control arm.
  bool? streakOverride;

  ExperimentArm get streakArm => streakExperiment.armFor(userId: userId, signupDay: signupDay);

  /// Whether this user sees the streak at all (home chip, streak screen,
  /// records, recaps, widgets, check-ins). `false` in the holdout's control
  /// arm.
  bool get streakOn => streakOverride ?? streakExperiment.enabledFor(userId: userId, signupDay: signupDay);

  void setStreakOverride(bool? v) => update((s) => s.streakOverride = v);

  // ---------------------------------------------------------------- check-in

  /// Quiet hours (minutes after midnight). Always win over any nudge.
  bool quietOn = true;
  int quietFrom = 21 * 60;
  int quietTo = 8 * 60;

  QuietHours? get quietHours => quietOn ? QuietHours(start: quietFrom, end: quietTo) : null;

  /// Check-in ids shown so far, oldest first.
  final List<String> nudgeHistory = [];

  /// Notifications sent, stamped with the local day they were sent on. A
  /// log from another day reads as empty, so the counts reset at midnight
  /// with no timer.
  late NotificationLog notificationLog = NotificationLog(day: today);

  /// Notifications sent today (all kinds).
  int get sentToday => notificationLog.on(today).sent;

  /// Whether today's streak check-in has already gone out. It is sent at
  /// most once a day, however often the background check runs.
  bool get checkInSentToday => notificationLog.on(today).checkInSent;

  /// Records that a notification of [kind] went out today.
  void recordNotification(NotificationKind kind) =>
      update((s) => s.notificationLog = s.notificationLog.record(s.today, kind));

  /// Whether today's streak ends tonight unless today counts, and when the
  /// check-in may be sent.
  StreakRisk get streakRisk => computeStreakRisk(streak: streakResult, today: LocalDay(today, zone), quiet: quietHours);

  bool get _checkInWanted => streakOn && notifyPermission == NotifyPermission.allowed && (notifications['streak'] ?? false);

  /// The check-in to schedule today, or `null` when nothing is at risk, the
  /// user turned it off, it would fall in quiet hours, it already went out
  /// today, or the day's two notifications are used up.
  StreakCheckIn? get plannedCheckIn {
    final risk = streakRisk;
    if (!_checkInWanted || !risk.atRisk || risk.windowStart == null) return null;
    if (!notificationAllowed(
      kind: NotificationKind.streakRisk,
      sentToday: sentToday,
      riskPending: true,
      checkInSentToday: checkInSentToday,
    )) {
      return null;
    }
    final id = pickNudge([for (final n in streakNudges) n.id], nudgeHistory);
    final nudge = streakNudges.firstWhere((n) => n.id == id);
    return StreakCheckIn(
      messageId: id,
      sendAt: risk.windowStart!,
      sendBefore: risk.windowEnd!,
      text: nudge.render(stepsLeft: (qualifyAt - stepsToday).clamp(1, qualifyAt), days: streak, format: fmtInt),
    );
  }

  /// Whether a non-streak notification may go out now (keeps the last of
  /// the day's two slots for the check-in while the streak is at risk and
  /// the check-in hasn't gone out yet).
  bool get otherNotificationAllowed => notificationAllowed(
        kind: NotificationKind.other,
        sentToday: sentToday,
        riskPending: _checkInWanted && streakRisk.atRisk,
        checkInSentToday: checkInSentToday,
      );

  /// Preview scenario: "an evening at risk". Uses this week's cozy day on
  /// Tuesday and leaves today short, so the check-in is planned.
  void previewAtRiskEvening() => update((s) {
        s._history[s.today.addDays(-2)] = 0;
        s.stepsToday = 1000;
        s.kmToday = 0.8;
      });

  /// Records that a check-in was shown.
  void markCheckInShown(String messageId) => update((s) {
        s.nudgeHistory.add(messageId);
        s.notificationLog = s.notificationLog.record(s.today, NotificationKind.streakRisk);
      });

  /// Every notification switch, for the "notifications turned off" number
  /// (an allowlisted analytics event in the store build: channel, on/off and
  /// day only, never health data).
  final List<NotificationToggle> notificationToggles = [];

  /// The user switched a notification off within 7 days of signing up.
  bool get notificationsTurnedOff => turnedOffNotifications(signupDay: signupDay, toggles: notificationToggles);

  // ------------------------------------------------------------- permission

  /// The system notification permission. iOS shows its prompt only once,
  /// so the app spends it when a reminder obviously helps (right after the
  /// first goal day), behind its own one-line screen with Continue and Not
  /// now. The canvas persona allowed it long ago; a new account starts
  /// unasked (A10 resets it).
  NotifyPermission notifyPermission = NotifyPermission.allowed;

  /// "Not now" keeps the one system prompt for later; it is offered again
  /// from this day.
  CalendarDate? notifyAskAfter;

  /// Whether to offer the notifications screen at the next good moment.
  bool get shouldAskNotifications =>
      notifyPermission == NotifyPermission.notAsked && (notifyAskAfter == null || !today.isBefore(notifyAskAfter!));

  /// "Not now": ask again in a week, at the next goal day after that.
  void snoozeNotifyAsk() => update((s) => s.notifyAskAfter = s.today.addDays(7));

  /// The answer to the system prompt. After a "Don't Allow", only the user
  /// can turn notifications on, in Settings.
  void setNotifyPermission({required bool granted}) =>
      update((s) => s.notifyPermission = granted ? NotifyPermission.allowed : NotifyPermission.denied);

  /// A brand-new account: nothing asked yet.
  void resetNotifyPermission() => update((s) {
        s.notifyPermission = NotifyPermission.notAsked;
        s.notifyAskAfter = null;
      });

  BaraTone tone = BaraTone.caramel;
  BaraOutfit outfit = BaraOutfit.none;
  bool premium = false;
  bool shareToday = true;
  bool healthConnected = true;
  bool reduceMotionPref = false;

  /// Notification preferences keyed by id (morning, nudge, streak, recap, friends, challenges).
  final Map<String, bool> notifications = {
    'morning': true,
    'nudge': true,
    'streak': true,
    'recap': true,
    'friends': true,
    'challenges': false,
  };

  /// Challenge ids the user has cheered for (E45).
  final Set<String> cheered = {};

  int get qualifyAt => qualifyAtSteps(goal);
  double get goalProgress => (stepsToday / goal).clamp(0, 1);
  int get stepsLeft => (goal - stepsToday).clamp(0, goal);
  bool get goalReached => stepsToday >= goal;

  void update(void Function(AppState s) change) {
    change(this);
    _streakCache = null;
    notifyListeners();
  }

  /// A new goal applies from today onward; earlier days keep theirs.
  void setGoal(int v) => update((s) {
        if (s._goalChanges.last.from == s.today) s._goalChanges.removeLast();
        s._goalChanges.add(GoalChange(s.today, v));
      });
  void setName(String v) => update((s) => s.name = v.trim().isEmpty ? 'Maya' : v.trim());
  void setOutfit(BaraOutfit v) => update((s) => s.outfit = v);
  void setTone(BaraTone v) => update((s) => s.tone = v);
  void setShare(bool v) => update((s) => s.shareToday = v);
  void setPremium(bool v) => update((s) => s.premium = v);
  void setNotification(String id, bool v) => update((s) {
        if ((s.notifications[id] ?? false) != v) {
          s.notificationToggles.add(NotificationToggle(day: s.today, channel: id, on: v));
        }
        s.notifications[id] = v;
      });
  void addSteps(int n) => update((s) {
        s.stepsToday += n;
        s.journeySteps = (s.journeySteps + n).clamp(0, s.journeyLength);
        s.kmToday = double.parse((s.stepsToday * 0.00075).toStringAsFixed(1));
      });
}

/// `ceil(goal / 2)`, from bara_domain.
int qualifyAtSteps(int goal) => qualifyAt(goal);

/// Where the system notification permission stands.
enum NotifyPermission {
  /// The system prompt hasn't been shown yet.
  notAsked,

  /// The user tapped Allow.
  allowed,

  /// The user tapped Don't Allow; only Settings can change it.
  denied,
}

/// A planned streak check-in notification.
@immutable
class StreakCheckIn {
  const StreakCheckIn({required this.messageId, required this.sendAt, required this.sendBefore, required this.text});

  /// Logged when shown (never the step numbers).
  final String messageId;

  /// Earliest send time (inexact schedule), and the latest.
  final DateTime sendAt;
  final DateTime sendBefore;

  /// The rendered message.
  final String text;
}

/// November 2026 on the canvas, steps for the 1st to the 26th (today).
///
/// 11 Nov differs from the first canvas draft (8,460): it is the week's
/// cozy day, so the shared rules give the canvas persona's 12-day streak
/// with 14 Nov as a missed day. The streak history, charts and calendar all
/// read this one list.
const kNovSteps = [
  6210, 9480, 8920, 7105, 9860, 8340, 5925, 14388, 6892, 4120, 1820, 8130, 8905,
  3210, 5470, 10320, 7420, 9105, 6380, 11240, 8050, 4910, 10036, 8620, 7180, 8214,
];

/// The persona's step history before today, built so the shared rules
/// reproduce the canvas: a 21-day best streak in September, short runs in
/// October, then November from [kNovSteps]: a cozy day on 11 Nov and a
/// missed 14 Nov (that week's cozy day was already used).
Map<CalendarDate, int> _demoHistory() {
  final from = AppState.streakFrom;
  final nov1 = CalendarDate(2026, 11, 1);
  final oct31 = CalendarDate(2026, 10, 31);
  final out = <CalendarDate, int>{};
  for (var day = from; day.isBefore(CalendarDate(2026, 11, 26)); day = day.addDays(1)) {
    final i = from.daysUntil(day);
    final walk = 6000 + (i * 733) % 5000;
    final rest = 1200 + (i * 37) % 1500;
    if (!day.isBefore(nov1)) {
      out[day] = kNovSteps[day.day - 1]; // 1–25 Nov: the canvas values
    } else if (i < 21) {
      out[day] = walk; // 1–21 Sep: the best streak
    } else if (i < 23) {
      out[day] = rest; // 22–23 Sep
    } else {
      // 24 Sep – 31 Oct: six walk days, then two rest days, ending 30–31 Oct.
      out[day] = day.daysUntil(oct31) % 8 < 2 ? rest : walk;
    }
  }
  return out;
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  /// Rebuilds when app state changes.
  AppState get app => AppScope.of(this);

  /// Reads without listening (use in callbacks).
  AppState get appRead => AppScope.read(this);
}

/// Formats 5862 → "5,862".
String fmtInt(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
