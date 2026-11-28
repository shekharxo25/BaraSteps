import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 24 · Activity history. Source: C24-History.dc.html on the canvas.
///
/// November is the populated state from the canvas. September and October
/// have no day-by-day data on the canvas, so their chips open the month's
/// summary instead (October recap, the September streak). In the streak
/// holdout's control arm September links to personal records instead.
class C24History extends StatefulWidget {
  const C24History({super.key});

  @override
  State<C24History> createState() => _C24HistoryState();
}

class _Day {
  const _Day(this.day, this.date, this.steps);
  final String day;
  final String date;
  final int steps;
}

const _sections = [
  ('This week', '24,014 steps', [_Day('Today', '26 Nov', 8214), _Day('Tuesday', '25 Nov', 7180), _Day('Monday', '24 Nov', 8620)]),
  (
    '17 to 23 November',
    '57,141 steps',
    [
      _Day('Sunday', '23 Nov', 10036),
      _Day('Saturday', '22 Nov', 4910),
      _Day('Friday', '21 Nov', 8050),
      _Day('Thursday', '20 Nov', 11240),
      _Day('Wednesday', '19 Nov', 6380),
      _Day('Tuesday', '18 Nov', 9105),
      _Day('Monday', '17 Nov', 7420),
    ]
  ),
];

const _months = ['September', 'October', 'November'];

class _C24HistoryState extends State<C24History> {
  int _month = 2;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final goal = app.goal;
    final best = app.bestStreak == 1 ? '1 day' : '${app.bestStreak} days';
    return BaraScreen(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: BaraGeo.safeTop),
        CNav(
          title: 'History',
          trailing: IconBtn(icon: 'calendar', size: 20, label: 'Jump to a date', onTap: () => Nav.push(context, 'C23')),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
          child: Semantics(
            label: 'Month',
            container: true,
            child: Row(children: [
              for (var i = 0; i < _months.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Semantics(
                  selected: i == _month,
                  // The chip draws at 36 pt; the tap area is a full 44.
                  child: PressScale(
                    onTap: () => setState(() => _month = i),
                    semanticLabel: _months[i],
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.center,
                      child: ExcludeSemantics(child: BaraChip(_months[i], on: i == _month)),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(_month),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 34),
            child: Enter(
              kind: EnterKind.enter,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: switch (_month) {
                2 => [
                    for (final (title, total, rows) in _sections) ...[
                      _Header(title, total),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: BaraGroup(children: [for (final r in rows) _DayRow(r, goal: goal)]),
                      ),
                    ],
                  ],
                1 => [
                    const _Header('October', '221,304 steps'),
                    BaraGroup(children: [
                      BaraRow(
                        leading: const CBaraThumb(pose: BaraPose.resting, outfit: BaraOutfit.scarf, size: 32, artSize: 52, dx: -10, dy: -2),
                        title: 'Your October with Bara',
                        chevron: true,
                        onTap: () => Nav.push(context, 'C29'),
                      ),
                    ]),
                  ],
                _ => [
                    const _Header('September', ''),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                      child: Text('Day-by-day history starts 2 September. Here’s the month at a glance.', style: fnC2),
                    ),
                    BaraGroup(children: [
                      if (app.streakOn)
                        BaraRow(
                          leading: const IconWell('leaf'),
                          title: 'Longest streak',
                          trailing: Text(best, style: BaraText.num(BaraText.sub).copyWith(color: BaraColors.text2)),
                          chevron: true,
                          semanticLabel: 'Longest streak, $best',
                          onTap: () => Nav.push(context, 'C27'),
                        )
                      else
                        BaraRow(
                          leading: const IconWell('trophy'),
                          title: 'Personal records',
                          chevron: true,
                          onTap: () => Nav.push(context, 'C27'),
                        ),
                    ]),
                  ],
              }),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title, this.total);
  final String title;
  final String total;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Semantics(header: true, child: Text(title, style: BaraText.sec))),
          Text(total, style: BaraText.num(capC2)),
        ]),
      );
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.d, {required this.goal});
  final _Day d;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final met = d.steps >= goal;
    return CTap(
      onTap: () => Nav.push(context, 'B18'),
      label: '${d.day} ${d.date}, ${fmtInt(d.steps)} steps${met ? ', goal reached' : ''}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          // Grows a little for large text, then ellipsizes; never clips.
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 84, maxWidth: 108),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.day, style: BaraText.subb, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(d.date, style: capC2, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(child: Track(value: (d.steps / 12000).clamp(0.0, 1.0), height: 6, color: met ? BaraColors.caramel : CColors.lightCaramel)),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56),
            child: Text(fmtInt(d.steps), style: BaraText.num(BaraText.sub), textAlign: TextAlign.right, maxLines: 1, softWrap: false),
          ),
          const SizedBox(width: 12),
          Opacity(opacity: met ? 1 : 0, child: const BaraIcon('check', size: 18, weight: 2.6, color: BaraColors.sageInk)),
        ]),
      ),
    );
  }
}
