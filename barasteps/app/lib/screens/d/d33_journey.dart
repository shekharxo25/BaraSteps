import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 33 · Active journey. Source: D33-Journey.dc.html on the canvas.
class D33Journey extends StatelessWidget {
  const D33Journey({super.key});

  @override
  Widget build(BuildContext context) {
    final trail = TrailInfo(context.app);
    final (tone, outfit) = DLocal.look(context.app);
    return BaraScreen(
      background: const Color(0xFFF4EADF),
      child: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          DNav(
            leading: DRoundBtn(icon: 'back', label: 'Back to Explore', onTap: () => Nav.back(context, fallback: 'D31')),
            title: 'Hot Spring Trail',
            trailing: DRoundBtn(
              icon: 'info',
              iconSize: 20,
              label: 'What opens after this trail',
              onTap: () {
                DLocal.detailPlace = SceneEnv.bamboo;
                DLocal.detailFromJourney = true;
                Nav.push(context, 'D32');
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              image: true,
              label: 'Trail map. Passed Pebble Bridge, Maple Steps and Steam Valley. Bara is halfway to Lantern Bath. The Hot Spring is the final stop.',
              child: ExcludeSemantics(
                child: SizedBox(
                  height: 480,
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Positioned.fill(child: _TrailMap()),
                    Positioned(
                      left: 156,
                      top: 58,
                      width: 86,
                      height: 86,
                      // Bara is on the map from the first frame.
                      child: OverflowBox(
                        alignment: Alignment.topLeft,
                        maxWidth: 96,
                        maxHeight: 96,
                        child: BaraArt(pose: BaraPose.exploring, tone: tone, outfit: outfit, size: 96),
                      ),
                    ),
                    const Positioned(left: 246, top: 18, width: 104, child: _Label('The Hot Spring', '25,000')),
                    Positioned(
                      left: 4,
                      top: 124,
                      width: 150,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.circular(12), boxShadow: BaraShadows.sh1),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Lantern Bath', style: BaraText.subb),
                          Text(
                            'Next stop, ${fmtInt(trail.toNext)} to go',
                            style: BaraText.num(BaraText.cap).copyWith(color: BaraColors.caramelInk),
                          ),
                        ]),
                      ),
                    ),
                    const Positioned(left: 190, top: 214, width: 150, child: _Label('Steam Valley', '13,000 on 12 Nov', right: true)),
                    const Positioned(left: 0, top: 238, child: _Label('Maple Steps', '7,000 on 5 Nov')),
                    const Positioned(left: 150, top: 404, width: 180, child: _Label('Pebble Bridge', '2,000 on 30 Oct', right: true)),
                    Positioned(left: 84, top: 450, child: Text('Started 30 Oct', style: BaraText.cap.copyWith(color: BaraColors.text2))),
                  ]),
                ),
              ),
            ),
          ),
        ]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            decoration: const BoxDecoration(
              color: BaraColors.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [BoxShadow(color: Color(0x1429231F), offset: Offset(0, -8), blurRadius: 32)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: '${fmtInt(trail.steps)} ', style: BaraText.num(BaraText.t2)),
                    TextSpan(text: 'of ${fmtInt(trail.length)} steps', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                  ])),
                  Text('${trail.percent}%', style: BaraText.num(BaraText.hl).copyWith(color: BaraColors.caramelInk)),
                ],
              ),
              const SizedBox(height: 10),
              Track(value: trail.progress, height: 8),
              const SizedBox(height: 10),
              Text(
                'Every real step moves Bara along the trail. Today you’ve added 2,140.',
                style: BaraText.fn.copyWith(color: BaraColors.text2),
              ),
              const SizedBox(height: 14),
              DBtn(label: 'Walk toward ${trail.nextName}', icon: 'play', iconSize: 18, onTap: () => Nav.push(context, 'B15')),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.title, this.note, {this.right = false});
  final String title;
  final String note;
  final bool right;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(title, style: BaraText.subb, textAlign: right ? TextAlign.right : TextAlign.left),
          Text(note, style: BaraText.num(BaraText.cap).copyWith(color: BaraColors.text2)),
        ],
      );
}

