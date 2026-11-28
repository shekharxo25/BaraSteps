import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 22 · Weekly activity. Source: C22-Week.dc.html on the canvas.
///
/// The canvas shows 17 to 23 November; the arrows step through the other
/// November weeks using the month's data (future days are hidden, the
/// current week reads "so far").
class C22Week extends StatefulWidget {
  const C22Week({super.key});

  @override
  State<C22Week> createState() => _C22WeekState();
}

/// Monday of each November week with data on the canvas.
const _mondays = [3, 10, 17, 24];
const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class _C22WeekState extends State<C22Week> {
  int _w = 2;

  List<int> _vals(int w) {
    final start = _mondays[w];
    return [for (var d = start; d < start + 7 && d <= kToday; d++) kNovSteps[d - 1]];
  }

  void _go(int w) {
    if (w < 0 || w >= _mondays.length) return;
    setState(() => _w = w);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final goal = app.goal;
    final vals = _vals(_w);
    final partial = vals.length < 7;
    final total = vals.fold<int>(0, (a, b) => a + b);
    final start = _mondays[_w];
    final title = '$start to ${start + 6} November';
    int? pct;
    if (_w > 0 && !partial) {
      final prev = _vals(_w - 1).fold<int>(0, (a, b) => a + b);
      final change = ((total - prev) / prev * 100).round();
      if (change > 0) pct = change;
    }
    final met = vals.where((v) => v >= goal).length;
    final tick = (goal / 12000).clamp(0.0, 1.0);

    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          CNav(
            // The title takes the fixed slot between the arrows, so the
            // arrows stay put under the finger as the dates change.
            middle: Row(children: [
              _Arrow(icon: 'back', label: 'Previous week', enabled: _w > 0, onTap: () => _go(_w - 1)),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(title, style: BaraText.num(BaraText.navTitle), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              _Arrow(icon: 'next', label: 'Next week', enabled: _w < _mondays.length - 1, onTap: () => _go(_w + 1)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Odometer(fmtInt(total), style: BaraText.bigNum),
                  Text(partial ? 'steps so far this week' : 'steps this week', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                  if (pct != null) ...[
                    const SizedBox(height: 8),
                    Enter(
                      key: ValueKey('tag$_w'),
                      kind: EnterKind.fade,
                      child: CTag('$pct% more than the week before', icon: 'trend', bg: BaraColors.sageSoft, fg: CColors.sageDeep),
                    ),
                  ],
                ]),
              ),
              const SizedBox(width: 12),
              BaraArt(pose: BaraPose.encouraging, tone: app.tone, outfit: app.outfit, size: 104),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Semantics(
              label: 'Steps per day, goal ${fmtInt(goal)}',
              container: true,
              child: BaraCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(key: ValueKey(_w), children: [
                  for (var i = 0; i < vals.length; i++)
                    _DayRow(
                      day: _dayNames[i],
                      value: vals[i],
                      met: vals[i] >= goal,
                      tick: tick,
                      first: i == 0,
                      delay: Duration(milliseconds: 150 + i * 70),
                      onTap: () => Nav.push(context, 'B18'),
                    ),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Text('The thin line marks your ${fmtInt(goal)} goal. Ticks show goal days.', style: capC2),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              Expanded(child: _StatTile('Daily average', fmtInt(total / vals.length))),
              const SizedBox(width: 8),
              Expanded(child: _StatTile('Goal days', '$met of ${vals.length}', color: BaraColors.sageInk)),
              const SizedBox(width: 8),
              Expanded(child: _StatTile('Distance', '${kmFor(total)} km')),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Borderless 44 pt week arrow inside the nav title.
class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, required this.enabled, required this.onTap});
  final String icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: .92,
        enabled: enabled,
        onTap: onTap,
        semanticLabel: enabled ? label : '$label, not available',
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: enabled ? 1 : .3,
              child: BaraIcon(icon, size: 18, color: BaraColors.text),
            ),
          ),
        ),
      );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.value, required this.met, required this.tick, required this.first, required this.delay, required this.onTap});
  final String day;
  final int value;
  final bool met;
  final double tick;
  final bool first;
  final Duration delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CTap(
        onTap: onTap,
        tint: false,
        label: '$day, ${fmtInt(value)} steps${met ? ', goal reached' : ''}',
        child: Container(
          height: 46,
          decoration: BoxDecoration(border: first ? null : const Border(top: BorderSide(color: CColors.rowSep))),
          child: Row(children: [
            SizedBox(
              width: 34,
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(day, style: BaraText.subb)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LayoutBuilder(builder: (context, c) {
                final w = c.maxWidth;
                return SizedBox(
                  height: 12,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Container(decoration: BoxDecoration(color: const Color(0x0F29231F), borderRadius: BorderRadius.circular(6))),
                    GrowTo(
                      value: (value / 12000).clamp(0.0, 1.0),
                      delay: delay,
                      builder: (t) => Container(
                        width: w * t,
                        height: 12,
                        decoration: BoxDecoration(color: met ? BaraColors.caramel : CColors.lightCaramel, borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                    Positioned(left: w * tick, top: -4, bottom: -4, width: 1.5, child: Container(color: const Color(0x4D29231F))),
                  ]),
                );
              }),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 52,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(fmtInt(value), style: BaraText.num(BaraText.sub), textAlign: TextAlign.right, softWrap: false),
              ),
            ),
            const SizedBox(width: 10),
            Opacity(opacity: met ? 1 : 0, child: const BaraIcon('check', size: 18, weight: 2.6, color: BaraColors.sageInk)),
          ]),
        ),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value, {this.color = BaraColors.text});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => BaraTile(
        padding: const EdgeInsets.all(12),
        child: SizedBox(width: double.infinity, child: CStat(label, value, valueColor: color)),
      );
}
