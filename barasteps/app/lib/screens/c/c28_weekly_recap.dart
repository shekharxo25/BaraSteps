import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 28 · Weekly recap. Source: C28-WeeklyRecap.dc.html on the canvas.
///
/// A five-page story. Each page fills its segment over 5 s and advances;
/// tap (or swipe left) for the next page, swipe right for the previous one.
/// With Reduce Motion or a screen reader on, pages never auto-advance.
class C28WeeklyRecap extends StatefulWidget {
  const C28WeeklyRecap({super.key});

  @override
  State<C28WeeklyRecap> createState() => _C28WeeklyRecapState();
}

class _Page {
  const _Page({required this.bg, required this.fg, required this.env, required this.pose, required this.x, required this.kicker, required this.big, required this.size, required this.line, this.dots = false});
  final Color bg;
  final Color fg;
  final SceneEnv env;
  final BaraPose pose;
  final double x;
  final String kicker;
  final String big;
  final double size;
  final String line;
  final bool dots;
}

const _cream = BaraColors.bg2;

/// [streakOn] is `false` in the streak holdout's control arm, which never
/// mentions the streak.
List<_Page> _pages(String name, {required bool streakOn}) {
  // 17 to 23 November against the week before, from the same data as C22.
  final week = novWeekTotal(17);
  final prev = novWeekTotal(10);
  final pct = ((week - prev) / prev * 100).round();
  return [
      _Page(
        bg: _cream,
        fg: BaraColors.text,
        env: SceneEnv.meadow,
        pose: BaraPose.celebrating,
        x: 76,
        kicker: 'This week you and Bara walked',
        big: fmtInt(week),
        size: 64,
        line: pct > 0 ? 'steps. That’s $pct% more than the week before.' : 'steps. Every one of them moved Bara along.',
      ),
      _Page(
        bg: BaraColors.sageSoft,
        fg: BaraColors.text,
        env: SceneEnv.meadow,
        pose: BaraPose.goal,
        x: 120,
        kicker: 'You reached your goal on',
        big: '4 days',
        size: 64,
        line: streakOn ? 'And every single day counted toward your streak.' : 'And every walk in between still moved Bara along.',
        dots: true,
      ),
      const _Page(bg: BaraColors.espresso, fg: BaraColors.vanilla, env: SceneEnv.lake, pose: BaraPose.running, x: 90, kicker: 'Your big day was Thursday', big: '11,240', size: 64, line: 'A morning walk and a lunch loop. Bara is still talking about it.'),
      const _Page(bg: _cream, fg: BaraColors.text, env: SceneEnv.hotspring, pose: BaraPose.exploring, x: 60, kicker: 'Together you covered', big: '42.3 km', size: 64, line: 'Enough to carry Bara past Steam Valley on Hot Spring Trail.'),
      _Page(bg: BaraColors.vanilla, fg: BaraColors.text, env: SceneEnv.meadow, pose: BaraPose.encouraging, x: 76, kicker: 'Same time next week?', big: 'Lovely week, $name', size: 38, line: 'Bara has a feeling about Lantern Bath. Keep walking.'),
    ];
}

