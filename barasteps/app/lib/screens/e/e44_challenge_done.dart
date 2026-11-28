import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 44 · Challenge completed. Source: E44-ChallengeDone.dc.html on the canvas.
class E44ChallengeDone extends StatelessWidget {
  const E44ChallengeDone({super.key});

  @override
  Widget build(BuildContext context) {
    final reduced = BaraMotion.reduced(context);
    return BaraScreen(
      background: BaraColors.sageSoft,
      child: Stack(children: [
        // Sage stage: rising sun disc, meadow, Bara in the new sunhat.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 480,
          child: ClipRect(
            child: Stack(children: [
              Positioned(
                left: 95,
                top: 120,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduced ? 0 : 46, end: 0),
                  duration: reduced ? Duration.zero : const Duration(milliseconds: 1400),
                  curve: BaraMotion.easeOut,
                  builder: (context, y, child) => Transform.translate(offset: Offset(0, y), child: child),
                  child: Container(width: 200, height: 200, decoration: const BoxDecoration(color: BaraColors.peach, shape: BoxShape.circle)),
                ),
              ),
              const Positioned(left: 0, right: 0, bottom: 0, child: Opacity(opacity: .9, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 260))),
              const Positioned(
                left: 70,
                bottom: 30,
                child: BaraArt(pose: BaraPose.celebrating, outfit: BaraOutfit.sunhat, size: 250, semanticLabel: 'Bara celebrating in the straw sunhat'),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: BaraGeo.safeTop,
          child: NavBar(
            showBack: false,
            trailing: EIconBtn(icon: 'close', iconSize: 20, label: 'Close', onTap: () => Nav.back(context, fallback: 'E41')),
          ),
        ),
        // Sheet: the content scrolls above the docked buttons, never under them.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 380,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(color: BaraColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Enter.step(2, Semantics(header: true, child: Text('Sunrise Strolls, complete', style: BaraText.t1))),
                    const SizedBox(height: 4),
                    Text('Five walks before 9 am. Bara has never seen so many sunrises.', style: BaraText.call.copyWith(color: BaraColors.text2)),
                    const SizedBox(height: 14),
                    const Row(children: [
                      _Stat('5 of 5', 'morning walks', '5 of 5 morning walks'),
                      _Stat('6:48', 'earliest start', 'Earliest start 6:48 am'),
                      _Stat('19,240', 'steps', '19,240 steps'),
                    ]),
                    const SizedBox(height: 16),
                    Enter(
                      kind: EnterKind.pop,
                      delay: const Duration(milliseconds: 700),
                      child: BaraTile(
                        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                        child: Row(children: [
                          const BaraThumb(size: 52, radius: 14, baraSize: 72, offset: Offset(-10, 0), outfit: BaraOutfit.sunhat),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Straw sunhat', style: BaraText.subb),
                              Text('Added to your wardrobe', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
                child: Row(children: [
                  Expanded(
                    flex: 10,
                    child: BaraButton(
                      'Share',
                      icon: 'share',
                      kind: BtnKind.secondary,
                      onTap: () => showBaraToast(context, 'Sunrise Strolls card ready to share', icon: 'share', bottom: 112),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 14,
                    child: BaraButton('Wear it now', onTap: () {
                      context.appRead.setOutfit(BaraOutfit.sunhat);
                      Nav.push(context, 'D37');
                    }),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.a11y);
  final String value;
  final String label;
  final String a11y;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Semantics(
          label: a11y,
          child: ExcludeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: BaraText.num(BaraText.t2)),
              Text(label, style: BaraText.cap.copyWith(color: BaraColors.text2)),
            ]),
          ),
        ),
      );
}
