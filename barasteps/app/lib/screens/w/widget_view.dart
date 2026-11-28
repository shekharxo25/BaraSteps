import 'dart:math' as math;

import 'package:bara_domain/bara_domain.dart' show DayStatus;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// Widget families from the Widgets page on the canvas.
enum WFamily { small, medium, large, circular, rectangular, inline, a2x2, a4x2, a4x3 }

/// Rendering modes: full colour, dark, iOS tinted/clear, Lock Screen
/// vibrant (one colour) and StandBy.
enum WMode { color, dark, tinted, vibrant, standby }

/// One timeline entry of the demo day.
class WEntry {
  const WEntry(this.time, this.label, this.steps, this.pose, this.light);
  final String time;
  final String label;
  final int steps;
  final BaraPose pose;
  final List<Color> light;
}

const kWEntries = [
  WEntry('7:30', 'Morning', 1240, BaraPose.waking, [Color(0x6BFFCEAA), Color(0x00FFECD6)]),
  WEntry('12:40', 'Midday', 4380, BaraPose.walking, [Color(0x00FFFFFF), Color(0x00FFFFFF)]),
  WEntry('17:10', 'Goal reached', 8120, BaraPose.goal, [Color(0x61F4B460), Color(0x14FFD696)]),
  WEntry('21:30', 'Night', 8640, BaraPose.sleeping, [Color(0x9E262240), Color(0x4D29231F)]),
];

class _P {
  const _P({
    required this.bg,
    required this.tx,
    required this.tx2,
    required this.ring,
    required this.trk,
    required this.chip,
    required this.chipTx,
    required this.btn,
    required this.btnTx,
    required this.pawBg,
    required this.surf2,
    required this.postBg,
    this.gradient,
    this.border,
    this.shadow = const [],
    this.scene = true,
    this.sceneDim = 1,
  });
  final Color bg, tx, tx2, ring, trk, chip, chipTx, btn, btnTx, pawBg, surf2, postBg;
  final List<Color>? gradient;
  final Color? border;
  final List<BoxShadow> shadow;
  final bool scene;
  final double sceneDim;
}

_P _palette(WMode m, bool android) => switch (m) {
      WMode.color => _P(
          bg: const Color(0xFFFFFCF7), gradient: android ? null : const [Color(0xFFFFFCF7), Color(0xFFFBEBDA)],
          tx: BaraColors.text, tx2: BaraColors.text2, ring: BaraColors.caramel, trk: const Color(0x1A29231F),
          chip: BaraColors.sageSoft, chipTx: BaraColors.sageInk, btn: BaraColors.espresso, btnTx: BaraColors.vanilla,
          pawBg: const Color(0xFFFFFFFF), surf2: const Color(0xB8FFFFFF), postBg: BaraColors.peachSoft,
          shadow: const [BoxShadow(color: Color(0x0F29231F), offset: Offset(0, 1), blurRadius: 2), BoxShadow(color: Color(0x1A29231F), offset: Offset(0, 8), blurRadius: 24)]),
      WMode.dark => const _P(
          bg: Color(0xFF241E1A), gradient: [Color(0xFF2A231E), Color(0xFF201B17)],
          tx: BaraColors.vanilla, tx2: Color(0xFFCDBBA9), ring: Color(0xFFE39557), trk: Color(0x24FFF5E9),
          chip: Color(0x2EAFC198), chipTx: Color(0xFFBCD0A4), btn: BaraColors.vanilla, btnTx: BaraColors.espresso,
          pawBg: Color(0xFF2A231E), surf2: Color(0x12FFF5E9), postBg: Color(0x29E39557), sceneDim: .62,
          shadow: [BoxShadow(color: Color(0x59000000), offset: Offset(0, 8), blurRadius: 24)]),
      WMode.tinted => const _P(
          bg: Color(0x21FFFFFF), tx: Color(0xFFFFFFFF), tx2: Color(0xB8FFFFFF), ring: Color(0xFFFFD7B3), trk: Color(0x38FFFFFF),
          chip: Color(0x29FFFFFF), chipTx: Color(0xFFFFFFFF), btn: Color(0x38FFFFFF), btnTx: Color(0xFFFFFFFF),
          pawBg: Color(0xE6FFFFFF), surf2: Color(0x1FFFFFFF), postBg: Color(0x29FFFFFF), border: Color(0x47FFFFFF), scene: false),
      WMode.vibrant => const _P(
          bg: Color(0x00000000), tx: Color(0xFFFFFFFF), tx2: Color(0xBFFFFFFF), ring: Color(0xFFFFFFFF), trk: Color(0x4DFFFFFF),
          chip: Color(0x00000000), chipTx: Color(0xFFFFFFFF), btn: Color(0x00000000), btnTx: Color(0xFFFFFFFF),
          pawBg: Color(0xFFFFFFFF), surf2: Color(0x00000000), postBg: Color(0x29FFFFFF), scene: false),
      WMode.standby => const _P(
          bg: Color(0x00000000), tx: BaraColors.vanilla, tx2: Color(0xFFCDBBA9), ring: Color(0xFFE39557), trk: Color(0x29FFF5E9),
          chip: Color(0x2EAFC198), chipTx: Color(0xFFBCD0A4), btn: BaraColors.vanilla, btnTx: BaraColors.espresso,
          pawBg: Color(0xFF2A231E), surf2: Color(0x00000000), postBg: Color(0x29E39557), scene: false),
    };

