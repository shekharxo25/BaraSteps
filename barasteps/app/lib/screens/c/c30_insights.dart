import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 30 · Insights. Source: C30-Insights.dc.html on the canvas.
class C30Insights extends StatelessWidget {
  const C30Insights({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    // Goal days as a share of days, so a 26-day month and a 31-day month
    // compare fairly. Same numbers as Activity and the month view.
    final nov = NovStats(app.goal);
    final novPct = nov.goalPercent;
    final octPct = (octGoalRate * 100).round();
    final (goalTitle, goalNote) = novPct > octPct
        ? ('More goal days', '$novPct% of days this month, up from $octPct% in October.')
        : novPct == octPct
            ? ('Goal days holding steady', '$novPct% of days this month, the same as October.')
            : ('Goal days, month by month', '$novPct% of days this month, close to $octPct% in October.');
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          const CNav(title: 'Insights'),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 20, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              BaraArt(pose: BaraPose.thinking, tone: app.tone, outfit: app.outfit, size: 104),
              const SizedBox(width: 6),
              const Flexible(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 46),
                  child: _Bubble('I noticed a few lovely things about your walking.'),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              BaraCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your average is rising', style: BaraText.subb),
                  const SizedBox(height: 2),
                  Text('Weekly daily average, last 8 weeks: from 6,420 to 8,163.', style: fnC2),
                  const SizedBox(height: 10),
                  Semantics(
                    label:
                        'Line chart of weekly daily averages for 8 weeks: 6,420, 6,880, 7,150, 7,310, 8,776, 6,945, 8,163, and 8,005 so far this week. The dashed line is your 8,000 goal.',
                    image: true,
                    excludeSemantics: true,
                    child: Column(children: [
                      const SizedBox(width: 322, height: 122, child: _LineChart()),
                      const SizedBox(height: 4),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('6 Oct', style: capC2),
                        Text('Goal 8,000', style: capC2),
                        Text('This week', style: capC2),
                      ]),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
              const CInfoTile(
                card: true,
                icon: 'sun',
                noteGap: 2,
                title: 'Mornings set you up',
                note: 'On days you walk before 9 am, you reach your goal 4 times out of 5.',
              ),
              const SizedBox(height: 10),
              CInfoTile(
                card: true,
                icon: 'check',
                noteGap: 2,
                title: goalTitle,
                note: goalNote,
                extra: Padding(
                  padding: const EdgeInsets.only(top: 12, left: 36),
                  child: Column(children: [
                    _Compare(label: 'Nov', value: nov.goalRate, color: BaraColors.sageStrong, strong: true),
                    const SizedBox(height: 6),
                    _Compare(label: 'Oct', value: octGoalRate, color: CColors.sageLight),
                  ]),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Bara's bubble with the tail corner tightened (`border-bottom-left-radius: 6px`).
class _Bubble extends StatelessWidget {
  const _Bubble(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Enter(
        kind: EnterKind.pop,
        delay: const Duration(milliseconds: 250),
        duration: const Duration(milliseconds: 460),
        alignment: const Alignment(-.8, 1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: BaraColors.elevated,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(6)),
            boxShadow: BaraShadows.sh1,
          ),
          child: Text(text, style: BaraText.sub.copyWith(fontWeight: FontWeight.w500)),
        ),
      );
}

class _Compare extends StatelessWidget {
  const _Compare({required this.label, required this.value, required this.color, this.strong = false});
  final String label;
  final double value;
  final Color color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final s = strong ? BaraText.cap : capC2;
    return Row(children: [
      SizedBox(width: 30, child: Text(label, style: s)),
      const SizedBox(width: 8),
      Expanded(child: Track(value: value, height: 8, color: color)),
      const SizedBox(width: 8),
      SizedBox(width: 30, child: Text('${(value * 100).round()}%', style: BaraText.num(s), textAlign: TextAlign.right)),
    ]);
  }
}

/// The 8-week line chart: the line draws itself (`.m-draw`, 1.3 s after
/// 200 ms), the points fade in at 1.1 s, the partial week stays dotted.
class _LineChart extends StatefulWidget {
  const _LineChart();

  @override
  State<_LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<_LineChart> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (BaraMotion.reduced(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final ms = _c.value * 1500;
          final draw = BaraMotion.easeOut.transform(((ms - 200) / 1300).clamp(0.0, 1.0));
          final dots = Curves.ease.transform(((ms - 1100) / 400).clamp(0.0, 1.0));
          return CustomPaint(painter: _ChartPainter(draw, dots));
        },
      );
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.draw, this.dots);
  final double draw;
  final double dots;

  static const _pts = [Offset(8, 96), Offset(52, 80.7), Offset(96, 71.7), Offset(140, 66.3), Offset(184, 17.5), Offset(228, 78.5), Offset(272, 37.9)];

  void _dashed(Canvas canvas, Offset a, Offset b, double dash, double gap, Paint p) {
    final d = b - a;
    final len = d.distance;
    final u = d / len;
    for (var t = 0.0; t < len; t += dash + gap) {
      canvas.drawLine(a + u * t, a + u * (t + dash).clamp(0, len), p);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox 324 × 122, scaled to fit like preserveAspectRatio="xMidYMid meet".
    final s = size.width / 324;
    canvas.save();
    canvas.translate(0, (size.height - 122 * s) / 2);
    canvas.scale(s);

    _dashed(canvas, const Offset(0, 43.3), const Offset(324, 43.3), 4, 4, Paint()
      ..color = const Color(0x4029231F)
      ..strokeWidth = 1.5);

    final stroke = Paint()
      ..color = BaraColors.caramel
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Partial week: dotted segment and hollow point (always visible).
    _dashed(canvas, const Offset(272, 37.9), const Offset(316, 43.2), 2, 6, stroke);

    final line = Path()..moveTo(_pts.first.dx, _pts.first.dy);
    for (final o in _pts.skip(1)) {
      line.lineTo(o.dx, o.dy);
    }
    if (draw > 0) {
      final metrics = line.computeMetrics().toList();
      final total = metrics.fold<double>(0, (a, PathMetric m) => a + m.length);
      var left = total * draw;
      for (final m in metrics) {
        if (left <= 0) break;
        canvas.drawPath(m.extractPath(0, left.clamp(0, m.length)), stroke);
        left -= m.length;
      }
    }

    if (dots > 0) {
      final fill = Paint()..color = BaraColors.caramel.withValues(alpha: dots);
      for (var i = 0; i < _pts.length; i++) {
        canvas.drawCircle(_pts[i], i == _pts.length - 1 ? 5 : 3.5, fill);
      }
    }

    canvas.drawCircle(const Offset(316, 43.2), 4, Paint()..color = BaraColors.surface);
    canvas.drawCircle(
      const Offset(316, 43.2),
      4,
      Paint()
        ..color = BaraColors.caramel
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.draw != draw || old.dots != dots;
}
