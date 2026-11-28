import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 47 · Premium customization. Source: E47-PremiumSet.dc.html on the canvas.
///
/// For subscribers (Premium unlocked in E46) the page becomes the Moonlight
/// hub: each place card gets "Start journey" and the CTA starts Moonlit Lake.
class E47PremiumSet extends StatelessWidget {
  const E47PremiumSet({super.key});

  static const _mist = Color(0xFFE9D6C2);
  static const _friends = ['Clover', 'Hazel', 'Juniper', 'Fig'];

  void _start(BuildContext context, String place) {
    showBaraToast(context, '$place is your next journey', icon: 'map', top: true);
    Nav.push(context, 'D33');
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.app.premium;
    return BaraScreen(
      background: BaraColors.espresso,
      lightStatus: true,
      child: Stack(children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 104),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: BaraColors.vanilla),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: BaraGeo.safeTop),
              SizedBox(
                height: BaraGeo.navH,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    GhostIconBtn(icon: 'back', label: 'Back', bg: const Color(0x1FFFF5E9), onTap: () => Nav.back(context, fallback: 'D31')),
                    const Expanded(child: Center(child: BaraTag('Premium', icon: 'crown', bg: Color(0x1FFFF5E9), fg: BaraColors.peach))),
                    const SizedBox(width: 44),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, child: Text('The Moonlight collection', style: BaraText.t1.copyWith(color: BaraColors.vanilla))),
                  const SizedBox(height: 6),
                  Text('Evening places, four new friends and a few cosy extras.', style: BaraText.sub.copyWith(color: _mist)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Enter.step(
                  2,
                  Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _PlaceCard(
                      height: 176,
                      bg: const Color(0xFF3A322D),
                      env: SceneEnv.lake,
                      sceneH: 200,
                      bara: const Positioned(right: 20, bottom: 0, child: BaraArt(pose: BaraPose.sleeping, size: 130)),
                      label: Positioned(
                        left: 16,
                        bottom: 14,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Moonlit Lake', style: BaraText.t3.copyWith(color: BaraColors.vanilla)),
                          Text('35,000 steps, 6 stops', style: BaraText.cap.copyWith(color: _mist)),
                        ]),
                      ),
                      premium: premium,
                      onStart: () => _start(context, 'Moonlit Lake'),
                    ),
                    const SizedBox(height: 10),
                    _PlaceCard(
                      height: 150,
                      bg: const Color(0xFFF6E6D2),
                      env: SceneEnv.orchard,
                      sceneH: 180,
                      bara: const Positioned(right: 30, bottom: 0, child: BaraArt(pose: BaraPose.exploring, tone: BaraTone.honey, size: 118)),
                      label: Positioned(
                        left: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xEBFFFCF7), borderRadius: BorderRadius.circular(12)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Autumn Orchard', style: BaraText.t3),
                            Text('30,000 steps, 5 stops', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                          ]),
                        ),
                      ),
                      premium: premium,
                      onStart: () => _start(context, 'Autumn Orchard'),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(header: true, child: Text('Moonlight friends', style: BaraText.sec.copyWith(color: const Color(0xFFE9C9A8)))),
                  ),
                  Row(children: [
                    for (var i = 0; i < _friends.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _Silhouette(_friends[i])),
                    ],
                  ]),
                ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: _Note(icon: 'calendar', text: 'A different goal for each weekday')),
                  SizedBox(width: 16),
                  Expanded(child: _Note(icon: 'trend', text: 'Yearly trends and seasonal recaps')),
                ]),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomCta(children: [
            PressScale(
              onTap: premium ? () => _start(context, 'Moonlit Lake') : () => Nav.push(context, 'E46'),
              semanticLabel: premium ? 'Start Moonlit Lake' : 'Try Premium free for 7 days',
              child: Container(
                height: 54,
                decoration: BoxDecoration(color: BaraColors.vanilla, borderRadius: BorderRadius.circular(16)),
                alignment: Alignment.center,
                child: Text(premium ? 'Start Moonlit Lake' : 'Try Premium free for 7 days', style: BaraText.button.copyWith(color: BaraColors.espresso)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.height, required this.bg, required this.env, required this.sceneH, required this.bara, required this.label, required this.premium, required this.onStart});
  final double height;
  final Color bg;
  final SceneEnv env;
  final double sceneH;
  final Widget bara;
  final Widget label;
  final bool premium;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(24)),
      child: Stack(children: [
        Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: env, width: 350, height: sceneH)),
        bara,
        label,
        if (premium)
          Positioned(
            right: 12,
            top: 12,
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: BaraColors.vanilla, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text('Start journey', style: BaraText.subb.copyWith(fontSize: 13, height: 18 / 13, color: BaraColors.espresso)),
            ),
          ),
      ]),
    );
    if (!premium) return card;
    return PressScale(onTap: onStart, child: card);
  }
}

class _Silhouette extends StatelessWidget {
  const _Silhouette(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$name, a Moonlight friend, shown as a surprise silhouette',
        image: true,
        child: ExcludeSemantics(
          child: Container(
            height: 84,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: const Color(0x14FFF5E9), borderRadius: BorderRadius.circular(16)),
            child: Stack(alignment: Alignment.bottomCenter, children: [
              const Positioned(bottom: 0, child: BaraArt(tone: BaraTone.locked, size: 80)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 6,
                child: Text(name, textAlign: TextAlign.center, style: eText(12, weight: FontWeight.w700, height: 14, color: BaraColors.espresso)),
              ),
            ]),
          ),
        ),
      );
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        BaraIcon(icon, size: 18, color: const Color(0xFFAFC198)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: BaraText.fn.copyWith(color: E47PremiumSet._mist))),
      ]);
}
