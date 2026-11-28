import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 32 · Environment detail. Source: D32-Environment.dc.html on the canvas.
///
/// Shows the place tapped on Explore ([DLocal.detailPlace]): Bamboo Grove
/// locked (the canvas state) or Meadow Path completed.
class D32Environment extends StatelessWidget {
  const D32Environment({super.key});

  @override
  Widget build(BuildContext context) {
    final trail = TrailInfo(context.app);
    final (tone, outfit) = DLocal.look(context.app);
    final days = trail.easyDays;
    final done = DLocal.detailPlace == SceneEnv.meadow;

    void keepWalking() {
      if (DLocal.detailFromJourney) {
        Nav.back(context, fallback: 'D33');
      } else {
        Nav.push(context, 'D33');
      }
    }

    return BaraScreen(
      child: Stack(children: [
        // Scene header, 360 pt. Decorative.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 360,
          child: ColoredBox(
            color: done ? const Color(0xFFFBEBDA) : const Color(0xFFEEF0E4),
            child: Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned(left: 0, right: 0, bottom: 0, child: DScene(env: done ? SceneEnv.meadow : SceneEnv.bamboo, width: 390, height: 300)),
              Positioned(left: 104, bottom: 14, child: BaraArt(pose: done ? BaraPose.resting : BaraPose.thinking, tone: tone, outfit: outfit, size: 180)),
            ]),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 130),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: BaraGeo.safeTop),
            DNav(leading: DRoundBtn(icon: 'back', label: 'Back', onTap: () => Nav.back(context, fallback: 'D31'))),
            const SizedBox(height: 222),
            Container(
              decoration: const BoxDecoration(color: BaraColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Semantics(header: true, child: Text(done ? 'Meadow Path' : 'Bamboo Grove', style: BaraText.t1))),
                  const SizedBox(width: 8),
                  done
                      ? const BaraTag('Completed', icon: 'check', bg: BaraColors.sageSoft, fg: BaraColors.sageInk)
                      : const BaraTag('Locked', icon: 'lock'),
                ]),
                const SizedBox(height: 6),
                Text(
                  done
                      ? 'Soft hills, wildflowers and a little wooden gate. The first trail you and Bara walked together.'
                      : 'A cool green tunnel of whispering bamboo, with a tiny tea house at the very end.',
                  style: BaraText.call.copyWith(color: BaraColors.text2),
                ),
                const SizedBox(height: 16),
                if (done)
                  const Row(children: [
                    Expanded(child: _Stat('5 of 5', 'stops visited')),
                    Expanded(child: _Stat('29 Oct', 'finished')),
                  ])
                else
                  const Row(children: [
                    Expanded(child: _Stat('40,000', 'steps, about 30 km')),
                    Expanded(child: _Stat('5', 'stops to discover')),
                  ]),
                const SizedBox(height: 16),
                if (done)
                  BaraTile(
                    child: Row(children: [
                      const IconWell('check', size: 32, color: BaraColors.sageInk),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Walked all the way', style: BaraText.subb),
                          Text('Every postcard from Meadow Path is in your collection.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                        ]),
                      ),
                    ]),
                  )
                else
                  BaraTile(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      const Text('How to open it', style: BaraText.subb),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: Track(value: trail.progress, height: 8)),
                        const SizedBox(width: 10),
                        Text('${trail.percent}%', style: BaraText.num(BaraText.cap)),
                      ]),
                      const SizedBox(height: 6),
                      Text(
                        'Finish Hot Spring Trail. ${fmtInt(trail.remaining)} steps to go, about $days easy ${days == 1 ? 'day' : 'days'}.',
                        style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2),
                      ),
                    ]),
                  ),
                const SizedBox(height: 18),
                Text(done ? 'You found' : 'You’ll find', style: BaraText.sec),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: done
                        ? const _Find(
                            well: BaraWell(size: 40, artSize: 48, tone: BaraTone.oat, outfit: BaraOutfit.scarf),
                            title: 'Meadow friends',
                            note: 'All 4 met',
                          )
                        : const _Find(
                            well: BaraWell(size: 40, artSize: 48, tone: BaraTone.locked),
                            title: 'A new friend',
                            note: 'Who could it be?',
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Find(
                      well: const IconWell('map', size: 40, iconSize: 20, framed: true),
                      title: '5 postcards',
                      note: done ? 'All collected' : 'One per stop',
                    ),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
        // One clear way forward; the lock is a note, not a dead button.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomCta(background: BaraColors.bg, children: [
            DBtn(label: 'Keep walking Hot Spring Trail', onTap: keepWalking),
            if (!done)
              Text(
                'Bamboo Grove opens after Hot Spring Trail.',
                textAlign: TextAlign.center,
                style: BaraText.cap.copyWith(color: BaraColors.text2),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: BaraText.num(BaraText.t3)),
        Text(label, style: BaraText.cap.copyWith(color: BaraColors.text2)),
      ]);
}

class _Find extends StatelessWidget {
  const _Find({required this.well, required this.title, required this.note});
  final Widget well;
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) => BaraTile(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          well,
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: BaraText.subb, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(note, style: BaraText.cap.copyWith(color: BaraColors.text2), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
      );
}
