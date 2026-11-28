import 'package:bara_domain/bara_domain.dart';
import 'package:barasteps/core/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demo history reproduces the canvas persona through the shared rules', () {
    final s = AppState();
    expect(s.streak, 12);
    expect(s.bestStreak, 21);
    expect(s.cozyAvailable, isTrue);
    expect(s.lastDays(14).map((d) => d.code).join(), 'QMQQQQQQQQQQQQ');
    // 11 Nov was covered by that week's cozy day.
    final days = s.streakResult.days;
    expect(days[AppState.streakFrom.daysUntil(CalendarDate(2026, 11, 11))], DayStatus.cozy);
    expect(s.streakOn, isTrue);
    expect(s.streakArm, ExperimentArm.notEnrolled);
    // Today already counts, so nothing is at risk and no check-in is planned.
    expect(s.streakRisk.atRisk, isFalse);
    expect(s.plannedCheckIn, isNull);
  });

  test('goal change applies from today only', () {
    final s = AppState()..setGoal(20000);
    expect(s.qualifyAt, 10000);
    expect(s.lastDays(2).map((d) => d.code).join(), 'QP');
    expect(s.streak, 11);
  });

  test('check-in is planned only when the streak would end tonight', () {
    final s = AppState()..update((s) => s.stepsToday = 1000);
    // Cozy day still free this week: a miss today is covered.
    expect(s.streakRisk.atRisk, isFalse);
    expect(s.plannedCheckIn, isNull);
  });

  test('control arm sees no streak and gets no check-in', () {
    final s = AppState()..setStreakOverride(false);
    expect(s.streakOn, isFalse);
    expect(s.plannedCheckIn, isNull);
  });

  test('an evening at risk plans one gentle check-in before quiet hours', () {
    final s = AppState()..previewAtRiskEvening();
    expect(s.lastDays(4).map((d) => d.code).join(), 'QCQP');
    expect(s.streak, 10);
    expect(s.cozyAvailable, isFalse);
    expect(s.streakRisk.atRisk, isTrue);
    final c = s.plannedCheckIn!;
    expect(c.sendAt, DateTime.utc(2026, 11, 26, 18));
    expect(c.sendBefore, DateTime.utc(2026, 11, 26, 21));
    expect(c.messageId, 'streak_1');
    expect(c.text, 'Bara’s saving your spot on the path. 3,000 more steps keeps your 10-day streak.');
    // The last of the day's two slots is kept for the check-in.
    s.recordNotification(NotificationKind.other);
    expect(s.sentToday, 1);
    expect(s.otherNotificationAllowed, isFalse);
    s.update((s) => s.notificationLog = NotificationLog(day: s.today));
    expect(s.otherNotificationAllowed, isTrue);
    s.markCheckInShown(c.messageId);
    // Sent at most once a day, however often the background check runs; the
    // slot it was holding is free again for other notifications.
    expect(s.plannedCheckIn, isNull);
    expect(s.otherNotificationAllowed, isTrue);
    expect(s.checkInSentToday, isTrue);
    // A log left over from yesterday reads as empty: the counts reset at
    // midnight. Then a new message, never the same one twice running.
    s.update((s) => s.notificationLog = NotificationLog(day: s.today.addDays(-1), sent: 2, checkInSent: true));
    expect(s.sentToday, 0);
    expect(s.checkInSentToday, isFalse);
    expect(s.plannedCheckIn!.messageId, 'streak_2');
    // Turning the check-in off, or quiet hours off, are respected.
    s.update((s) => s.notifications['streak'] = false);
    expect(s.plannedCheckIn, isNull);
    s.update((s) {
      s.notifications['streak'] = true;
      s.quietOn = false;
    });
    expect(s.plannedCheckIn!.sendAt, DateTime.utc(2026, 11, 26, 21));
  });

  test('switching a notification off is recorded for the opt-out number', () {
    final s = AppState();
    // The persona signed up in September: outside the 7-day window.
    s.setNotification('streak', false);
    expect(s.notificationToggles.single.on, isFalse);
    expect(s.notificationsTurnedOff, isFalse);
    // A user two days in who switches the check-in off counts.
    final fresh = AppState()..signupDay = AppState().today.addDays(-2);
    fresh.setNotification('streak', true); // already on: not an event
    expect(fresh.notificationToggles, isEmpty);
    fresh.setNotification('streak', false);
    expect(fresh.notificationsTurnedOff, isTrue);
  });
}
