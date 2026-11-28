import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 13 · Daily goal completed. Source: B13-GoalComplete.dc.html on the canvas.
class B13GoalComplete extends StatelessWidget {
  const B13GoalComplete({super.key});

  /// A goal day is the moment an evening check-in obviously helps, so a
  /// new user who hasn't been asked yet is offered notifications here,
  /// after the celebration, before heading home.
  Future<void> _done(BuildContext context) async {
    if (context.appRead.shouldAskNotifications) await showNotifyPrimer(context);
    if (context.mounted) Nav.go(context, 'B11');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return BaraScreen(
      background: BaraColors.bg2,
      child: Stack(children: [
        // Celebration stage
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 470,
          child: Stack(children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 300)),
            Positioned(left: 60, bottom: 26, child: BaraArt(pose: BaraPose.goal, tone: app.tone, outfit: app.outfit, size: 270)),
          ]),
        ),
        // Content sheet overlapping the stage by 28 pt
        Positioned(
          left: 0,
          right: 0,
          top: 442,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            decoration: const BoxDecoration(color: BaraColors.vanilla, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Enter.step(1, Semantics(header: true, child: Text('You did it, ${app.name}', style: BaraText.t1))),
              const SizedBox(height: 6),
              Enter.step(2, Text('You passed your ${fmtInt(app.goal)}-step goal. Bara is doing a little happy dance.', style: BaraText.body.copyWith(color: BaraColors.text2))),
              const SizedBox(height: 18),
              Enter.step(
                3,
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Odometer('8,214', style: BaraText.num(BaraText.t2), delay: const Duration(milliseconds: 300)),
                      Text('steps', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                    ]),
                  ),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('6.1 km', style: BaraText.num(BaraText.t2)),
                      Text('distance', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                    ]),
                  ),
                  if (app.streakOn)
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Day ${app.streak}', style: BaraText.num(BaraText.t2).copyWith(color: BaraColors.sageInk)),
                        Text('walking streak', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                      ]),
                    ),
                ]),
              ),
              const SizedBox(height: 18),
              Enter.step(
                6,
                BaraTile(
                  padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                  onTap: () => Nav.push(context, 'D34'),
                  semanticLabel: 'You also reached Lantern Bath. A new stop on Hot Spring Trail',
                  child: Row(children: [
                    Container(
                      width: 52,
                      height: 52,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(color: const Color(0xFFF1E9DE), borderRadius: BorderRadius.circular(12)),
                      child: const Stack(clipBehavior: Clip.hardEdge, children: [
                        Positioned(left: -30, bottom: 0, child: SceneArt(env: SceneEnv.hotspring, width: 112, height: 86)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('You also reached Lantern Bath', style: BaraText.subb),
                        Text('A new stop on Hot Spring Trail', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    const BaraIcon('next', size: 18, color: BaraColors.text2),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          right: 16,
          top: 62,
          child: IconBtn(icon: 'close', size: 20, label: 'Close', onTap: () => Nav.go(context, 'B11')),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
            child: Row(children: [
              PressScale(
                onTap: () => shareToast(context, 'Your day card'),
                semanticLabel: 'Share my day',
                child: Container(
                  width: 64,
                  height: 54,
                  decoration: BoxDecoration(color: BaraColors.peach, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: const BaraIcon('share', size: 22, color: BaraColors.espresso),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: BaraButton('Done', onTap: () => _done(context))),
            ]),
          ),
        ),
      ]),
    );
  }
}
