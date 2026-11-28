import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 40 · Collection complete. Source: D40-SetComplete.dc.html on the canvas.
class D40SetComplete extends StatelessWidget {
  const D40SetComplete({super.key});

  static Widget _pop(int delayMs, Widget child) => Enter(kind: EnterKind.pop, delay: Duration(milliseconds: delayMs), child: child);

  @override
  Widget build(BuildContext context) => BaraScreen(
        child: Stack(children: [
          // Group photo stage, 440 pt.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 440,
            child: Semantics(
              image: true,
              label: 'Group photo: Bara, Mochi, Cocoa and Yuzu celebrating in the meadow',
              child: ExcludeSemantics(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(color: BaraColors.peachSoft, borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
                  child: Stack(children: [
                    const Positioned(left: 0, right: 0, bottom: 0, child: DScene(env: SceneEnv.meadow, width: 390, height: 260)),
                    Positioned(
                      left: -6,
                      bottom: 34,
                      child: _pop(150, const BaraArt(pose: BaraPose.celebrating, tone: BaraTone.oat, outfit: BaraOutfit.scarf, size: 126)),
                    ),
                    Positioned(
                      left: 260,
                      bottom: 34,
                      child: _pop(600, const BaraArt(pose: BaraPose.celebrating, tone: BaraTone.honey, outfit: BaraOutfit.sunhat, size: 126)),
                    ),
                    Positioned(left: 76, bottom: 20, child: _pop(300, const BaraArt(pose: BaraPose.goal, size: 150))),
                    Positioned(
                      left: 168,
                      bottom: 22,
                      child: _pop(450, const BaraArt(pose: BaraPose.encouraging, tone: BaraTone.mocha, outfit: BaraOutfit.beanie, size: 144)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: BaraGeo.safeTop),
              DNav(trailing: DRoundBtn(icon: 'close', iconSize: 20, label: 'Close', onTap: () => Nav.back(context, fallback: 'D35'))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(children: [
                  Semantics(
                    header: true,
                    label: 'The Meadow gang is all here',
                    // Line break mirrors the canvas `text-wrap: balance`.
                    child: const ExcludeSemantics(child: Text('The Meadow\ngang is all here', textAlign: TextAlign.center, style: BaraText.t1)),
                  ),
                  const SizedBox(height: 4),
                  Text('All four Meadow friends found.', textAlign: TextAlign.center, style: BaraText.sub.copyWith(color: BaraColors.text2)),
                ]),
              ),
              const SizedBox(height: 280),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Enter.step(
                  8,
                  Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    BaraTile(
                      child: Row(children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: BaraColors.peach, shape: BoxShape.circle, border: Border.all(color: BaraColors.caramel, width: 3)),
                          alignment: Alignment.center,
                          child: const BaraIcon('leaf', size: 22, color: BaraColors.cocoa),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Golden sprout unlocked', style: BaraText.subb),
                            Text('Bara’s leaf now glows on special days.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    const Text('Next set', style: BaraText.sec),
                    const SizedBox(height: 8),
                    BaraCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      onTap: () => Nav.go(context, 'D35'),
                      semanticLabel: 'Next set, Onsen friends, 1 of 4 found. Walk the hot springs to find them',
                      child: ExcludeSemantics(
                        child: Row(children: [
                          const SizedBox(
                            width: 116,
                            height: 44,
                            child: Stack(children: [
                              Positioned(
                                left: 0,
                                top: 0,
                                child: BaraWell(size: 44, artSize: 52, tone: BaraTone.mocha, outfit: BaraOutfit.backpack),
                              ),
                              Positioned(left: 36, top: 0, child: _LockedWell()),
                              Positioned(left: 72, top: 0, child: _LockedWell()),
                            ]),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('Onsen friends, 1 of 4', style: BaraText.subb),
                              Text('Walk the hot springs to find them', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                            ]),
                          ),
                          const SizedBox(width: 10),
                          const BaraIcon('next', size: 16, color: BaraColors.text3),
                        ]),
                      ),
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
              child: Row(children: [
                DBtn(
                  icon: 'share',
                  iconSize: 22,
                  width: 64,
                  hPad: 0,
                  bg: BaraColors.peach,
                  fg: BaraColors.espresso,
                  semanticLabel: 'Share group photo',
                  onTap: () => showBaraToast(context, 'Group photo ready to share', icon: 'share'),
                ),
                const SizedBox(width: 10),
                Expanded(child: DBtn(label: 'See my friends', onTap: () => Nav.go(context, 'D35'))),
              ]),
            ),
          ),
        ]),
      );
}

/// A locked silhouette overlapping the previous well by 8 pt.
class _LockedWell extends StatelessWidget {
  const _LockedWell();

  @override
  Widget build(BuildContext context) => BaraWell(
        size: 44,
        artSize: 52,
        dx: -6,
        dy: -4,
        tone: BaraTone.locked,
        bg: const Color(0xFFF4EBE0),
        border: Border.all(color: BaraColors.surface, width: 2),
      );
}