/// The switchback trail: the walked path draws in once, then the next stop
/// pulses twice to point at it and settles. Nothing loops.
class _TrailMap extends StatelessWidget {
  const _TrailMap();

  @override
  Widget build(BuildContext context) => OneShot(
        duration: const Duration(milliseconds: 3600),
        delay: const Duration(milliseconds: 650),
        builder: (context, t, _) => OneShot(
          duration: const Duration(milliseconds: 600),
          builder: (context, draw, _) => CustomPaint(
            size: const Size(350, 480),
            painter: _TrailPainter(
              draw: BaraMotion.easeOut.transform(draw),
              march: 0,
              // Two pulses across the run; 1 means finished (ring invisible).
              pulse: t >= 1 ? 1 : (t * 2) % 1,
              reduced: BaraMotion.reduced(context),
            ),
          ),
        ),
      );
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({required this.draw, required this.march, required this.pulse, required this.reduced});
  final double draw;
  final double march;
  final double pulse;
  final bool reduced;

  static const _caramel = BaraColors.caramel;
  static const _dust = Color(0xFFC9B7A3);

  Path _poly(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    // Ground blobs.
    final blob = Paint()..color = const Color(0xFFE8DCCD);
    for (final (cx, cy, rx, ry) in const [(40.0, 220.0, 30.0, 14.0), (320.0, 300.0, 24.0, 11.0), (300.0, 80.0, 34.0, 14.0), (50.0, 40.0, 22.0, 10.0)]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2), blob);
    }

    // Trail bed.
    canvas.drawPath(
      _poly(const [Offset(70, 460), Offset(280, 390), Offset(80, 300), Offset(280, 200), Offset(90, 110), Offset(220, 30)]),
      _stroke(BaraColors.vanilla, 22),
    );

    // Walked path, drawn in.
    final done = _poly(const [Offset(70, 460), Offset(280, 390), Offset(80, 300), Offset(280, 200), Offset(185, 155)]);
    if (draw > 0) {
      final m = done.computeMetrics().first;
      canvas.drawPath(m.extractPath(0, m.length * draw), _stroke(_caramel, 6));
    }

    // Remaining path, marching dots (dash 2, gap 10).
    final rest = _poly(const [Offset(185, 155), Offset(90, 110), Offset(220, 30)]);
    final rm = rest.computeMetrics().first;
    final dashed = Path();
    for (var d = (reduced ? 0.0 : march * 24) % 12 - 12; d < rm.length; d += 12) {
      final a = math.max(0.0, d);
      final b = math.min(rm.length, d + 2);
      if (b > a) dashed.addPath(rm.extractPath(a, b), Offset.zero);
    }
    canvas.drawPath(dashed, _stroke(_dust, 4));

    // Stops.
    final ring = _stroke(const Color(0xFFFFFFFF), 3);
    void stop(Offset c, double r, Color fill, [Color? edge]) {
      canvas.drawCircle(c, r, Paint()..color = fill);
      canvas.drawCircle(c, r, edge == null ? ring : (_stroke(edge, 3)));
    }

    stop(const Offset(70, 460), 7, _caramel);
    stop(const Offset(280, 390), 9, _caramel);
    stop(const Offset(80, 300), 9, _caramel);
    stop(const Offset(280, 200), 9, _caramel);
    stop(const Offset(90, 110), 9, BaraColors.vanilla, _dust);
    stop(const Offset(220, 30), 14, const Color(0xFFC6D8D0), _caramel);

    // Pulse on the next stop.
    if (!reduced) {
      final k = BaraMotion.easeOut.transform(pulse);
      final p = _stroke(_caramel.withValues(alpha: .6 * (1 - k)), 2 * (1 + 1.4 * k));
      canvas.drawCircle(const Offset(90, 110), 9 * (1 + 1.4 * k), p);
    }

    // Steam over the spring.
    final steam = Path()
      ..moveTo(214, 22)
      ..relativeQuadraticBezierTo(-3, -5, 0, -10)
      ..moveTo(222, 22)
      ..relativeQuadraticBezierTo(-3, -5, 0, -10);
    canvas.drawPath(steam, _stroke(const Color(0xFFFFFFFF), 2));
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.draw != draw || old.march != march || old.pulse != pulse || old.reduced != reduced;
}