/// Tinted-mode Bara: accented-desaturated, warmed toward the tint.
const _tintMatrix = ColorFilter.matrix([
  .24, .80, .08, 0, 34, //
  .21, .72, .07, 0, 18,
  .18, .61, .06, 0, 6,
  0, 0, 0, 1, 0,
]);

/// StandBy night mode: everything in red.
const nightRed = ColorFilter.matrix([
  .26, .87, .09, 0, 0, //
  .03, .10, .01, 0, 0,
  .02, .07, .01, 0, 0,
  0, 0, 0, 1, 0,
]);

/// A home-screen or Lock Screen widget, rendered from one demo timeline
/// entry. On iOS families every entry change animates once (steps roll,
/// ring and trail fill, Bara pushes in with a new pose); nothing loops.
/// Android families are static per refresh, as Glance requires.
class BaraWidgetView extends StatelessWidget {
  const BaraWidgetView({super.key, required this.family, this.mode = WMode.color, this.entry = 1});
  final WFamily family;
  final WMode mode;
  final int entry;

  bool get android => family == WFamily.a2x2 || family == WFamily.a4x2 || family == WFamily.a4x3;

  static const goal = 8000;
  static const journeyBefore = 12100;
  static const journeyLen = 25000;

  Size get size => switch (family) {
        WFamily.small => const Size(170, 170),
        WFamily.medium => const Size(364, 170),
        WFamily.large => const Size(364, 382),
        WFamily.circular => const Size(76, 76),
        WFamily.rectangular => const Size(172, 76),
        WFamily.inline => const Size(250, 22),
        WFamily.a2x2 => const Size(168, 168),
        WFamily.a4x2 => const Size(352, 168),
        WFamily.a4x3 => const Size(352, 280),
      };

