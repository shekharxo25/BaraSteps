import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 34 · New place reached. Source: D34-Unlocked.dc.html on the canvas.
class D34Unlocked extends StatelessWidget {
  const D34Unlocked({super.key});

  static const _peach = BaraColors.peach;
  static const _veil = Color(0x29FFF5E9); // rgba(255,245,233,.16)

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final (tone, outfit) = DLocal.look(app);
    // Steps from Lantern Bath (or wherever Bara is past it) to the end.
    final trail = TrailInfo(app);
    final toSpring = trail.length - math.max(trail.steps, TrailInfo.stops[3].$2);
    return BaraScreen(
      background: BaraColors.cocoa,
      lightStatus: true,
      child: Stack(children: [
        // Scrolls at large text sizes; the bottom padding clears the buttons.
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 110),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          DNav(
            trailing: DRoundBtn(
              icon: 'close',
              iconSize: 20,
              label: 'Close',
              bg: _veil,
              fg: BaraColors.vanilla,
              border: false,
              onTap: () => Nav.back(context, fallback: 'D33'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(children: [
              Semantics(
                header: true,
                child: Text('You reached Lantern Bath', textAlign: TextAlign.center, style: BaraText.t1.copyWith(color: BaraColors.vanilla)),
              ),
              const SizedBox(height: 4),
              Text('Stop 4 of 5 on Hot Spring Trail', textAlign: TextAlign.center, style: BaraText.sub.copyWith(color: _peach)),
            ]),
          ),
          const SizedBox(height: 24),
          Center(child: _Postcard(name: app.name, tone: tone, outfit: outfit)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Container(
                    height: 8,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: const Color(0x33FFF5E9), borderRadius: BorderRadius.circular(4)),
                    child: GrowTo(
                      value: .9,
                      delay: const Duration(milliseconds: 1100),
                      builder: (t) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: t,
                        child: Container(decoration: BoxDecoration(color: _peach, borderRadius: BorderRadius.circular(4))),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('4 of 5 stops', style: BaraText.num(BaraText.cap).copyWith(color: _peach)),
              ]),
              const SizedBox(height: 8),
              Text('The Hot Spring is ${fmtInt(toSpring)} steps away.', style: BaraText.num(BaraText.fn).copyWith(color: _peach)),
            ]),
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
                bg: _veil,
                fg: BaraColors.vanilla,
                semanticLabel: 'Share postcard',
                onTap: () => showBaraToast(context, 'Postcard ready to share', icon: 'share', bottom: 110),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DBtn(
                  label: 'Keep exploring',
                  bg: BaraColors.vanilla,
                  fg: BaraColors.espresso,
                  onTap: () => Nav.back(context, fallback: 'D33'),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Tilted postcard that drops in, with a stamp that lands after it.
class _Postcard extends StatelessWidget {
  const _Postcard({required this.name, required this.tone, required this.outfit});
  final String name;
  final BaraTone tone;
  final BaraOutfit outfit;

  static const _tilt = -2.5 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: 316,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BaraColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x47000000), offset: Offset(0, 20), blurRadius: 48)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          height: 250,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: const Color(0xFFF1E9DE), borderRadius: BorderRadius.circular(12)),
          child: Stack(children: [
            const Positioned(left: 0, bottom: 0, child: DScene(env: SceneEnv.hotspring, width: 292, height: 230)),
            Positioned(left: 36, bottom: 4, child: BaraArt(pose: BaraPose.resting, tone: tone, outfit: outfit, size: 168)),
            const Positioned(right: 10, top: 10, child: _Stamp()),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text(
            '“Warm lanterns, warm toes. Thank you for every step, $name.” — Bara',
            style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 15, height: 21 / 15, color: BaraColors.text2),
          ),
        ),
      ]),
    );
    return OneShot(
      duration: const Duration(milliseconds: 820),
      delay: const Duration(milliseconds: 120),
      child: card,
      builder: (context, v, child) {
        if (v >= 1) return Transform.rotate(angle: _tilt, child: child);
        final y = seg2(v, .6, -60, 6, 0);
        final deg = seg2(v, .6, -9, -1.5, -2.5);
        final op = seg2(v, .6, 0, 1, 1).clamp(0.0, 1.0);
        return Opacity(
          opacity: op,
          child: Transform.translate(offset: Offset(0, y), child: Transform.rotate(angle: deg * math.pi / 180, child: child)),
        );
      },
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp();

  @override
  Widget build(BuildContext context) => OneShot(
        duration: const Duration(milliseconds: 420),
        delay: const Duration(milliseconds: 900),
        builder: (context, v, child) {
          final s = v >= 1 ? 1.0 : seg2(v, .7, 1.6, .94, 1);
          final op = v >= 1 ? 1.0 : seg2(v, .7, 0, 1, 1).clamp(0.0, 1.0);
          return Opacity(opacity: op, child: Transform.rotate(angle: 12 * math.pi / 180, child: Transform.scale(scale: s, child: child)));
        },
        child: SizedBox(
          width: 62,
          height: 62,
          child: CustomPaint(
            painter: DashedCirclePainter(color: BaraColors.caramelInk, dash: 5, gap: 3),
            child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('STOP 4', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11, height: 12 / 11, color: BaraColors.caramelInk)),
              Text('26 NOV', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 9, height: 11 / 9, color: BaraColors.caramelInk)),
            ]),
          ),
        ),
      );
}
