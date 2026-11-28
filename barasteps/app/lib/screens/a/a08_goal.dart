import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 08 · Walking goal. Source: A08-Goal.dc.html on the canvas.
/// ±500 stepper (2,000–30,000) with a rolling number, three presets, and
/// Bara idling, walking or running to match the goal.
class A08Goal extends StatefulWidget {
  const A08Goal({super.key});

  @override
  State<A08Goal> createState() => _A08GoalState();
}

class _A08GoalState extends State<A08Goal> {
  static const _min = 2000, _max = 30000, _step = 500;
  static const _presets = [('Gentle', 5000, ''), ('Steady', 8000, 'Recommended'), ('Lively', 10000, '')];

  int _goal = 8000;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      _seeded = true;
      _goal = context.appRead.goal.clamp(_min, _max);
    }
  }

  void _set(int v) => setState(() => _goal = v.clamp(_min, _max));

  @override
  Widget build(BuildContext context) {
    final g = _goal;
    final km = (g * 0.74 / 1000).toStringAsFixed(1);
    final pose = g <= 5000 ? BaraPose.idle : (g <= 10000 ? BaraPose.walking : BaraPose.running);

    return BaraScreen(
      child: OnbPage(
        bottom: BottomCta(children: [
          BaraButton('Set my goal', onTap: () {
            context.appRead.setGoal(_goal);
            Nav.push(context, 'A09');
          }),
        ]),
        children: [
          const OnbNav(step: 5, back: 'A07'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Pick a daily step goal', style: BaraText.t1),
              const SizedBox(height: 8),
              Text('Start where it feels easy. You can change it any time.', style: BaraText.body.copyWith(color: BaraColors.text2)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Container(
              height: 300,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(32)),
              child: Column(children: [
                const SizedBox(height: 14),
                BaraArt(pose: pose, size: 140),
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _RoundBtn(icon: 'minus', label: 'Decrease goal by 500 steps', onTap: g > _min ? () => _set(g - _step) : null),
                  const SizedBox(width: 18),
                  // Scales down rather than overflowing at large text sizes.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Semantics(
                        label: 'Daily goal',
                        value: '${fmtInt(g)} steps, about $km kilometres',
                        increasedValue: '${fmtInt((g + _step).clamp(_min, _max))} steps',
                        decreasedValue: '${fmtInt((g - _step).clamp(_min, _max))} steps',
                        onIncrease: () => _set(g + _step),
                        onDecrease: () => _set(g - _step),
                        liveRegion: true,
                        child: ExcludeSemantics(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 170),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Odometer(fmtInt(g), style: BaraText.heroNum, fast: true),
                              Text('steps a day, about $km km', style: BaraText.num(BaraText.sub).copyWith(color: BaraColors.text2)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 18),
                  _RoundBtn(icon: 'plus', label: 'Increase goal by 500 steps', onTap: g < _max ? () => _set(g + _step) : null),
                ]),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Semantics(
              label: 'Suggested goals',
              child: Row(children: [
                for (var i = 0; i < _presets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _Preset(name: _presets[i].$1, value: _presets[i].$2, tag: _presets[i].$3, on: g == _presets[i].$2, onTap: () => _set(_presets[i].$2))),
                ],
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Text(
              'Steady is a comfortable everyday target for most people. After your first week Bara may suggest a nudge up or down.',
              style: BaraText.fn.copyWith(color: BaraColors.text2),
            ),
          ),
        ],
      ),
    );
  }
}

/// 52 pt white stepper button; dims and stops at the limits.
class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: .92,
        onTap: onTap,
        semanticLabel: label,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: onTap == null ? .35 : 1,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: BaraColors.elevated, shape: BoxShape.circle, border: Border.all(color: BaraColors.sep)),
            alignment: Alignment.center,
            child: BaraIcon(icon, size: 22, weight: 2.2, color: BaraColors.text),
          ),
        ),
      );
}

/// Preset radio tile (84 pt, taller when text is large).
class _Preset extends StatelessWidget {
  const _Preset({required this.name, required this.value, required this.tag, required this.on, required this.onTap});
  final String name;
  final int value;
  final String tag;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        child: PressScale(
          onTap: onTap,
          semanticLabel: '$name, ${fmtInt(value)} steps${tag.isEmpty ? '' : ', $tag'}',
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 84),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: on ? BaraColors.elevated : BaraColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: on ? BaraColors.espresso : BaraColors.sep, width: 1.5),
            ),
            child: ExcludeSemantics(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(name, style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13, height: 16 / 13, color: BaraColors.text2)),
                const SizedBox(height: 2),
                Text(fmtInt(value), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 19, height: 24 / 19, fontFeatures: BaraText.tab, color: BaraColors.text)),
                if (tag.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(tag, style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 11, height: 14 / 11, color: BaraColors.sageInk)),
                ] else
                  const SizedBox(height: 2),
              ]),
            ),
          ),
        ),
      );
}