  @override
  Widget build(BuildContext context) {
    final e = kWEntries[entry.clamp(0, 3)];
    final p = _palette(mode, android);
    final reduced = BaraMotion.reduced(context);
    final dur = android || reduced ? Duration.zero : const Duration(milliseconds: 900);
    final steps = e.steps;
    final qualifyAt = (goal / 2).ceil();
    final qualifies = steps >= qualifyAt;
    // The streak comes from AppState; the widget shows no streak at all in
    // the holdout's control arm (the native widgets read the snapshot's
    // `streakOn` the same way).
    final app = context.app;
    final streakOn = app.streakOn;
    final streakBefore = app.streak - (app.lastDays(1).first == DayStatus.qualified ? 1 : 0);
    final streak = qualifies ? streakBefore + 1 : streakBefore;
    // The Lock Screen is always on, so it never carries streak-loss
    // pressure. When missing today would end the streak (yesterday was cozy,
    // or this week's cozy day is used) it shows neutral progress to today's
    // walk; otherwise the plain, positive streak line.
    final toGo = steps >= goal ? 'Goal reached' : '${fmtInt(goal - steps)} to go';
    final String lockLine;
    if (!streakOn) {
      lockLine = toGo;
    } else if (!qualifies && app.missTodayEndsStreak && streakBefore > 0) {
      lockLine = '${fmtInt(qualifyAt - steps)} to today’s walk';
    } else {
      lockLine = streak > 0 ? '$streak-day streak' : toGo;
    }
    final j = math.min(journeyBefore + steps, journeyLen);
    final jf = j / journeyLen;
    final reached = entry == 2;
    final nextName = j < 20000 ? 'Lantern Bath' : (j < 25000 ? 'Steam Valley' : null);
    final nextAt = j < 20000 ? 20000 : 25000;
    final stopLine = reached ? 'You reached Lantern Bath' : nextName == null ? 'Journey complete' : '$nextName in ${fmtInt(nextAt - j)}';
    final gp = math.min(steps / goal, 1.0);
    final display = android ? 'Nunito' : 'Nunito';
    // Heavy weight and tight tracking only at display sizes.
    TextStyle num(double s, {Color? c, FontWeight? w}) => TextStyle(
        fontFamily: display, fontWeight: w ?? (s >= 20 ? FontWeight.w800 : FontWeight.w700), fontSize: s, height: 1.1,
        color: c ?? p.tx, fontFeatures: BaraText.tab, letterSpacing: s >= 20 ? -.3 : 0);
    TextStyle txt(double s, {Color? c, FontWeight w = FontWeight.w500}) =>
        TextStyle(fontFamily: 'Inter', fontWeight: w, fontSize: s, height: 1.3, color: c ?? p.tx, fontFeatures: BaraText.tab);

    Widget stepsText(double s) => android
        ? Text(fmtInt(steps), style: num(s))
        : Odometer(fmtInt(steps), style: num(s), key: const ValueKey('roll'));

    Widget bara(double sz) {
      Widget b = BaraArt(pose: e.pose, size: sz, still: true);
      if (mode == WMode.tinted) b = ColorFiltered(colorFilter: _tintMatrix, child: b);
      if (mode == WMode.dark) b = Opacity(opacity: .96, child: b);
      return _Swap(keyValue: e.pose, reduced: reduced || android, child: b);
    }

    Widget scene(double w, double h) => !p.scene
        ? const SizedBox()
        : Stack(fit: StackFit.expand, children: [
            Opacity(opacity: 1, child: ColorFiltered(colorFilter: ColorFilter.mode(Color.fromRGBO(0, 0, 0, 1 - p.sceneDim), BlendMode.srcATop), child: SceneArt(env: SceneEnv.hotspring, width: w, height: h))),
            AnimatedContainer(duration: dur, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: e.light))),
          ]);

    Widget ring(double sz, double stroke, Color c, Color track, Widget center) => SizedBox(
          width: sz,
          height: sz,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: gp),
            duration: dur,
            curve: BaraMotion.easeOut,
            builder: (context, t, child) => CustomPaint(painter: _Ring(t, stroke, c, track), child: child),
            child: Center(child: center),
          ),
        );

    Widget chip({double h = 24, bool days = false}) => Container(
          height: h,
          padding: EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: p.chip, borderRadius: BorderRadius.circular(h / 2)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            BaraIcon('leaf', size: 13, color: p.chipTx, weight: 2.2),
            const SizedBox(width: 4),
            Text('$streak', style: num(13, c: p.chipTx)),
            if (days) ...[const SizedBox(width: 4), Text('days', style: txt(12, c: p.chipTx, w: FontWeight.w600))],
          ]),
        );

    Widget fadeLine(String s, TextStyle st) => AnimatedSwitcher(
          duration: android || reduced ? Duration.zero : const Duration(milliseconds: 420),
          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(a), child: c)),
          layoutBuilder: (cur, prev) => Stack(alignment: Alignment.centerLeft, children: [...prev, ?cur]),
          child: Text(s, key: ValueKey(s), style: st, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis),
        );

    final w = size.width, h = size.height;
    Widget body;
    switch (family) {
      case WFamily.small || WFamily.a2x2:
        body = Stack(children: [
          Positioned(left: 0, right: 0, bottom: 0, height: 62, child: scene(w, 62)),
          Positioned(left: 14, top: 14, child: ring(44, 6, p.ring, p.trk, BaraIcon('paw', size: 16, color: p.ring))),
          if (streakOn) Positioned(right: 12, top: 16, child: chip()),
          Positioned(
            left: 14,
            top: 66,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              stepsText(30),
              Text('of ${fmtInt(goal)}', style: txt(12, c: p.tx2)),
            ]),
          ),
          Positioned(right: -4, bottom: 0, child: bara(84)),
        ]);
      case WFamily.medium || WFamily.large || WFamily.a4x2 || WFamily.a4x3:
        final panelW = android ? 140.0 : 156.0;
        final baraM = android ? 104.0 : 116.0;
        body = Stack(children: [
          Positioned(right: 0, top: 0, width: panelW, height: 170, child: ClipRRect(borderRadius: BorderRadius.only(topRight: Radius.circular(android ? 24 : 22)), child: scene(panelW, 170))),
          Positioned(right: android ? 18 : 20, top: android ? 48 : 46, child: bara(baraM)),
          Positioned(
            left: 16,
            top: 14,
            width: 190,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              stepsText(34),
              Text('of ${fmtInt(goal)} steps today', style: txt(13, c: p.tx2)),
              const SizedBox(height: 14),
              SizedBox(
                height: 8,
                child: LayoutBuilder(builder: (context, c) {
                  final tw = c.maxWidth;
                  return TweenAnimationBuilder<double>(
                    tween: Tween(end: jf),
                    duration: dur,
                    curve: BaraMotion.easeOut,
                    builder: (context, t, _) => Stack(clipBehavior: Clip.none, children: [
                      Container(decoration: BoxDecoration(color: p.trk, borderRadius: BorderRadius.circular(4))),
                      Container(width: tw * t, decoration: BoxDecoration(color: p.ring, borderRadius: BorderRadius.circular(4))),
                      if (j < 20000) Positioned(left: tw * .8 - 3, top: 1, child: Container(width: 6, height: 6, decoration: BoxDecoration(color: p.tx2.withValues(alpha: .7), shape: BoxShape.circle))),
                      Positioned(
                        left: tw * t - 10,
                        top: -6,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(color: p.pawBg, shape: BoxShape.circle, boxShadow: const [BoxShadow(color: Color(0x2E29231F), offset: Offset(0, 1), blurRadius: 3)]),
                          alignment: Alignment.center,
                          child: BaraIcon('paw', size: 12, color: p.ring),
                        ),
                      ),
                    ]),
                  );
                }),
              ),
              const SizedBox(height: 8),
              SizedBox(height: 16, child: fadeLine(stopLine, txt(12, c: p.tx2))),
              // 5 + 7 pt above the 30 pt pill keeps it where it was; the
              // 44 pt box around it is the touch area.
              const SizedBox(height: 5),
              Row(children: [
                PressScale(
                  onTap: () => Nav.push(context, 'B15'),
                  semanticLabel: 'Start walk',
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    child: Container(
                      height: 30,
                      padding: const EdgeInsets.fromLTRB(10, 0, 12, 0),
                      decoration: BoxDecoration(color: p.btn, borderRadius: BorderRadius.circular(15)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        BaraIcon('play', size: 12, color: p.btnTx, weight: 2.4),
                        const SizedBox(width: 6),
                        Text('Start walk', style: txt(13, c: p.btnTx, w: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
                if (streakOn) ...[
                  const SizedBox(width: 8),
                  chip(h: 30, days: true),
                ],
              ]),
            ]),
          ),
          if (family == WFamily.large || family == WFamily.a4x3)
            Positioned(
              left: 16,
              right: 16,
              top: 184,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('This week', style: txt(13, w: FontWeight.w600)),
                  const Spacer(),
                  Text('${[9120, 7400, 8650].where((v) => v >= goal).length + (steps >= goal ? 1 : 0)} goal days', style: txt(12, c: p.tx2)),
                ]),
                const SizedBox(height: 8),
                SizedBox(
                  height: 63,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (var i = 0; i < 7; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _WeekBar(i: i, steps: steps, mode: mode, p: p, dur: dur)),
                    ],
                  ]),
                ),
                if (family == WFamily.large) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: p.surf2, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: p.postBg, borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.center,
                        child: BaraIcon(reached ? 'gift' : 'pin', size: 22, color: p.ring),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          fadeLine(reached ? 'Postcard from Lantern Bath' : nextName == null ? 'Journey complete' : 'Next stop: $nextName', txt(14, w: FontWeight.w600)),
                          fadeLine(reached ? 'Open BaraSteps to collect it' : '${fmtInt(nextAt - j)} steps, about ${((nextAt - j) / 100).round()} minutes', txt(12, c: p.tx2)),
                        ]),
                      ),
                    ]),
                  ),
                ],
              ]),
            ),
        ]);
      case WFamily.circular:
        final short = steps >= 1000 ? '${(steps / 1000).toStringAsFixed(1).replaceAll('.0', '')}k' : '$steps';
        body = Stack(children: [
          Container(decoration: const BoxDecoration(color: Color(0x29FFFFFF), shape: BoxShape.circle)),
          ring(76, 5, const Color(0xFFFFFFFF), const Color(0x47FFFFFF), Column(mainAxisSize: MainAxisSize.min, children: [
            const BaraIcon('paw', size: 14, color: Color(0xFFFFFFFF)),
            const SizedBox(height: 1),
            fadeLine(short, num(19, c: const Color(0xFFFFFFFF))),
          ])),
        ]);
      case WFamily.rectangular:
        body = Row(children: [
          _Swap(keyValue: e.pose, reduced: reduced, child: BaraGlyph(size: 46, color: const Color(0xFFFFFFFF), sleeping: e.pose == BaraPose.sleeping)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(fmtInt(steps), style: num(17, c: const Color(0xFFFFFFFF))),
                Text(' steps', style: txt(13, c: const Color(0xCCFFFFFF), w: FontWeight.w600)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: SizedBox(
                  height: 6,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: gp),
                    duration: dur,
                    curve: BaraMotion.easeOut,
                    builder: (context, t, _) => Stack(children: [
                      Container(color: const Color(0x4DFFFFFF)),
                      FractionallySizedBox(widthFactor: t, child: Container(color: const Color(0xFFFFFFFF))),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              fadeLine(lockLine, txt(12, c: const Color(0xC7FFFFFF))),
            ]),
          ),
        ]);
      case WFamily.inline:
        body = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const BaraIcon('paw', size: 14, color: Color(0xFFFFFFFF)),
          const SizedBox(width: 6),
          fadeLine(streakOn && streak > 0 ? '${fmtInt(steps)} steps, $streak-day streak' : '${fmtInt(steps)} of ${fmtInt(goal)} steps', txt(15, c: const Color(0xFFFFFFFF), w: FontWeight.w600)),
        ]);
    }

    final radius = switch (family) {
      WFamily.circular => 38.0,
      WFamily.rectangular || WFamily.inline => 0.0,
      _ => android ? 24.0 : 22.0,
    };
    return Semantics(
      label: 'BaraSteps widget. ${fmtInt(steps)} of ${fmtInt(goal)} steps today. ${streakOn && streak > 0 ? '$streak-day streak. ' : ''}$stopLine.',
      container: true,
      child: Container(
        width: w,
        height: h,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: p.gradient == null ? p.bg : null,
          gradient: p.gradient == null ? null : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: p.gradient!),
          borderRadius: BorderRadius.circular(radius),
          border: p.border == null || radius == 0 ? null : Border.all(color: p.border!),
          boxShadow: p.shadow,
        ),
        child: ExcludeSemantics(child: body),
      ),
    );
  }
}

