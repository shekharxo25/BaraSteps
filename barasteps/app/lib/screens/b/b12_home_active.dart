import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 12 · Today (active progress). Source: B12-HomeActive.dc.html on the canvas.
class B12HomeActive extends StatelessWidget {
  const B12HomeActive({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final steps = app.stepsToday;
    final goal = app.goal;
    final frac = app.goalProgress;
    final pct = (steps / goal * 100).round();
    final left = app.stepsLeft;
    final walk = WalkSession.instance;
    final trailPct = (app.journeySteps / app.journeyLength * 100).round();
    return BaraScreen(
      tab: 'today',
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          const TodayHeader(greeting: 'Good afternoon'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Stage(children: [
              const Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 350, height: 210)),
              Positioned(left: 128, bottom: 34, child: BaraArt(pose: BaraPose.walking, tone: app.tone, outfit: app.outfit, size: 172)),
              const Positioned(left: 14, right: 14, top: 14, child: _DeltaToast()),
            ]),
          ),
          Semantics(
            label: '${fmtInt(steps)} of ${fmtInt(goal)} steps, $pct percent. Open step detail',
            button: true,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Nav.push(context, 'B14'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Odometer(fmtInt(steps), style: BaraText.heroNum),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Text('/ ${fmtInt(goal)} steps', style: BaraText.num(BaraText.sub.copyWith(color: BaraColors.text2))),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Text('$pct%', style: BaraText.num(BaraText.hl.copyWith(color: BaraColors.caramelInk))),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, c) => SizedBox(
                      height: 12,
                      child: Stack(clipBehavior: Clip.none, children: [
                        SizedBox(width: c.maxWidth, child: Track(value: frac, height: 12)),
                        for (final m in const [.25, .5, .75])
                          Positioned(
                            left: c.maxWidth * m,
                            top: 3,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: frac >= m + 6 / c.maxWidth ? BaraColors.vanilla : const Color(0x2E29231F)),
                            ),
                          ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Started 7:02', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                    Text('Synced just now', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                  ]),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: walk.minimised && walk.inProgress
                ? const WalkPill()
                : BaraCard(
                    padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(left > 0 ? '${fmtInt(left)} to go' : 'Goal reached', style: BaraText.num(BaraText.subb)),
                          const SizedBox(height: 2),
                          Text(
                            left > 0 ? 'A ${(left / 107).round().clamp(1, 600)}-minute stroll would finish today’s goal.' : 'Every extra step still moves Bara along the trail.',
                            style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      // The 40 pt button sits in a 44 pt tall touch target.
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: () => Nav.push(context, 'B15'),
                        child: SizedBox(
                          height: 44,
                          child: Center(widthFactor: 1, child: BaraButton('Walk', icon: 'play', small: true, onTap: () => Nav.push(context, 'B15'))),
                        ),
                      ),
                    ]),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            child: StatTrio(flex: app.streakOn ? const [10, 10, 10] : const [10, 10, 12], cells: [
              const StatCell(label: 'Distance', value: '4.3 ', unit: 'km'),
              const StatCell(label: 'Walking time', value: '58 ', unit: 'min'),
              if (app.streakOn)
                StatCell(
                  label: 'Streak',
                  value: '${app.streak} ',
                  unit: 'days',
                  valueColor: BaraColors.sageInk,
                  unitColor: BaraColors.sageInk,
                  onTap: () => Nav.push(context, 'C25'),
                  semanticLabel: '${app.streak}-day streak. Open streak',
                )
              else
                // Holdout control arm: the trail stat from Today (morning).
                StatCell(
                  label: 'Hot Spring Trail',
                  value: '$trailPct',
                  unit: '%',
                  onTap: () => Nav.push(context, 'D33'),
                  semanticLabel: 'Hot Spring Trail, $trailPct percent. Open journey',
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// "+1,320 steps since lunch" delta toast inside the stage.
class _DeltaToast extends StatelessWidget {
  const _DeltaToast();

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Enter(
          kind: EnterKind.toastDown,
          delay: const Duration(milliseconds: 300),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xF0FFFCF7), borderRadius: BorderRadius.circular(14), boxShadow: BaraShadows.sh1),
            child: Row(children: [
              const IconWell('steps'),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '+1,320 steps', style: BaraText.num(const TextStyle(fontWeight: FontWeight.w700))),
                    const TextSpan(text: ' since lunch. Bara’s been trotting along beside you.'),
                  ]),
                  style: BaraText.fn,
                ),
              ),
            ]),
          ),
        ),
      );
}
