import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 14 · Step detail. Source: B14-Steps.dc.html on the canvas.
class B14Steps extends StatelessWidget {
  const B14Steps({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final steps = app.stepsToday;
    final pct = (steps / app.goal * 100).round();
    // What a usual Wednesday looks like by 3 pm; the headline follows it.
    const usual = 5220;
    final headline = steps > usual
        ? 'Ahead of your usual Wednesday'
        : steps == usual
            ? 'Right in step with your usual Wednesday'
            : 'A quieter day so far, plenty of time';
    return BaraScreen(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: BaraGeo.safeTop),
        NavBar(
          title: 'Steps today',
          backLabel: 'Back to Today',
          onBack: () => Nav.back(context, fallback: 'B12'),
          trailing: IconBtn(icon: 'edit', size: 20, label: 'Edit daily goal', onTap: () => Nav.push(context, 'B20')),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 34),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 8),
              Center(
                child: Semantics(
                  label: '${fmtInt(steps)} of ${fmtInt(app.goal)} steps, $pct percent of your goal',
                  image: true,
                  excludeSemantics: true,
                  child: SizedBox(
                    width: 228,
                    height: 228,
                    child: Stack(clipBehavior: Clip.none, children: [
                      StepRing(
                        value: app.goalProgress,
                        child: Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('3:10 pm', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                            Odometer(fmtInt(steps), style: BaraText.bigNum),
                            Text('of ${fmtInt(app.goal)}', style: BaraText.num(BaraText.sub.copyWith(color: BaraColors.text2))),
                          ]),
                        ),
                      ),
                      Positioned(right: -6, bottom: -4, child: BaraArt(pose: BaraPose.walking, tone: app.tone, outfit: app.outfit, size: 88)),
                    ]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Enter.step(
                  3,
                  BaraCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(headline, style: BaraText.subb),
                      const SizedBox(height: 2),
                      Text('By 3 pm you normally have about ${fmtInt(usual)} steps.', style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2)),
                      const SizedBox(height: 12),
                      _CompareBar(label: 'Today', value: steps / app.goal, number: fmtInt(steps), muted: false),
                      const SizedBox(height: 8),
                      _CompareBar(label: 'Usual', value: usual / app.goal, number: fmtInt(usual), muted: true),
                    ]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: BaraGroup(children: [
                  BaraRow(
                    leading: const IconWell('chart'),
                    title: 'Hour by hour',
                    trailing: Text('Peak 1 pm', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                    chevron: true,
                    semanticLabel: 'Hour by hour, peak 1 pm',
                    onTap: () => Nav.push(context, 'B19'),
                  ),
                  BaraRow(leading: const IconWell('route'), title: 'Distance', trailing: Text('4.3 km', style: BaraText.num(BaraText.subb))),
                  BaraRow(leading: const IconWell('clock'), title: 'Walking time', trailing: Text('58 min', style: BaraText.num(BaraText.subb))),
                  BaraRow(leading: const IconWell('steps'), title: 'Average cadence', trailing: Text('104 steps/min', style: BaraText.num(BaraText.subb))),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                child: Text('From iPhone and Apple Watch via Apple Health. Duplicates are merged automatically.', style: BaraText.cap.copyWith(color: BaraColors.text2)),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _CompareBar extends StatelessWidget {
  const _CompareBar({required this.label, required this.value, required this.number, required this.muted});
  final String label;
  final double value;
  final String number;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final style = muted ? BaraText.cap.copyWith(color: BaraColors.text2) : BaraText.cap;
    return Row(children: [
      SizedBox(width: 58, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(label, style: style))),
      const SizedBox(width: 10),
      Expanded(child: Track(value: value, height: 8, color: muted ? const Color(0xFFD9C3AD) : BaraColors.caramel)),
      const SizedBox(width: 10),
      SizedBox(width: 44, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: Text(number, textAlign: TextAlign.right, style: BaraText.num(style)))),
    ]);
  }
}