/// Bara pose change: pushes in from below with a slight scale.
class _Swap extends StatelessWidget {
  const _Swap({required this.keyValue, required this.child, required this.reduced});
  final Object keyValue;
  final Widget child;
  final bool reduced;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 620),
        switchInCurve: BaraMotion.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (c, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, .12), end: Offset.zero).animate(a),
            child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(a), child: c),
          ),
        ),
        child: KeyedSubtree(key: ValueKey(keyValue), child: child),
      );
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.i, required this.steps, required this.mode, required this.p, required this.dur});
  final int i;
  final int steps;
  final WMode mode;
  final _P p;
  final Duration dur;

  @override
  Widget build(BuildContext context) {
    const vals = [9120, 7400, 8650];
    final today = i == 3, future = i > 3;
    final v = i < 3 ? vals[i] : (today ? steps : 0);
    final s = future ? .06 : math.max(math.min(v / 10000, 1.0), .06);
    final goalDay = v >= BaraWidgetView.goal;
    final c = today
        ? p.ring
        : future
            ? p.trk
            : goalDay
                ? (mode == WMode.color ? BaraColors.sage : mode == WMode.dark ? const Color(0xFF9BB083) : const Color(0xD9FFFFFF))
                : p.tx2.withValues(alpha: .35);
    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      SizedBox(
        height: 46,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: s),
            duration: dur,
            curve: BaraMotion.easeOut,
            builder: (context, t, _) => Container(
              constraints: const BoxConstraints(maxWidth: 30),
              height: 46 * t,
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text('MTWTFSS'[i], style: TextStyle(fontFamily: 'Inter', fontSize: 11, height: 12 / 11, fontWeight: today ? FontWeight.w700 : FontWeight.w500, color: today ? p.tx : p.tx2)),
    ]);
  }
}

class _Ring extends CustomPainter {
  _Ring(this.t, this.stroke, this.color, this.track);
  final double t, stroke;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.width - stroke) / 2 - .5;
    final c = size.center(Offset.zero);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, p..color = track);
    if (t > 0) canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * t, false, p..color = color);
  }

  @override
  bool shouldRepaint(_Ring o) => o.t != t || o.color != color;
}

