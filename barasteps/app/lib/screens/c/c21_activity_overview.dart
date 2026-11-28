import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 21 · Activity overview. Source: C21-ActivityOverview.dc.html on the canvas.
class C21ActivityOverview extends StatefulWidget {
  const C21ActivityOverview({super.key});

  @override
  State<C21ActivityOverview> createState() => _C21ActivityOverviewState();
}

class _Range {
  const _Range({required this.vals, required this.hasGoal, required this.max, required this.axis, required this.range, required this.total, required this.avg, required this.gap});
  final List<int> vals;
  final bool hasGoal;
  final int max;
  final List<String> axis;
  final String range;
  final int total;
  final String avg;
  final double gap;
}

const _modes = ['day', 'week', 'month'];

const _data = {
  'day': _Range(
    vals: [0, 420, 1180, 260, 120, 340, 1050, 1320, 780, 610, 420, 980, 340, 210, 184, 0],
    hasGoal: false,
    max: 1400,
    axis: ['6a', '', '', '9a', '', '', '12p', '', '', '3p', '', '', '6p', '', '', '9p'],
    range: 'Today, Wednesday 26 November',
    total: 8214,
    avg: '513 / hr',
    gap: 3,
  ),
  'week': _Range(
    vals: [11240, 8050, 4910, 10036, 8620, 7180, 8214],
    hasGoal: true,
    max: 12000,
    axis: ['Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed'],
    range: 'Last 7 days, 20 to 26 November',
    total: 58250,
    avg: '8,321',
    gap: 10,
  ),
};

/// November so far, from the shared month stats (same numbers as C23).
_Range _month(NovStats n) => _Range(
      vals: kNovSteps,
      hasGoal: true,
      max: 15000,
      axis: const ['1', '', '', '', '', '', '', '8', '', '', '', '', '', '', '15', '', '', '', '', '', '', '22', '', '', '', '26'],
      range: 'November so far',
      total: n.total,
      avg: fmtInt(n.average),
      gap: 3,
    );

class _C21ActivityOverviewState extends State<C21ActivityOverview> {
  String _mode = 'week';

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final goal = app.goal;
    final d = _mode == 'month' ? _month(NovStats(goal)) : _data[_mode]!;
    const h = 150.0;
    final met = d.vals.where((v) => v >= goal).length;
    final goalDays = _mode == 'day' ? (d.total >= goal ? 'Reached' : 'Not yet') : '$met of ${d.vals.length}';
    final goalY = (goal / d.max * h).clamp(0.0, h - 2);
    final chartA11y = '${d.range}. Total ${fmtInt(d.total)} steps. Goal met on $goalDays days. Bars in caramel met the goal.';