class _C28WeeklyRecapState extends State<C28WeeklyRecap> with SingleTickerProviderStateMixin {
  late final AnimationController _seg = AnimationController(vsync: this, duration: const Duration(seconds: 5))..addStatusListener(_onStatus);
  int _i = 0;
  bool _auto = false;
  bool _armed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_armed) {
      _armed = true;
      _arm();
    }
  }

  @override
  void dispose() {
    _seg.dispose();
    super.dispose();
  }

  bool get _still => BaraMotion.reduced(context) || MediaQuery.of(context).accessibleNavigation;

  void _onStatus(AnimationStatus s) {
    if (s == AnimationStatus.completed && _auto && _i < 4 && mounted) _go(_i + 1);
  }

  void _arm() {
    _auto = false;
    _seg.stop();
    if (_still || _i >= 4) {
      _seg.value = 1;
      return;
    }
    _auto = true;
    _seg.forward(from: 0);
  }

  void _go(int i) {
    setState(() => _i = i);
    _arm();
  }

  // The last page is the end of the story: it stays put and offers Done.
  void _next() {
    if (_i < 4) _go(_i + 1);
  }

  void _close() => Nav.back(context, fallback: 'C21');
  void _prev() {
    if (_i > 0) _go(_i - 1);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pages = _pages(app.name, streakOn: app.streakOn);
    final pg = pages[_i];
    final dark = pg.bg == BaraColors.espresso;
    final reduced = BaraMotion.reduced(context);
    final fade = Duration(milliseconds: reduced ? 200 : 400);
    const met = [false, true, false, true, true, false, true];

    return BaraScreen(
      background: pg.bg,
      lightStatus: dark,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: pg.fg),
        child: Stack(children: [
          Positioned.fill(child: AnimatedContainer(duration: fade, color: pg.bg)),
          // Scene and Bara, cross-fading between pages.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 420,
            child: AnimatedSwitcher(
              duration: fade,
              child: KeyedSubtree(
                key: ValueKey(_i),
                child: Stack(children: [
                  Positioned(left: 0, right: 0, bottom: 0, child: Opacity(opacity: dark ? 1 : .9, child: SceneArt(env: pg.env, width: 390, height: 320))),
                  Positioned(left: pg.x, bottom: 96, child: BaraArt(pose: pg.pose, tone: app.tone, outfit: app.outfit, size: 240)),
                ]),
              ),
            ),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: BaraGeo.safeTop),
            // Story segments
            Semantics(
              label: 'Story ${_i + 1} of 5',
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: AnimatedBuilder(
                  animation: _seg,
                  builder: (context, _) => Row(children: [
                    for (var k = 0; k < 5; k++) ...[
                      if (k > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 3,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(color: dark ? const Color(0x4DFFF5E9) : const Color(0x2E29231F), borderRadius: BorderRadius.circular(2)),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: k < _i ? 1 : k == _i ? (_i < 4 ? _seg.value : 1) : 0,
                            child: Container(color: dark ? BaraColors.vanilla : BaraColors.espresso),
                          ),
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(children: [
                Text('Weekly recap', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 15, height: 18 / 15, color: pg.fg)),
                const SizedBox(width: 8),
                Opacity(opacity: .75, child: Text('17 to 23 Nov', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, fontSize: 13, height: 18 / 13, color: pg.fg))),
                const Spacer(),
                IconBtn(icon: 'close', size: 20, label: 'Close recap', onTap: _close),
              ]),
            ),
          ]),
          // Tap zone
          Positioned(
            left: 0,
            right: 0,
            top: 140,
            bottom: 120,
            child: Semantics(
              button: _i < 4,
              label: _i < 4 ? 'Next' : null,
              onTap: _i < 4 ? _next : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _next,
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v < -150) {
                    if (_i < 4) _go(_i + 1);
                  } else if (v > 150) {
                    _prev();
                  }
                },
              ),
            ),
          ),
          // Page content (taps fall through to the zone)
          Positioned(
            left: 20,
            right: 20,
            top: 158,
            child: IgnorePointer(
              child: Semantics(
                liveRegion: true,
                child: Enter(
                  key: ValueKey('page$_i'),
                  kind: reduced ? EnterKind.fade : EnterKind.slide,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Opacity(opacity: .85, child: Text(pg.kicker, style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 17, height: 22 / 17, color: pg.fg))),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        pg.big,
                        maxLines: 1,
                        style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: pg.size, height: 1.05, letterSpacing: -.5, fontFeatures: BaraText.tab, color: pg.fg),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 300,
                      child: Opacity(opacity: .85, child: Text(pg.line, style: BaraText.body.copyWith(color: pg.fg))),
                    ),
                    if (pg.dots) ...[
                      const SizedBox(height: 18),
                      Semantics(
                        label: 'Goal reached on Tuesday, Thursday, Friday and Sunday',
                        excludeSemantics: true,
                        child: Row(children: [
                          for (var k = 0; k < 7; k++) ...[
                            if (k > 0) const SizedBox(width: 8),
                            Column(children: [
                              Enter(
                                kind: EnterKind.pop,
                                delay: Duration(milliseconds: 200 + k * 50),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: met[k] ? BaraColors.sageStrong : null,
                                    border: met[k] ? null : Border.all(color: const Color(0x3829231F), width: 2),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Opacity(
                                opacity: .8,
                                child: Text(const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][k], style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 12, height: 14 / 12, color: pg.fg)),
                              ),
                            ]),
                          ],
                        ]),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ),
          // Bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
              child: _i == 4
                  ? Enter(
                      kind: EnterKind.rise,
                      child: Row(children: [
                        Expanded(
                          child: BaraButton('Share', icon: 'share', kind: BtnKind.secondary, semanticLabel: 'Share my week', onTap: () => cShare(context, 'Your week is ready to share')),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: BaraButton('Done', onTap: _close)),
                      ]),
                    )
                  : SizedBox(
                      height: 54,
                      child: Center(
                        child: Opacity(
                          opacity: .7,
                          child: Text('Tap to continue', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, fontSize: 13, height: 18 / 13, color: pg.fg)),
                        ),
                      ),
                    ),
            ),
          ),
        ]),
      ),
    );
  }
}
