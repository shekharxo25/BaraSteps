// Widgets and state shared by the Today and walking screens (B11–B20).
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';

// ------------------------------------------------------------ walk session --

enum WalkPhase { ready, active, paused }

/// The live walk shared by B15 (walking), B16 (paused) and the minimised
/// pill on Today. Time is derived from timestamps so the walk keeps going
/// while minimised. Steps follow the canvas script: +2 a second, +1 on
/// every third second.
class WalkSession {
  WalkSession._();
  static final WalkSession instance = WalkSession._();

  /// The canvas opens mid-walk at 18:42 with 2,014 steps.
  static const _demoSec = 1122;
  static const _demoSteps = 2014;

  WalkPhase phase = WalkPhase.active;
  bool minimised = false;
  int _baseSec = _demoSec;
  int _baseSteps = _demoSteps;
  int _startSteps = _demoSteps;
  DateTime? _runningSince;

  static int _f(int s) => 2 * s - s ~/ 3;

  int get seconds => _runningSince == null ? _baseSec : _baseSec + DateTime.now().difference(_runningSince!).inSeconds;
  int get steps => _baseSteps + _f(seconds) - _f(_baseSec);
  double get km => steps * 0.74 / 1000;
  bool get inProgress => phase != WalkPhase.ready;

  /// Starts the clock if the walk is in progress (opening B15).
  void resume() {
    if (phase == WalkPhase.ready) return;
    if (phase == WalkPhase.paused || _runningSince == null) {
      phase = WalkPhase.active;
      _runningSince ??= DateTime.now();
    }
  }

  void start() {
    phase = WalkPhase.active;
    _baseSec = 0;
    _baseSteps = 0;
    _startSteps = 0;
    _runningSince = DateTime.now();
  }

  void pause() {
    if (phase == WalkPhase.ready) return;
    final s = seconds, st = steps;
    _baseSec = s;
    _baseSteps = st;
    _runningSince = null;
    phase = WalkPhase.paused;
  }

  /// Opening B16 directly with no walk running shows the canvas pause.
  void ensurePaused() {
    if (phase == WalkPhase.ready) {
      _baseSec = _demoSec;
      _baseSteps = _demoSteps;
      _startSteps = _demoSteps;
      _runningSince = null;
      phase = WalkPhase.paused;
    } else {
      pause();
    }
  }

  /// What [end] last saved, so the save can be undone from its toast.
  ({int sec, int steps, int start, int today, int journey, double km})? _saved;

  /// Saves the walk: steps walked live in this session count toward today.
  void end(AppState app) {
    pause();
    _saved = (sec: _baseSec, steps: _baseSteps, start: _startSteps, today: app.stepsToday, journey: app.journeySteps, km: app.kmToday);
    final live = steps - _startSteps;
    if (live > 0) app.addSteps(live);
    phase = WalkPhase.ready;
    minimised = false;
    _baseSec = 0;
    _baseSteps = 0;
    _startSteps = 0;
    _runningSince = null;
  }

  /// Undoes the last [end]: the walk is paused again where it was and
  /// today's totals go back to what they were before the save.
  bool undoEnd(AppState app) {
    final v = _saved;
    if (v == null || phase != WalkPhase.ready) return false;
    _saved = null;
    _baseSec = v.sec;
    _baseSteps = v.steps;
    _startSteps = v.start;
    _runningSince = null;
    phase = WalkPhase.paused;
    app.update((s) {
      s.stepsToday = v.today;
      s.journeySteps = v.journey;
      s.kmToday = v.km;
    });
    return true;
  }
}

String fmtClock(int sec) => '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}';

/// Minimised walk: a pill showing time and steps, tap to expand (B11/B12).
class WalkPill extends StatefulWidget {
  const WalkPill({super.key});
  @override
  State<WalkPill> createState() => _WalkPillState();
}