    return BaraScreen(
      tab: 'activity',
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 52,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Semantics(header: true, child: Text('Activity', style: BaraText.lt)),
                IconBtn(icon: 'calendar', size: 20, label: 'History', onTap: () => Nav.push(context, 'C24')),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Semantics(
              label: 'Range',
              container: true,
              child: BaraSeg(
                options: const ['Day', 'Week', 'Month'],
                index: _modes.indexOf(_mode),
                onChanged: (i) => setState(() => _mode = _modes[i]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(d.range, style: fnC2),
              const SizedBox(height: 2),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Odometer(fmtInt(d.total), style: BaraText.bigNum),
                const SizedBox(width: 8),
                Padding(padding: const EdgeInsets.only(bottom: 5), child: Text('steps', style: BaraText.sub.copyWith(color: BaraColors.text2))),
              ]),
              const SizedBox(height: 12),
              BaraCard(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
                child: Column(children: [
                  Semantics(
                    label: chartA11y,
                    image: true,
                    excludeSemantics: true,
                    child: SizedBox(
                      height: h,
                      child: Stack(clipBehavior: Clip.none, children: [
                        if (d.hasGoal) ...[
                          Positioned(left: 0, right: 0, bottom: goalY, child: const CDashedLine()),
                          Positioned(
                            right: 0,
                            bottom: goalY + 2,
                            child: Container(
                              color: BaraColors.surface,
                              padding: const EdgeInsets.only(left: 4),
                              child: Text('Goal ${fmtInt(goal)}', style: capC2),
                            ),
                          ),
                        ],
                        Positioned.fill(
                          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            for (var i = 0; i < d.vals.length; i++) ...[
                              if (i > 0) SizedBox(width: d.gap),
                              Expanded(
                                child: _Bar(
                                  key: ValueKey(i),
                                  k: (d.vals[i] / d.max).clamp(0.02, 1.0),
                                  height: h,
                                  radius: _mode == 'week' ? 6 : 3,
                                  color: d.hasGoal ? (d.vals[i] >= goal ? BaraColors.caramel : CColors.lightCaramel) : BaraColors.caramel,
                                  delay: Duration(milliseconds: i * 10),
                                ),
                              ),
                            ],
                          ]),
                        ),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ExcludeSemantics(
                    child: Row(children: [
                      for (final x in d.axis)
                        Expanded(
                          child: SizedBox(
                            height: 16,
                            child: OverflowBox(maxWidth: 60, child: Text(x, style: capC2, textAlign: TextAlign.center, softWrap: false)),
                          ),
                        ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: CStat('Daily average', d.avg)),
                Expanded(child: CStat('Goal days', goalDays, valueColor: BaraColors.sageInk)),
                Expanded(child: CStat('Distance', '${kmFor(d.total)} km')),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: BaraGroup(children: [
              BaraRow(
                leading: const CBaraThumb(pose: BaraPose.celebrating, size: 32, artSize: 56, dx: -12, dy: -3),
                title: 'Your weekly recap is ready',
                trailing: const _Trail('New', tabular: false),
                semanticLabel: 'Your weekly recap is ready, new',
                onTap: () => Nav.push(context, 'C28'),
              ),
              if (app.streakOn)
                BaraRow(
                  leading: const IconWell('leaf', size: 32),
                  title: 'Walking streak',
                  trailing: _Trail('${app.streak} days'),
                  semanticLabel: 'Walking streak, ${app.streak} days',
                  onTap: () => Nav.push(context, 'C25'),
                ),
              BaraRow(
                leading: const IconWell('trophy', size: 32),
                title: 'Milestones',
                trailing: _Trail('$kMilestonesEarned earned'),
                semanticLabel: 'Milestones, $kMilestonesEarned earned',
                onTap: () => Nav.push(context, 'C26'),
              ),
              BaraRow(
                leading: const IconWell('trend', size: 32),
                title: 'Insights',
                trailing: const _Trail('3 new', tabular: false),
                semanticLabel: 'Insights, 3 new',
                onTap: () => Nav.push(context, 'C30'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Trail extends StatelessWidget {
  const _Trail(this.text, {this.tabular = true});
  final String text;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final s = BaraText.sub.copyWith(color: BaraColors.text2);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(text, style: tabular ? BaraText.num(s) : s),
      const SizedBox(width: 12),
      const CChevron(),
    ]);
  }
}

/// One chart bar: grows in on first view (`.m-bar`, staggered 10 ms) and
/// eases to its new height and colour when the range changes.
class _Bar extends StatefulWidget {
  const _Bar({super.key, required this.k, required this.height, required this.radius, required this.color, required this.delay});
  final double k;
  final double height;
  final double radius;
  final Color color;
  final Duration delay;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
  late Animation<double> _a = Tween(begin: 0.0, end: widget.k).animate(CurvedAnimation(parent: _c, curve: BaraMotion.easeOut));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (BaraMotion.reduced(context)) {
        _c.value = 1;
      } else {
        Future.delayed(widget.delay, () {
          if (mounted) _c.forward();
        });
      }
    });
  }

  @override
  void didUpdateWidget(_Bar old) {
    super.didUpdateWidget(old);
    if (old.k != widget.k) {
      final from = _a.value;
      _a = Tween(begin: from, end: widget.k).animate(CurvedAnimation(parent: _c, curve: BaraMotion.drawer));
      _c.duration = const Duration(milliseconds: 260);
      if (BaraMotion.reduced(context)) {
        _c.value = 1;
      } else {
        _c.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final hh = widget.height * _a.value;
            return TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: widget.color),
              duration: const Duration(milliseconds: 260),
              builder: (context, col, _) => Container(
                height: hh,
                decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(widget.radius.clamp(0, hh / 2))),
              ),
            );
          },
        ),
      );
}
