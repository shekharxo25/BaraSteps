import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// 02 · Welcome. Source: A02-Welcome.dc.html on the canvas.
class A02Welcome extends StatelessWidget {
  const A02Welcome({super.key});

  @override
  Widget build(BuildContext context) => BaraScreen(
        child: Stack(children: [
          Positioned.fill(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                height: 508,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
                child: const Stack(children: [
                  Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 300)),
                  Positioned(left: 66, bottom: 40, child: BaraArt(pose: BaraPose.encouraging, size: 258, semanticLabel: 'Bara waving hello')),
                  Positioned(
                    top: 76,
                    left: 0,
                    right: 0,
                    child: Center(child: BaraWordmark(height: 30, color: BaraColors.cocoa, header: true)),
                  ),
                ]),
              ),
              Enter.step(
                3,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Your walking buddy', style: BaraText.lt),
                    const SizedBox(height: 12),
                    Text(
                      'Walk with Bara and watch your everyday steps turn into small adventures. A little walk goes a long way.',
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
            child: Enter.step(
              5,
              BottomCta(children: [
                BaraButton('Get started', onTap: () => Nav.push(context, 'A03')),
                const _SignInLink(),
              ]),
            ),
          ),
        ]),
      );
}

/// `.btn.btn-t` with an espresso question and a caramel "Sign in".
class _SignInLink extends StatelessWidget {
  const _SignInLink();

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: () => Nav.push(context, 'A04'),
        semanticLabel: 'Already have an account? Sign in',
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: ExcludeSemantics(
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Already have an account?', style: BaraText.button.copyWith(color: BaraColors.text)),
              const SizedBox(width: 6),
              Text('Sign in', style: BaraText.button.copyWith(color: BaraColors.caramelInk)),
            ]),
          ),
        ),
      );
}
