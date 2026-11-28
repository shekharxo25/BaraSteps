import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 43 · Challenge progress. Source: E43-ChallengeProgress.dc.html on the canvas.
class E43ChallengeProgress extends StatefulWidget {
  const E43ChallengeProgress({super.key});

  @override
  State<E43ChallengeProgress> createState() => _E43ChallengeProgressState();
}

class _E43ChallengeProgressState extends State<E43ChallengeProgress> {
  static const _raw = <(String, int?)>[('M', 8620), ('T', 7180), ('W', 8214), ('T', null), ('F', null), ('S', null), ('S', null)];

  /// Screen-local in the preview. Leaving is reversible, so it happens at
  /// once and the toast offers Undo instead of a confirm sheet.
  bool _left = false;

  void _leave() {
    setState(() => _left = true);
    showBaraToast(context, 'You left Hot Spring Week', icon: 'flag', bottom: 40, action: 'Undo', onAction: _rejoin);
  }

  void _rejoin() {
    if (!mounted || !_left) return;
    setState(() => _left = false);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.app.name;
    final reduced = BaraMotion.reduced(context);
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(
            title: 'Hot Spring Week',
            backLabel: 'Back to challenges',
            onBack: () => Nav.back(context, fallback: 'E41'),
            trailing: _left ? null : EIconBtn(icon: 'flag', label: 'Leave challenge', onTap: _leave),
          ),
          if (_left)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Semantics(
                liveRegion: true,
                child: BaraTile(
                  padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                  color: BaraColors.peachSoft,
                  borderColor: const Color(0x00000000),
                  child: Row(children: [
                    Expanded(child: Text('You left this challenge. Your steps still count toward your days.', style: BaraText.fn.copyWith(color: BaraColors.text2))),
                    const SizedBox(width: 8),
                    BaraButton('Rejoin', kind: BtnKind.text, expand: false, semanticLabel: 'Rejoin Hot Spring Week', onTap: _rejoin),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Semantics(
            label: '24,014 of 50,000 steps, 48 percent, 4 days left',
            image: true,
            child: ExcludeSemantics(
              child: SizedBox(
                height: 250,
                child: Stack(children: [
                  Positioned(
                    left: 0,
                    top: 30,
                    width: 390,
                    height: 190,
                    child: GrowTo(
                      value: .48,
                      delay: const Duration(milliseconds: 200),
                      builder: (t) => CustomPaint(painter: _GaugePainter(t)),
                    ),
                  ),
                  const Positioned(left: 0, right: 0, top: 92, child: Center(child: BaraArt(pose: BaraPose.encouraging, size: 130))),
                  Positioned(left: 30, top: 212, child: Text('0', style: BaraText.cap.copyWith(color: BaraColors.text2))),
                  Positioned(right: 26, top: 212, child: Text('50,000', style: BaraText.num(BaraText.cap.copyWith(color: BaraColors.text2)))),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [
              const Odometer('24,014', style: BaraText.bigNum, delay: Duration(milliseconds: 200)),
              Text('25,986 to go, 4 days left', textAlign: TextAlign.center, style: BaraText.sub.copyWith(color: BaraColors.text2)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Enter(
              kind: EnterKind.pop,
              delay: const Duration(milliseconds: 250),
              alignment: Alignment.topCenter,
              duration: const Duration(milliseconds: 460),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: BaraColors.elevated, borderRadius: BorderRadius.circular(18), boxShadow: BaraShadows.sh1),
                child: Text('About 6,500 a day finishes it. That’s very you, $name.', textAlign: TextAlign.center, style: BaraText.sub.copyWith(fontWeight: FontWeight.w500)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: BaraCard(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Day by day', style: BaraText.subb),
                const SizedBox(height: 10),
                Semantics(
                  label: 'Monday 8,620, Tuesday 7,180, Wednesday 8,214 so far. Thursday to Sunday upcoming with a suggested 6,500 each.',
                  image: true,
                  child: ExcludeSemantics(
                    child: SizedBox(
                      height: 96,
                      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        for (var i = 0; i < _raw.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(child: _DayBar(value: _raw[i].$2, index: i, reduced: reduced)),
                        ],
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: Row(children: [
                    for (var i = 0; i < _raw.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: Text(_raw[i].$1, textAlign: TextAlign.center, style: BaraText.cap.copyWith(color: BaraColors.text2))),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: BaraTile(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                const IconWell('gift'),
                const SizedBox(width: 12),
                Expanded(child: Text('Reward: Onsen towel hat', style: BaraText.sub)),
                const SizedBox(width: 12),
                Text('Sun 30 Nov', style: BaraText.cap.copyWith(color: BaraColors.text2)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// One column of the day-by-day chart; grows up from the baseline (`.m-bar`).
class _DayBar extends StatelessWidget {
  const _DayBar({required this.value, required this.index, required this.reduced});
  final int? value;
  final int index;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final future = value == null;
    final v = value ?? 6500;
    final h = (v / 9000 * 72).roundToDouble();
    final label = future ? '6.5k' : '${(v / 1000).toStringAsFixed(1)}k';
    final bar = SizedBox(
      height: h,
      width: double.infinity,
      child: future
          ? CustomPaint(painter: DashedRRectPainter())
          : DecoratedBox(decoration: BoxDecoration(color: BaraColors.caramel, borderRadius: BorderRadius.circular(6))),
    );
    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Text(label, style: eText(10, weight: FontWeight.w600, height: 12, color: BaraColors.text2).copyWith(fontFeatures: BaraText.tab)),
      const SizedBox(height: 6),
      // Each bar grows for 260 ms after a 40 ms stagger: the last lands at 500 ms.
      TweenAnimationBuilder<double>(
        tween: Tween(begin: reduced ? 1 : 0, end: 1),
        duration: reduced ? Duration.zero : Duration(milliseconds: 260 + index * 40),
        curve: _Delayed(index * 40 / (260 + index * 40), BaraMotion.easeOut),
        builder: (context, t, child) => Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1, t, 1),
          child: child,
        ),
        child: bar,
      ),
    ]);
  }
}

/// Holds at 0 for the first [start] fraction, then runs [curve].
class _Delayed extends Curve {
  const _Delayed(this.start, this.curve);
  final double start;
  final Curve curve;

  @override
  double transformInternal(double t) => t <= start ? 0 : curve.transform((t - start) / (1 - start));
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: const Offset(195, 170), radius: 120);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, p..color = BaraColors.track);
    if (t > 0) canvas.drawArc(rect, math.pi, math.pi * t, false, p..color = BaraColors.caramel);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.t != t;
}
