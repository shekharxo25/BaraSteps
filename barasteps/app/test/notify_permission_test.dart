import 'package:barasteps/core/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the canvas persona already allowed notifications; nothing to ask', () {
    final s = AppState();
    expect(s.notifyPermission, NotifyPermission.allowed);
    expect(s.shouldAskNotifications, isFalse);
  });

  test('a new account is asked once, at a good moment; Not now waits a week', () {
    final s = AppState()..resetNotifyPermission();
    expect(s.shouldAskNotifications, isTrue);
    s.snoozeNotifyAsk();
    expect(s.notifyPermission, NotifyPermission.notAsked);
    expect(s.shouldAskNotifications, isFalse);
    expect(s.notifyAskAfter, s.today.addDays(7));
  });

  test('the check-in is only planned once notifications are allowed', () {
    final s = AppState()..previewAtRiskEvening();
    expect(s.plannedCheckIn, isNotNull);
    s.resetNotifyPermission();
    expect(s.plannedCheckIn, isNull);
    s.setNotifyPermission(granted: false);
    expect(s.notifyPermission, NotifyPermission.denied);
    expect(s.shouldAskNotifications, isFalse);
    expect(s.plannedCheckIn, isNull);
    s.setNotifyPermission(granted: true);
    expect(s.plannedCheckIn, isNotNull);
  });
}
