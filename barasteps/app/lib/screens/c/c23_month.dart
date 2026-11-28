import 'package:bara_domain/bara_domain.dart' show CalendarDate, DayStatus;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 23 · Monthly activity. Source: C23-Month.dc.html on the canvas.
class C23Month extends StatefulWidget {
  const C23Month({super.key});

  @override
  State<C23Month> createState() => _C23MonthState();
}

class _C23MonthState extends State<C23Month> {
  int _sel = 8;

  @override
  Widget build(BuildContext context) {
    final goal = context.app.goal;
    final half = context.app.qualifyAt;
    final sv = kNovSteps[_sel - 1];
    final app = context.app;
    final status = _sel == kToday ? null : app.statusOn(CalendarDate(2026, 11, _sel));
    final note = _sel == 8
        ? 'Your best day this month'
        : sv >= goal
            ? 'Goal reached'
            : status == DayStatus.cozy
                ? (app.streakOn ? 'A cozy day, streak kept' : 'A rest day')
                : sv >= half
                    ? (app.streakOn ? 'A walk day, streak kept' : 'A walk day')
                    : 'A calm day';
    final nov = NovStats(goal);

    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          CNav(
            middle: Row(mainAxisSize: MainAxisSize.min, children: [
              _Arrow(icon: 'back', label: 'October', onTap: () => Nav.push(context, 'C29')),
              Semantics(header: true, child: Text('November 2026', style: BaraText.navTitle)),
              const _Arrow(icon: 'next', label: 'Next month, not available yet'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(children: [
              _Head('${nov.goalDays}', 'goal days', color: BaraColors.sageInk),
              const SizedBox(width: 18),
              _Head(fmtInt(nov.average), 'daily average'),
              const SizedBox(width: 18),
              _Head(fmtInt(nov.total), 'steps'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: BaraCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              child: Column(children: [
                ExcludeSemantics(
                  child: Row(children: [
                    for (var i = 0; i < 7; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(child: Text(const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i], style: capC2, textAlign: TextAlign.center)),
                    ],
                  ]),
                ),
                const SizedBox(height: 6),
                Semantics(
                  label: 'November calendar',
                  container: true,
                  child: Column(children: [
                    for (var r = 0; r < 5; r++) ...[
                      if (r > 0) const SizedBox(height: 6),
                      Row(children: [
                        for (var c = 0; c < 7; c++) ...[
                          if (c > 0) const SizedBox(width: 4),
                          Expanded(child: _cell(r * 7 + c - 4, goal, half)),
                        ],
                      ]),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Wrap(spacing: 14, runSpacing: 6, children: [
              const _Legend('Goal reached', fill: BaraColors.caramel),
              _Legend('Walk day (${fmtInt(half)}+)', fill: BaraColors.peach),
              const _Legend('Calm day', ring: true),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: BaraTile(
              padding: EdgeInsets.zero,
              child: CTap(
                radius: 16,
                onTap: () => Nav.push(context, 'B18'),
                label: '${novWeekday(_sel)} $_sel November, ${fmtInt(sv)} steps. $note',
                child: Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${novWeekday(_sel)} $_sel November', style: BaraText.subb),
                          Text(note, style: fnC2),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Text(fmtInt(sv), style: BaraText.num(BaraText.t2)),
                      const SizedBox(width: 12),
                      const CChevron(),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  /// [d] is the November date; 0 and below are the leading blanks.
  Widget _cell(int d, int goal, int half) {
    if (d < 1) return const SizedBox(height: 44);
    final future = d > kToday;
    final today = d == kToday;
    final sel = d == _sel;
    final steps = future ? 0 : kNovSteps[d - 1];
    final met = !future && steps >= goal;
    final walk = !future && steps >= half;
    final bg = future ? const Color(0x00000000) : met ? BaraColors.caramel : walk ? BaraColors.peach : const Color(0x00000000);
    final fg = future ? BaraColors.text3 : met ? BaraColors.elevated : BaraColors.text;
    final Border? border = sel
        ? null
        : today
            ? Border.all(color: BaraColors.text, width: 2)
            : (!future && !walk)
                ? Border.all(color: const Color(0x4029231F), width: 1.5)
                : null;
    final label = future ? '$d November, upcoming' : '$d November, ${fmtInt(steps)} steps${met ? ', goal reached' : ''}';

    return Semantics(
      button: true,
      enabled: !future,
      selected: sel,
      label: label,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: future ? MouseCursor.defer : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: future ? null : () => setState(() => _sel = d),
          child: SizedBox(
            height: 44,
            child: Center(
              // One quick fade for the whole month; no per-cell pop.
              child: Enter(
                kind: EnterKind.fade,
                duration: const Duration(milliseconds: 200),
                child: Opacity(
                  opacity: future ? .55 : 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: BaraMotion.easeOut,
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: bg,
                      shape: BoxShape.circle,
                      border: border,
                      boxShadow: sel
                          ? const [BoxShadow(color: BaraColors.text, spreadRadius: 4.5), BoxShadow(color: BaraColors.surface, spreadRadius: 2.5)]
                          : const [BoxShadow(color: Color(0x00000000), spreadRadius: 0), BoxShadow(color: Color(0x00000000), spreadRadius: 0)],
                    ),
                    child: Text('$d', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14, height: 1, color: fg, fontFeatures: BaraText.tab)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, this.onTap});
  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: .92,
        onTap: onTap,
        semanticLabel: label,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(child: Opacity(opacity: onTap == null ? .3 : 1, child: BaraIcon(icon, size: 18, color: BaraColors.text))),
        ),
      );
}

class _Head extends StatelessWidget {
  const _Head(this.value, this.label, {this.color = BaraColors.text});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$value $label',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: BaraText.num(BaraText.t2).copyWith(color: color)),
          Text(label, style: capC2),
        ]),
      );
}

class _Legend extends StatelessWidget {
  const _Legend(this.label, {this.fill, this.ring = false});
  final String label;
  final Color? fill;
  final bool ring;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: ring ? Border.all(color: const Color(0x4029231F), width: 1.5) : null),
        ),
        const SizedBox(width: 6),
        Text(label, style: BaraText.cap),
      ]);
}
