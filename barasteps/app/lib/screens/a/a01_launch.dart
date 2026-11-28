import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// 01 · Launch. Source: A01-Launch.dc.html on the canvas.
/// The logo (app icon and wordmark) settles in, three paw prints step while the session
/// restores, then the app moves on to Welcome by itself (or on tap).
class A01Launch extends StatefulWidget {
  const A01Launch({super.key});

  @override
  State<A01Launch> createState() => _A01LaunchState();
}

class _A01LaunchState extends State<A01Launch> {
  bool _left = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), _next);
  }

  void _next() {
    if (!mounted || _left) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _left = true;
    Nav.go(context, 'A02');
  }

  @override
  Widget build(BuildContext context) => BaraScreen(
        child: Stack(children: [
          Positioned.fill(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -20),
                child: Enter(
                  kind: EnterKind.enter,
                  child: Semantics(
                    button: true,
                    label: 'BaraSteps. Opening',
                    excludeSemantics: true,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _next,
                        // The logo: app icon over the custom wordmark (brand/logo/kit).
                        child: const Column(mainAxisSize: MainAxisSize.min, children: [
                          BaraAppIcon(size: 120, shadow: true),
                          SizedBox(height: 22),
                          BaraWordmark(height: 40, semanticLabel: null),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 72,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const _PawLoader(),
              const SizedBox(height: 14),
              Text('Every step, a little adventure.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
            ]),
          ),
        ]),
      );
}

/// Three paw prints stepping in turn (`.paw-step`, 1.2 s, 0.3 s apart).
class _PawLoader extends StatelessWidget {
  const _PawLoader();

  // 0 → 35% → 100%: dim and low, bright and lifted, dim again.
  static double _lift(double phase) {
    if (phase < .35) return Curves.easeInOut.transform(phase / .35);
    return 1 - Curves.easeInOut.transform((phase - .35) / .65);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = BaraMotion.reduced(context);
    Widget paw(double k, {double rot = 0}) => Opacity(
          opacity: .18 + .82 * k,
          child: Transform.translate(
            offset: Offset(0, -3 * k),
            child: Transform.scale(
              scale: .9 + .1 * k,
              child: Transform.rotate(angle: rot, child: const BaraIcon('paw', size: 18, color: BaraColors.caramel)),
            ),
          ),
        );
    return Semantics(
      label: 'Loading',
      child: SizedBox(
        height: 28,
        child: LoopBuilder(
          period: const Duration(milliseconds: 1200),
          builder: (context, t, _) {
            double k(double delay) => reduced ? 1 : _lift((t - delay) % 1);
            return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
              // The CSS animation replaces the first paw's tilt while it runs.
              paw(k(0), rot: reduced ? -12 * 3.14159265 / 180 : 0),
              const SizedBox(width: 6),
              Padding(padding: const EdgeInsets.only(bottom: 8), child: paw(k(.25))),
              const SizedBox(width: 6),
              paw(k(.5)),
            ]);
          },
        ),
      ),
    );
  }
}
