import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// 10 · Ready. Source: A10-Notifications.dc.html on the canvas.
///
/// Setup ends here on a win, with no permission prompt. Notifications are
/// asked later, right after the first goal day, when an evening check-in
/// obviously helps (see `showNotifyPrimer`): asking at launch spends the
/// one system prompt before it means anything.
class A10Notifications extends StatelessWidget {
  const A10Notifications({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return BaraScreen(
      child: Stack(children: [
        Positioned.fill(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 560,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
              child: const Stack(children: [
                Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 320)),
                Positioned(left: 70, bottom: 44, child: Enter(kind: EnterKind.pop, alignment: Alignment.bottomCenter, child: BaraArt(pose: BaraPose.celebrating, size: 250))),
              ]),
            ),
            Enter.step(
              4,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: Column(children: [
                  Semantics(header: true, child: Text('You’re all set, ${app.name}', textAlign: TextAlign.center, style: BaraText.t1)),
                  const SizedBox(height: 8),
                  Text(
                    'Bara is waiting on the path. Your first ${fmtInt(app.goal)} steps start now.',
                    textAlign: TextAlign.center,
                    style: BaraText.body.copyWith(color: BaraColors.text2),
                  ),
                ]),
              ),
            ),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomCta(children: [
            BaraButton('Let’s go', onTap: () {
              // A brand-new account: notifications haven't been asked yet.
              context.appRead.resetNotifyPermission();
              Nav.go(context, 'B11');
            }),
          ]),
        ),
      ]),
    );
  }
}
