import 'package:bara_domain/bara_domain.dart';
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 27 · Personal records. Source: C27-Records.dc.html on the canvas.
class C27Records extends StatelessWidget {
  const C27Records({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    const light = Color(0xFFE9D6C2);
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          const CNav(title: 'Personal records'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Enter(
              kind: EnterKind.enter,
              child: PressScale(
                onTap: () => Nav.push(context, 'C23'),
                semanticLabel: 'Best day, 14,388 steps on Saturday 8 November',
                child: ExcludeSemantics(
                  // Grows with large text instead of clipping: the card is at
                  // least 236 pt and the text column takes the space left of
                  // Bara.
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 236),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(28)),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(right: -18, bottom: -6, child: BaraArt(pose: BaraPose.running, tone: app.tone, outfit: app.outfit, size: 168)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 0, 20),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const CTag('Best day', icon: 'trophy', iconSize: 13, bg: Color(0x24FFF5E9), fg: BaraColors.peach),
                              const SizedBox(height: 14),
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text('14,388', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 52, height: 56 / 52, color: BaraColors.vanilla, fontFeatures: BaraText.tab)),
                              ),
                              Text('steps on Saturday 8 November', style: BaraText.sub.copyWith(color: light)),
                              const SizedBox(height: 10),
                              Text('10.6 km. The day you found the long way round the park.', style: BaraText.fn.copyWith(color: light)),
                            ]),
                          ),
                          // Room for Bara on the right.
                          const SizedBox(width: 130),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Enter.step(
              4,
              Column(children: [
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: _Record(icon: 'clock', label: 'Longest walk', value: '1 h 12 m', note: '7,940 steps, 5.9 km', onTap: () => Nav.push(context, 'B18'))),
                    const SizedBox(width: 10),
                    Expanded(child: _Record(icon: 'calendar', label: 'Best week', value: '61,430', note: '3 to 9 November', onTap: () => Nav.push(context, 'C22'))),
                  ]),
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    // Hidden in the streak holdout's control arm; Busiest hour
                    // then takes the full row.
                    if (app.streakOn) ...[
                      Expanded(
                        child: _Record(
                          icon: 'leaf',
                          label: 'Longest streak',
                          value: app.bestStreak == 1 ? '1 day' : '${app.bestStreak} days',
                          note: _bestRunDates(app),
                          onTap: () => Nav.push(context, 'C25'),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: _Record(icon: 'sparkle', label: 'Busiest hour', value: '2,410', note: '10 am on 8 November', onTap: () => Nav.push(context, 'B19'))),
                  ]),
                ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              'Records are counted from your first day with BaraSteps, 2 September. Imported Health history is shown in insights but never sets records you didn’t walk with Bara.',
              style: fnC2,
            ),
          ),
        ]),
      ),
    );
  }

  static const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  /// First to last walk day of the longest streak, e.g. "1 to 21 September".
  /// Runs follow the shared rules: a cozy day bridges, a missed day ends one,
  /// and the earliest run wins a tie.
  static String _bestRunDates(AppState app) {
    final days = app.streakResult.days;
    var run = 0;
    var best = 0;
    int? start;
    int? bestStart;
    int? bestEnd;
    for (var i = 0; i < days.length; i++) {
      switch (days[i]) {
        case DayStatus.qualified:
          if (run == 0) start = i;
          run++;
          if (run > best) {
            best = run;
            bestStart = start;
            bestEnd = i;
          }
        case DayStatus.missed:
          run = 0;
        case DayStatus.cozy || DayStatus.todayPending:
          break;
      }
    }
    if (bestStart == null || bestEnd == null) return 'Not started yet';
    final a = AppState.streakFrom.addDays(bestStart);
    final b = AppState.streakFrom.addDays(bestEnd);
    if (a == b) return '${b.day} ${_months[b.month - 1]}';
    return a.month == b.month && a.year == b.year ? '${a.day} to ${b.day} ${_months[b.month - 1]}' : '${a.day} ${_months[a.month - 1]} to ${b.day} ${_months[b.month - 1]}';
  }
}

class _Record extends StatelessWidget {
  const _Record({required this.icon, required this.label, required this.value, required this.note, required this.onTap});
  final String icon;
  final String label;
  final String value;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BaraCard(
        onTap: onTap,
        semanticLabel: '$label, $value, $note',
        child: ExcludeSemantics(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconWell(icon),
            const SizedBox(height: 12),
            Text(label, style: capC2),
            Text(value, style: BaraText.num(BaraText.t2)),
            Text(note, style: BaraText.num(capC2)),
          ]),
        ),
      );
}
