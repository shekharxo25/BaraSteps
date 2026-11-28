import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 31 · Explore. Source: D31-Explore.dc.html on the canvas.
class D31Explore extends StatelessWidget {
  const D31Explore({super.key});

  static const _places = [
    _Place('Bamboo Grove', 'Opens after Hot Spring Trail', SceneEnv.bamboo, 'lock', 'D32', Color(0xFFEEF0E4), .75),
    _Place('Meadow Path', 'Completed 29 Oct', SceneEnv.meadow, 'check', 'D32', Color(0xFFFBEBDA), 1),
    _Place('Autumn Orchard', 'Premium, 30,000 steps', SceneEnv.orchard, 'crown', 'E47', Color(0xFFF6E6D2), 1),
    _Place('Moonlit Lake', 'Premium, 35,000 steps', SceneEnv.lake, 'crown', 'E47', Color(0xFF3A322D), 1),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final trail = TrailInfo(app);
    final (tone, outfit) = DLocal.look(app);
    return BaraScreen(
      tab: 'explore',
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 52,
              child: Align(alignment: Alignment.centerLeft, child: Semantics(header: true, child: const Text('Explore', style: BaraText.lt))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Semantics(
              label: 'Explore sections',
              child: const NavSeg(options: ['Journeys', 'Challenges'], routes: ['D31', 'E41'], index: 0),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Enter(
              kind: EnterKind.enter,
              child: _JourneyCard(trail: trail, tone: tone, outfit: outfit),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(header: true, child: const Text('Places to walk', style: BaraText.hl)),
              const SizedBox(height: 10),
              for (var r = 0; r < 2; r++) ...[
                if (r > 0) const SizedBox(height: 10),
                // Tiles in a row share a height when a note wraps.
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var c = 0; c < 2; c++) ...[
                      if (c > 0) const SizedBox(width: 10),
                      Expanded(
                        child: Enter(
                          delay: Duration(milliseconds: 200 + (r * 2 + c) * 70),
                          child: _PlaceTile(_places[r * 2 + c]),
                        ),
                      ),
                    ],
                  ]),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Place {
  const _Place(this.name, this.note, this.env, this.icon, this.route, this.sky, this.opacity);
  final String name;
  final String note;
  final SceneEnv env;
  final String icon;
  final String route;
  final Color sky;
  final double opacity;
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.trail, required this.tone, required this.outfit});
  final TrailInfo trail;
  final BaraTone tone;
  final BaraOutfit outfit;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: () => Nav.push(context, 'D33'),
        semanticLabel:
            'Current journey, Hot Spring Trail, ${trail.percent} percent. Next stop ${trail.nextName} in ${fmtInt(trail.toNext)} steps',
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: BaraShadows.sh1),
          child: ExcludeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: 146,
                child: ColoredBox(
                  color: const Color(0xFFF1E9DE),
                  child: Stack(clipBehavior: Clip.hardEdge, children: [
                    const Positioned(left: 0, bottom: 0, child: DScene(env: SceneEnv.hotspring, width: 350, height: 170)),
                    Positioned(left: 40, bottom: 2, child: BaraArt(pose: BaraPose.exploring, tone: tone, outfit: outfit, size: 128)),
                    const Positioned(left: 14, top: 14, child: BaraTag('Walking now', bg: BaraColors.espresso, fg: BaraColors.vanilla)),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      const Expanded(child: Text('Hot Spring Trail', style: BaraText.t3, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 8),
                      Text('${trail.percent}%', style: BaraText.num(BaraText.hl).copyWith(color: BaraColors.caramelInk)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Track(value: trail.progress, height: 8),
                  const SizedBox(height: 8),
                  Text(
                    '${fmtInt(trail.steps)} of ${fmtInt(trail.length)} steps. ${trail.nextName} in ${fmtInt(trail.toNext)}.',
                    style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile(this.p);
  final _Place p;

  void _open(BuildContext context) {
    if (p.route == 'D32') {
      // D32 shows the place that was tapped (locked or completed).
      DLocal.detailPlace = p.env;
      DLocal.detailFromJourney = false;
    }
    Nav.push(context, p.route);
  }

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: () => _open(context),
        semanticLabel: '${p.name}, ${p.note}',
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: BaraColors.sep)),
          child: ExcludeSemantics(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: 72,
                child: ColoredBox(
                  color: p.sky,
                  child: Stack(clipBehavior: Clip.hardEdge, children: [
                    Positioned(left: 0, bottom: 0, child: Opacity(opacity: p.opacity, child: DScene(env: p.env, width: 170, height: 90))),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(color: Color(0xEBFFFCF7), shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: BaraIcon(p.icon, size: 14, weight: 2.2, color: BaraColors.espresso),
                      ),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: BaraText.subb, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(p.note, style: BaraText.cap.copyWith(color: BaraColors.text2), maxLines: 2, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]),
          ),
        ),
      );
}
