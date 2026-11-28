import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 04 · Create account. Source: A04-CreateAccount.dc.html on the canvas.
class A04CreateAccount extends StatelessWidget {
  const A04CreateAccount({super.key});

  @override
  Widget build(BuildContext context) => BaraScreen(
        child: Stack(children: [
          Positioned.fill(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: BaraGeo.safeTop),
              const OnbNav(step: 1, back: 'A03'),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 132,
                    height: 132,
                    clipBehavior: Clip.antiAlias,
                    decoration: const BoxDecoration(color: BaraColors.bg2, shape: BoxShape.circle),
                    child: const Stack(children: [
                      Positioned(left: -4, top: 2, child: BaraArt(pose: BaraPose.thinking, size: 140)),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  const Text('Keep your walks safe', style: BaraText.t1),
                  const SizedBox(height: 10),
                  Text(
                    'An account keeps Bara, your streak and every friend you collect, even if you switch phones.',
                    style: BaraText.body.copyWith(color: BaraColors.text2),
                  ),
                ]),
              ),
              const SizedBox(height: 32),
              Enter.step(
                2,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(children: [
                    OnbButton(
                      label: 'Continue with Apple',
                      icon: 'apple',
                      bg: const Color(0xFF000000),
                      fg: const Color(0xFFFFFFFF),
                      onTap: () => Nav.push(context, 'A07'),
                    ),
                    const SizedBox(height: 12),
                    BaraButton('Continue with email', kind: BtnKind.outline, icon: 'mail', onTap: () => Nav.push(context, 'A05')),
                  ]),
                ),
              ),
              const SizedBox(height: 28),
              Enter.step(
                4,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: BaraTile(
                    padding: const EdgeInsets.all(16),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const IconWell('shield'),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Private by design', style: BaraText.subb),
                          const SizedBox(height: 2),
                          Text(
                            'Your health data stays in Apple Health. BaraSteps reads only steps and walking distance, and never sells your data.',
                            style: BaraText.fn.copyWith(color: BaraColors.text2),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          // The sentence stays as one line of fine print; the two links sit on
          // their own line below it, each with a full 44 pt touch target.
          // bottom 27 keeps the text where it was (44 pt row, 18 pt text).
          Positioned(
            left: 20,
            right: 20,
            bottom: 27,
            child: DefaultTextStyle(
              style: BaraText.fn.copyWith(color: BaraColors.text2),
              textAlign: TextAlign.center,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('By continuing you agree to the'),
                Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  _Link('Terms', onTap: () => Nav.push(context, 'E49')),
                  const Text('and'),
                  _Link('Privacy Policy', onTap: () => Nav.push(context, 'E49')),
                ]),
              ]),
            ),
          ),
        ]),
      );
}

/// Underlined caramel inline link.
class _Link extends StatelessWidget {
  const _Link(this.label, {required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        label: label,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    label,
                    style: BaraText.fn.copyWith(color: BaraColors.caramelInk, decoration: TextDecoration.underline, decorationColor: BaraColors.caramelInk),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
