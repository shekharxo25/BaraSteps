import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 29 · Monthly recap. Source: C29-MonthlyRecap.dc.html on the canvas.
class C29MonthlyRecap extends StatelessWidget {
  const C29MonthlyRecap({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return BaraScreen(
      child: Stack(
        children: [
          // Seasonal scene header (decorative)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 330,
            child: ExcludeSemantics(
              child: Container(
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(color: CColors.recapPeach),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned(left: 0, right: 0, bottom: -56, child: SceneArt(env: SceneEnv.orchard, width: 390, height: 240)),
                    Positioned(
                      left: 130,
                      bottom: 6,
                      child: BaraArt(pose: BaraPose.resting, tone: app.tone, outfit: BaraOutfit.scarf, size: 170),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: BaraGeo.safeTop),
                CNav(
                  trailing: IconBtn(icon: 'share', size: 20, label: 'Share October recap', onTap: () => cShare(context, 'Your October recap is ready to share')),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                  child: Semantics(header: true, child: Text('Your October with Bara', style: BaraText.t1)),
                ),
                const SizedBox(height: 164),
                Enter.step(
                  2,
                  Container(
                    constraints: const BoxConstraints(minHeight: BaraGeo.screenH - 311),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 34),
                    decoration: const BoxDecoration(
                      color: BaraColors.bg,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 13, child: _Big(fmtInt(kOctSteps), 'steps')),
                            Expanded(flex: 10, child: _Big(kmFor(kOctSteps), 'km')),
                            const Expanded(flex: 8, child: _Big('$kOctGoalDays', 'goal days', color: BaraColors.sageInk)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const CTag('12% more than September', icon: 'trend', bg: BaraColors.sageSoft, fg: CColors.sageDeep),
                        const SizedBox(height: 22),
                        Semantics(header: true, child: Text('Chapters', style: BaraText.sec)),
                        const SizedBox(height: 10),
                        Enter.step(5, const _Timeline()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big(this.value, this.label, {this.color = BaraColors.text});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$value $label',
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Scales down rather than overflowing its column at large text.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, maxLines: 1, style: BaraText.num(BaraText.t1).copyWith(color: color)),
        ),
        Text(label, style: capC2),
      ],
    ),
  );
}

class _Timeline extends StatelessWidget {
  const _Timeline();

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned(left: 6, top: 8, bottom: 12, width: 2, child: ColoredBox(color: Color(0x1F29231F))),
      Padding(
        padding: const EdgeInsets.only(left: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Chapter(dot: BaraColors.caramel, date: '3 October', title: 'Your first 10,000-step day'),
            const SizedBox(height: 14),
            _Chapter(
              dot: BaraColors.sage,
              date: '14 October',
              title: 'Mochi joined your walks',
              thumb: const CBaraThumb(pose: BaraPose.idle, tone: BaraTone.oat, outfit: BaraOutfit.scarf, size: 48, artSize: 60, dx: -6, dy: -2, radius: 14, bg: BaraColors.bg2),
            ),
            const SizedBox(height: 14),
            const _Chapter(dot: BaraColors.cocoa, date: '29 October', title: 'Meadow Path complete. Hot Spring Trail opened.'),
          ],
        ),
      ),
    ],
  );
}

class _Chapter extends StatelessWidget {
  const _Chapter({required this.dot, required this.date, required this.title, this.thumb});
  final Color dot;
  final String date;
  final String title;
  final Widget? thumb;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$date, $title',
    excludeSemantics: true,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -21 - 3,
          top: 4 - 3,
          child: Container(
            width: 18,
            height: 18,
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: BaraColors.bg, shape: BoxShape.circle),
            child: DecoratedBox(
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(date, style: capC2),
                  Text(title, style: BaraText.subb),
                ],
              ),
            ),
            if (thumb != null) ...[const SizedBox(width: 10), thumb!],
          ],
        ),
      ],
    ),
  );
}
