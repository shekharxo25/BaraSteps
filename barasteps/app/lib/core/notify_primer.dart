import 'package:flutter/widgets.dart';

import 'app_state.dart';
import 'art.dart';
import 'components.dart';
import 'frame.dart';
import 'tokens.dart';

/// The app's own screen before the system notification prompt.
///
/// It is offered once a reminder obviously helps (after the first goal day,
/// or when someone switches a notification on). It says in one line what
/// Bara sends and how often. Continue opens the system prompt; Not now
/// keeps that one-time prompt for later. Resolves to `true` when
/// notifications end up allowed.
Future<bool> showNotifyPrimer(BuildContext context) async {
  final app = context.appRead;
  final line = app.streakOn
      ? 'A check-in on evenings your streak needs a walk, and your Sunday recap. Two a day at most, never at night.'
      : 'A nudge when a short walk would fit, and your Sunday recap. Two a day at most, never at night.';
  final go = await showBaraSheet<bool>(
    context,
    builder: (c) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(28)),
            child: const Stack(children: [Positioned(left: -22, top: -6, child: BaraArt(pose: BaraPose.encouraging, size: 140))]),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          // Broken by hand into two even lines (no lone word on the second).
          child: Text(app.streakOn ? 'Want Bara to look out\nfor your streak?' : 'Want a gentle nudge\nnow and then?', textAlign: TextAlign.center, style: BaraText.t2),
        ),
        const SizedBox(height: 8),
        Text(line, textAlign: TextAlign.center, style: BaraText.call.copyWith(color: BaraColors.text2)),
        const SizedBox(height: 22),
        BaraButton('Continue', onTap: () => Navigator.of(c).pop(true)),
        const SizedBox(height: 8),
        BaraButton('Not now', kind: BtnKind.text, onTap: () => Navigator.of(c).pop(false)),
      ]),
    ),
  );
  if (!context.mounted) return false;
  if (go != true) {
    // Not now, or swiped away: the system prompt is still unspent.
    app.snoozeNotifyAsk();
    return false;
  }
  final granted = await showSystemAlert(
    context,
    title: '“BaraSteps” Would Like to Send You Notifications',
    message: 'Notifications may include alerts, sounds and icon badges. These can be configured in Settings.',
  );
  if (!context.mounted) return granted;
  app.setNotifyPermission(granted: granted);
  showBaraToast(
    context,
    granted ? 'Bara will only check in when it helps' : 'No notifications. You can turn them on in Settings',
    icon: granted ? 'bell' : 'info',
    top: true,
  );
  return granted;
}