class _WalkPillState extends State<WalkPill> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = WalkSession.instance;
    final active = s.phase == WalkPhase.active;
    return Enter(
      kind: EnterKind.toastUp,
      child: PressScale(
        onTap: () => Nav.push(context, active ? 'B15' : 'B16'),
        semanticLabel: '${active ? 'Walking with Bara' : 'Paused'}, ${s.seconds ~/ 60} minutes, ${fmtInt(s.steps)} steps. Open walk',
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(27)),
          child: Row(children: [
            if (active) const BreathDot(color: BaraColors.sage) else const BaraIcon('pause', size: 14, color: BaraColors.vanilla),
            const SizedBox(width: 10),
            // Takes the free space and ellipsizes at large text sizes.
            Expanded(
              child: Text(active ? 'Walking with Bara' : 'Paused', style: BaraText.subb.copyWith(color: BaraColors.vanilla), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 12),
            Text(fmtClock(s.seconds), style: BaraText.num(BaraText.subb.copyWith(color: BaraColors.vanilla))),
            const SizedBox(width: 12),
            Text('${fmtInt(s.steps)} steps', style: BaraText.num(BaraText.sub.copyWith(color: BaraColors.peach))),
          ]),
        ),
      ),
    );
  }
}

/// The breathing status dot (`.m-breath-ui`).
class BreathDot extends StatelessWidget {
  const BreathDot({super.key, required this.color, this.size = 8});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => LoopBuilder(
        period: const Duration(milliseconds: 1200),
        reverse: true,
        restValue: 1,
        builder: (context, t, _) => Opacity(
          opacity: .55 + .45 * Curves.easeInOut.transform(t),
          child: Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        ),
      );
}

// ------------------------------------------------------------- Today bits --

/// Date and greeting row with the profile avatar (B11/B12).
class TodayHeader extends StatelessWidget {
  const TodayHeader({super.key, required this.greeting});
  final String greeting;

  @override
  Widget build(BuildContext context) {
    final name = context.app.name;
    final initial = name.isEmpty ? 'M' : name.characters.first.toUpperCase();
    // 56 pt tall at default text size, taller when text is large. Right
    // padding is 16 so the 36 pt avatar inside its 44 pt box still sits 20
    // pt from the edge.
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.only(left: 20, right: 16),
      child: Row(children: [
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Wednesday 26 November', style: BaraText.fn.copyWith(color: BaraColors.text2)),
            Text('$greeting, $name', style: BaraText.t2, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        PressScale(
          onTap: () => Nav.push(context, 'E48'),
          semanticLabel: 'Profile and settings',
          child: SizedBox(width: 44, height: 44, child: Center(child: Avatar(initial))),
        ),
      ]),
    );
  }
}

/// `.stage`: 350 × 296 rounded scene box.
class Stage extends StatelessWidget {
  const Stage({super.key, required this.children, this.height = 296});
  final List<Widget> children;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(32)),
        child: Stack(clipBehavior: Clip.none, children: children),
      );
}

/// One inline stat: caption, then a t3 number with a smaller unit.
class StatCell extends StatelessWidget {
  const StatCell({super.key, required this.label, required this.value, required this.unit, this.valueColor, this.unitColor = BaraColors.text2, this.onTap, this.semanticLabel});
  final String label;
  final String value;
  final String unit;
  final Color? valueColor;
  final Color unitColor;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cell = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: BaraText.cap.copyWith(color: BaraColors.text2), maxLines: 1, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 2),
      Text.rich(
        TextSpan(text: value, children: [TextSpan(text: unit, style: BaraText.sub.copyWith(color: unitColor))]),
        style: BaraText.num(BaraText.t3).copyWith(color: valueColor),
      ),
    ]);
    if (onTap == null) return cell;
    return PressScale(onTap: onTap, semanticLabel: semanticLabel, child: cell);
  }
}

/// Three stats separated by hairlines (B11/B12).
class StatTrio extends StatelessWidget {
  const StatTrio({super.key, required this.cells, this.flex = const [10, 10, 10]});
  final List<Widget> cells;
  final List<int> flex;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: 14), color: BaraColors.sep),
            Expanded(flex: flex[i], child: Align(alignment: Alignment.topLeft, child: cells[i])),
          ],
        ]),
      );
}

