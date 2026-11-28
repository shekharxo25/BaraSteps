import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// 03 · Meet Bara. Source: A03-MeetBara.dc.html on the canvas.
/// A three-page pager (Next or swipe). Tapping Bara swaps in a reaction.
class A03MeetBara extends StatefulWidget {
  const A03MeetBara({super.key});

  @override
  State<A03MeetBara> createState() => _A03MeetBaraState();
}

class _Page {
  const _Page(this.env, this.pose, this.pokedPose, this.bubble, this.pokedBubble, this.title, this.body);
  final SceneEnv env;
  final BaraPose pose;
  final BaraPose pokedPose;
  final String bubble;
  final String pokedBubble;
  final String title;
  final String body;
}

const _pages = [
  _Page(SceneEnv.meadow, BaraPose.idle, BaraPose.celebrating, 'Hi, I’m Bara. Tap me!', 'Hehe. Nice to meet you!', 'Meet Bara',
      'Bara is a gentle capybara who loves an easy stroll. Bara never judges, only cheers you on.'),
  _Page(SceneEnv.meadow, BaraPose.walking, BaraPose.running, 'Your steps are my steps.', 'Ooh, a little faster!', 'Your steps move Bara',
      'Every real step you take, Bara takes too. Open the app and see where your walk has carried you both.'),
  _Page(SceneEnv.hotspring, BaraPose.exploring, BaraPose.celebrating, 'Where shall we go next?', 'A hot spring? Yes please!', 'Collect little adventures',
      'Walk to new places, meet Bara’s friends and find cosy outfits along the way. No rush, ever.'),
];

class _A03MeetBaraState extends State<A03MeetBara> {
  int _page = 0;
  bool _poked = false;

  void _go(int page) {
    final p = page.clamp(0, _pages.length - 1);
    if (p == _page) return;
    setState(() {
      _page = p;
      _poked = false;
    });
  }

  void _poke() => setState(() => _poked = !_poked);

  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v < -200) _go(_page + 1);
    if (v > 200) _go(_page - 1);
  }

  @override
  Widget build(BuildContext context) {
    final p = _pages[_page];
    final last = _page == _pages.length - 1;
    return BaraScreen(
      child: Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: _onSwipe,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: BaraGeo.safeTop),
              SizedBox(
                height: BaraGeo.navH,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    IconBtnPlain(icon: 'back', label: 'Back', onTap: () => Nav.back(context, fallback: 'A02')),
                    PressScale(
                      onTap: () => Nav.push(context, 'A04'),
                      semanticLabel: 'Skip',
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: const ExcludeSemantics(
                          child: Text('Skip', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 16, height: 22 / 16, color: BaraColors.text2)),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Container(
                  height: 408,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(32)),
                  child: Stack(children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: AnimatedSwitcher(
                        duration: Duration(milliseconds: BaraMotion.reduced(context) ? 0 : 250),
                        switchInCurve: BaraMotion.easeOut,
                        child: SceneArt(key: ValueKey(p.env), env: p.env, width: 350, height: 270),
                      ),
                    ),
                    Positioned(
                      left: 50,
                      bottom: 28,
                      child: Semantics(
                        button: true,
                        label: 'Say hi to Bara',
                        excludeSemantics: true,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _poke,
                            child: BaraArt(pose: _poked ? p.pokedPose : p.pose, size: 250),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      top: 22,
                      child: Enter(
                        key: ValueKey('bubble-$_page-$_poked'),
                        kind: EnterKind.pop,
                        duration: const Duration(milliseconds: 480),
                        alignment: const Alignment(-.6, 1),
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 220),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: BaraColors.elevated, borderRadius: BorderRadius.circular(18), boxShadow: BaraShadows.sh1),
                            child: Text(_poked ? p.pokedBubble : p.bubble, style: BaraText.sub.copyWith(fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ),
                    ),
                    if (_page == 1)
                      Positioned(
                        right: 18,
                        top: 24,
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(12)),
                          child: Semantics(
                            label: '1,240 steps added',
                            excludeSemantics: true,
                            child: const Row(mainAxisSize: MainAxisSize.min, children: [
                              BaraIcon('steps', size: 18, color: BaraColors.vanilla),
                              SizedBox(width: 6),
                              Text('+1,240',
                                  style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 15, height: 1, color: BaraColors.vanilla, fontFeatures: BaraText.tab)),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 150),
                  child: Enter(
                    key: ValueKey('copy-$_page'),
                    kind: EnterKind.slide,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.title, style: BaraText.t1),
                      const SizedBox(height: 10),
                      Text(p.body, style: BaraText.body.copyWith(color: BaraColors.text2)),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _Dots(index: _page, count: _pages.length),
              const SizedBox(height: 20),
              BaraButton(
                last ? 'Create my account' : 'Next',
                onTap: last ? () => Nav.push(context, 'A04') : () => _go(_page + 1),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Page dots: the active one stretches to 24 pt.
class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.count});
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final reduced = BaraMotion.reduced(context);
    return Semantics(
      label: 'Page ${index + 1} of $count',
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var k = 0; k < count; k++) ...[
          if (k > 0) const SizedBox(width: 8),
          AnimatedContainer(
            duration: Duration(milliseconds: reduced ? 0 : 300),
            curve: BaraMotion.drawer,
            height: 8,
            width: k == index ? 24 : 8,
            decoration: BoxDecoration(color: k == index ? BaraColors.espresso : const Color(0x2E29231F), borderRadius: BorderRadius.circular(4)),
          ),
        ],
      ]),
    );
  }
}
