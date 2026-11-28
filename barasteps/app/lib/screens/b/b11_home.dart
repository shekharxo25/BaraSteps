import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// Whether Today has shown its first-load skeleton in this run.
bool _firstLoadShown = false;

/// 11 · Today (morning). Source: B11-Home.dc.html on the canvas.
class B11Home extends StatefulWidget {
  const B11Home({super.key});

  @override
  State<B11Home> createState() => _B11HomeState();
}

class _B11HomeState extends State<B11Home> {
  /// Morning snapshot from the canvas.
  static const _steps = 2140;
  late bool _loading = !_firstLoadShown;

  @override
  void initState() {
    super.initState();
    if (_loading) {
      _firstLoadShown = true;
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final walk = WalkSession.instance;
    return BaraScreen(
      tab: 'today',
      child: Stack(children: [
        // Scrolls at large text sizes; the bottom padding keeps the stats
        // clear of the Start button (108 pt up, 54 pt tall) plus a gap.
        Positioned.fill(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          const TodayHeader(greeting: 'Good morning'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Stage(children: [
              const Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 350, height: 210)),
              Positioned(left: 84, bottom: 20, child: BaraArt(pose: BaraPose.encouraging, tone: app.tone, outfit: app.outfit, size: 186)),
              const Positioned(left: 16, top: 16, child: StageBubble('Morning! The sun’s out. Shall we stretch our legs?')),
              // top 10: the 44 pt touch box keeps the 32 pt chip at 16.
              if (app.streakOn) Positioned(right: 14, top: 10, child: _StreakChip(days: app.streak)),
            ]),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _loading ? const _Loading() : _Progress(steps: _steps, goal: app.goal, journey: app.journeySteps / app.journeyLength),
          ),
          const SizedBox(height: 108 + 54 + 16),
            ]),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 108,
          child: walk.minimised && walk.inProgress
              ? const WalkPill()
              : BaraButton('Start a walk with Bara', icon: 'play', onTap: () => Nav.push(context, 'B15')),
        ),
      ]),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: () => Nav.push(context, 'C25'),
        semanticLabel: '$days-day walking streak',
        // Draws at 32 pt inside a 44 pt tall touch target.
        child: SizedBox(
          height: 44,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(color: const Color(0xEBFFFCF7), borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const BaraIcon('leaf', size: 18, color: BaraColors.sageInk),
                const SizedBox(width: 4),
                Text('$days', style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 15, height: 1, color: BaraColors.sageInk, fontFeatures: BaraText.tab)),
              ]),
            ),
          ),
        ),
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.steps, required this.goal, required this.journey});
  final int steps;
  final int goal;
  final double journey;

  @override
  Widget build(BuildContext context) {
    final frac = (steps / goal).clamp(0.0, 1.0);
    final pct = (steps / goal * 100).round();
    final left = (goal - steps).clamp(0, goal);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
        label: '${fmtInt(steps)} of ${fmtInt(goal)} steps today, $pct percent. Open step detail',
        button: true,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Nav.push(context, 'B14'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Odometer(fmtInt(steps), style: BaraText.heroNum),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text('/ ${fmtInt(goal)} steps', style: BaraText.num(BaraText.sub.copyWith(color: BaraColors.text2))),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text('$pct%', style: BaraText.num(BaraText.hl.copyWith(color: BaraColors.caramelInk))),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(clipBehavior: Clip.none, children: [
                      SizedBox(width: c.maxWidth, child: Track(value: frac)),
                      Positioned(
                        left: c.maxWidth * frac - 9,
                        top: -17,
                        child: const Enter(kind: EnterKind.pop, delay: Duration(milliseconds: 1100), child: BaraIcon('paw', size: 16, color: BaraColors.caramel)),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                const BaraIcon('flag', size: 18, color: BaraColors.text2),
              ]),
              const SizedBox(height: 8),
              Text('${fmtInt(left)} to go, about an hour of easy walking across the day.', style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2)),
            ]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: StatTrio(flex: const [10, 10, 12], cells: [
          const StatCell(label: 'Distance', value: '1.6 ', unit: 'km'),
          const StatCell(label: 'Walking time', value: '21 ', unit: 'min'),
          StatCell(
            label: 'Hot Spring Trail',
            value: '${(journey * 100).round()}',
            unit: '%',
            onTap: () => Nav.push(context, 'D33'),
            semanticLabel: 'Hot Spring Trail, ${(journey * 100).round()} percent. Open journey',
          ),
        ]),
      ),
    ]);
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading your steps',
        liveRegion: true,
        child: const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Skeleton(width: 150, height: 56),
              SizedBox(width: 10),
              Padding(padding: EdgeInsets.only(bottom: 8), child: Skeleton(width: 96, height: 16)),
            ]),
            SizedBox(height: 14),
            Skeleton(height: 10, radius: 5),
            SizedBox(height: 12),
            FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: .7, child: Skeleton(height: 14)),
            SizedBox(height: 22),
            Row(children: [
              Expanded(child: Skeleton(height: 42)),
              SizedBox(width: 14),
              Expanded(child: Skeleton(height: 42)),
              SizedBox(width: 14),
              Expanded(child: Skeleton(height: 42)),
            ]),
          ]),
        ),
      );
}