/// Bara's speech bubble on the stage, with the tail corner squared
/// (`.bubble.m-bubble`, bottom-left radius 6).
class StageBubble extends StatelessWidget {
  const StageBubble(this.text, {super.key, this.maxWidth = 210});
  final String text;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Enter(
        kind: EnterKind.pop,
        delay: const Duration(milliseconds: 250),
        duration: const Duration(milliseconds: 460),
        alignment: const Alignment(-.8, 1),
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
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

// ------------------------------------------------------------ walk panel --

/// The vanilla bottom panel of the walk screens.
class WalkPanel extends StatelessWidget {
  const WalkPanel({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        decoration: const BoxDecoration(
          color: BaraColors.vanilla,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [BoxShadow(color: Color(0x1429231F), offset: Offset(0, -8), blurRadius: 32)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );
}

/// Steps, km and pace, centred, with hairline dividers.
class MetricTrio extends StatelessWidget {
  const MetricTrio({super.key, required this.items});
  final List<(Widget, String)> items;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Container(width: 1, color: BaraColors.sep),
            Expanded(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DefaultTextStyle(style: BaraText.num(BaraText.t2), textAlign: TextAlign.center, child: items[i].$1),
                Text(items[i].$2, style: BaraText.cap.copyWith(color: BaraColors.text2)),
              ]),
            ),
          ],
        ]),
      );
}

/// 60 pt walk button (Start walking / Resume).
class BigWalkButton extends StatelessWidget {
  const BigWalkButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          height: 60,
          decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(18)),
          child: ExcludeSemantics(
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const BaraIcon('play', size: 20, color: BaraColors.vanilla),
              const SizedBox(width: 8),
              Text(label, style: BaraText.button.copyWith(color: BaraColors.vanilla)),
            ]),
          ),
        ),
      );
}

// --------------------------------------------------------------- graphics --

/// Ring with an explicit radius (the canvas draws r = 98 in a 228 box).
class StepRing extends StatelessWidget {
  const StepRing({super.key, required this.value, this.size = 228, this.radius = 98, this.stroke = 18, this.child});
  final double value;
  final double size;
  final double radius;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: GrowTo(
          value: value.clamp(0, 1),
          delay: const Duration(milliseconds: 200),
          builder: (t) => CustomPaint(painter: _RingPainter(t, radius, stroke), child: child),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t, this.r, this.stroke);
  final double t;
  final double r;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, p..color = BaraColors.track);
    if (t > 0) canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * t, false, p..color = BaraColors.caramel);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

/// A rounded box with a dashed outline (future hours on B19).
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, this.radius = 4, this.color = const Color(0x3329231F), this.width = 1.5});
  final double radius;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DashPainter(radius, color, width), child: const SizedBox.expand());
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.radius, this.color, this.width);
  final double radius;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).deflate(width / 2), Radius.circular(math.min(radius, size.height / 2)));
    final path = Path()..addRRect(r);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 3, m.length)), p);
        d += 5;
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// `.m-print`: the card prints in from the top (clip reveal).
class PrintReveal extends StatefulWidget {
  const PrintReveal({super.key, required this.child});
  final Widget child;
  @override
  State<PrintReveal> createState() => _PrintRevealState();
}

class _PrintRevealState extends State<PrintReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (BaraMotion.reduced(context)) {
        _c.value = 1;
      } else {
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) _c.forward();
        });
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
        child: widget.child,
        builder: (context, child) => ClipRect(clipper: _TopClip(BaraMotion.easeOut.transform(_c.value)), child: child),
      );
}

class _TopClip extends CustomClipper<Rect> {
  _TopClip(this.t);
  final double t;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(-20, -20, size.width + 40, (size.height + 40) * t);
  @override
  bool shouldReclip(_TopClip old) => old.t != t;
}

/// Full-width choice chip used as a radio (B17 "How did it feel?").
class ChoiceChipBox extends StatelessWidget {
  const ChoiceChipBox({super.key, required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        child: PressScale(
          onTap: onTap,
          semanticLabel: label,
          // Draws at 36 pt inside a 44 pt tall touch target.
          child: Container(
            height: 44,
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: BaraMotion.easeOut,
              height: 36,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: on ? BaraColors.espresso : BaraColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: on ? BaraColors.espresso : BaraColors.sep, width: 1.5),
              ),
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BaraText.subb.copyWith(height: 18 / 15, color: on ? BaraColors.vanilla : BaraColors.text)),
            ),
          ),
        ),
      );
}

/// Share buttons hand off to the system share sheet in the store build;
/// the preview confirms with a toast.
void shareToast(BuildContext context, String what) =>
    showBaraToast(context, '$what is ready to share', icon: 'share', top: true);
