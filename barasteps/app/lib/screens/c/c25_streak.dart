import 'package:bara_domain/bara_domain.dart';
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 25 · Streak. Source: C25-Streak.dc.html on the canvas.
///
/// Everything comes from [AppState] (the shared `bara_domain` rules). Users
/// in the streak holdout's control arm get a calm page with no streak, so
/// deep links still land somewhere.
class C25Streak extends StatelessWidget {
  const C25Streak({super.key});

  static const _window = 14;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    if (!app.streakOn) return const _NoStreak();

    final half = app.qualifyAt;
    final hl = BaraText.hl.copyWith(color: CColors.sageDeep);
    final streak = app.streak;
    final best = app.bestStreak;
    final days = app.lastDays(_window);
    final first = app.today.addDays(1 - days.length);
    final lastMissed = days.lastIndexOf(DayStatus.missed);

    return BaraScreen(
      child: Stack(children: [
        // Sage hero
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 380,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(color: BaraColors.sageSoft, borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
            child: Stack(children: [
              const Positioned(left: 0, right: 0, bottom: 0, child: Opacity(opacity: .85, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 220))),
              Positioned(right: 18, bottom: 24, child: BaraArt(pose: BaraPose.stretching, tone: app.tone, outfit: app.outfit, size: 190)),
            ]),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 34),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: BaraGeo.safeTop),
            CNav(
              title: 'Walking streak',
              trailing: IconBtn(icon: 'share', size: 20, label: 'Share streak', onTap: () => cShare(context, 'Your streak card is ready to share')),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
              child: Semantics(
                label: '${_days(streak)} in a row',
                excludeSemantics: true,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Odometer(
                    '$streak',
                    delay: const Duration(milliseconds: 200),
                    style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 88, height: 1, color: CColors.sageDeep),
                  ),
                  Text(streak == 1 ? 'day in a row' : 'days in a row', style: hl),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 170,
                  child: Text(
                    '${streak > 0 ? 'Your sprout is growing.' : 'Any small walk starts it again.'} Best so far: ${_days(best)}.',
                    style: BaraText.fn.copyWith(color: CColors.sageDeep),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 132),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: BaraCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                    Expanded(child: Text('Last $_window days', style: BaraText.subb)),
                    Text(_range(first, app.today, short: true), style: capC2),
                  ]),
                  const SizedBox(height: 12),
                  Semantics(
                    label: _summary(days, first, app.today),
                    image: true,
                    excludeSemantics: true,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        for (var i = 0; i < days.length; i++)
                          _Leaf(
                            n: first.addDays(i).day,
                            status: days[i],
                            current: i > lastMissed,
                            delay: Duration(milliseconds: 300 + i * 45),
                          ),
                      ]),
                      const SizedBox(height: 12),
                      const Wrap(spacing: 16, runSpacing: 6, children: [
                        _Key(status: DayStatus.qualified, label: 'Walk day'),
                        _Key(status: DayStatus.cozy, label: 'Cozy day, streak kept'),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                app.streakRisk.atRisk
                    ? CInfoTile(
                        icon: 'leaf',
                        title: 'Today’s walk keeps it going',
                        note: app.yesterdayCozy
                            ? 'Yesterday was your cozy day, so a short walk today keeps your streak safe.'
                            : 'This week’s cozy day is used. A short walk today keeps your streak safe.',
                      )
                    : app.cozyAvailable
                    ? const CInfoTile(
                        icon: 'moon',
                        title: '1 cozy day ready',
                        note: 'Need a rest? A cozy day keeps your streak safe. You get one each week, and it’s used automatically.',
                      )
                    : const CInfoTile(
                        icon: 'moon',
                        title: 'Cozy day used this week',
                        note: 'It kept your streak safe. A fresh one comes back on Monday.',
                      ),
                const SizedBox(height: 10),
                CInfoTile(
                  icon: 'info',
                  title: 'What counts',
                  note: 'Any day with at least half your goal, ${fmtInt(half)} steps, keeps the streak going.',
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  /// "1 day", "12 days".
  static String _days(int n) => n == 1 ? '1 day' : '$n days';

  static const _monthsShort = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static const _monthsLong = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  /// "13 to 26 Nov", or "28 Oct to 10 Nov" across a month.
  static String _range(CalendarDate a, CalendarDate b, {bool short = false}) {
    final m = short ? _monthsShort : _monthsLong;
    return a.month == b.month && a.year == b.year ? '${a.day} to ${b.day} ${m[b.month - 1]}' : '${a.day} ${m[a.month - 1]} to ${b.day} ${m[b.month - 1]}';
  }

  /// Screen reader summary of the leaves.
  static String _summary(List<DayStatus> days, CalendarDate first, CalendarDate today) {
    final walks = days.where((d) => d == DayStatus.qualified).length;
    final cozy = days.where((d) => d == DayStatus.cozy).length;
    final rest = days.where((d) => d == DayStatus.missed).length;
    final parts = [
      _days(walks).replaceFirst('day', 'walk day'),
      if (cozy > 0) cozy == 1 ? '1 cozy day that kept the streak' : '$cozy cozy days that kept the streak',
      if (rest > 0) _days(rest).replaceFirst('day', 'rest day'),
    ];
    final todayNote = days.last == DayStatus.todayPending ? ' Today is still open.' : '';
    return 'Last ${days.length} days, ${_range(first, today)}: ${parts.join(', ')}.$todayNote';
  }
}

class _Leaf extends StatelessWidget {
  const _Leaf({required this.n, required this.status, required this.current, required this.delay});
  final int n;
  final DayStatus status;
  final bool current;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final today = status == DayStatus.todayPending;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Enter(kind: EnterKind.pop, delay: delay, child: _LeafDot(status: status, current: current)),
      const SizedBox(height: 4),
      Text(
        '$n',
        style: TextStyle(
          fontFamily: 'Inter',
          fontWeight: today ? FontWeight.w700 : FontWeight.w500,
          fontSize: 10,
          height: 12 / 10,
          color: today ? BaraColors.sageInk : BaraColors.text2,
        ),
      ),
    ]);
  }
}

/// One day's mark: a filled leaf for a walk day, a moon for a cozy day, an
/// empty ring for a rest day and a soft sage ring for today.
class _LeafDot extends StatelessWidget {
  const _LeafDot({required this.status, this.current = true, this.size = 20});
  final DayStatus status;
  final bool current;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (Color? fill, Border? border, String? icon, Color iconColor) = switch (status) {
      DayStatus.qualified => (current ? BaraColors.sageStrong : CColors.sageLight, null, 'leaf', BaraColors.elevated),
      DayStatus.cozy => (BaraColors.sageSoft, Border.all(color: CColors.sageLight, width: 1.5), 'moon', BaraColors.sageInk),
      DayStatus.missed => (null, Border.all(color: const Color(0x4029231F), width: 1.5), null, BaraColors.text3),
      DayStatus.todayPending => (null, Border.all(color: BaraColors.sage, width: 1.5), 'leaf', CColors.sageLight),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: fill, border: border),
      child: icon == null ? null : BaraIcon(icon, size: size * .6, weight: 2.4, color: iconColor),
    );
  }
}

/// Legend entry under the leaves.
class _Key extends StatelessWidget {
  const _Key({required this.status, required this.label});
  final DayStatus status;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        _LeafDot(status: status, size: 14),
        const SizedBox(width: 6),
        Text(label, style: capC2),
      ]);
}

/// The control arm of the streak holdout: nothing is counted here.
class _NoStreak extends StatelessWidget {
  const _NoStreak();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return BaraScreen(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: BaraGeo.safeTop),
        const CNav(title: 'Your walks'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 34),
            child: Enter(
              kind: EnterKind.enter,
              child: Column(children: [
                Container(
                  height: 220,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: BaraColors.sageSoft, borderRadius: BorderRadius.circular(28)),
                  child: Stack(children: [
                    const Positioned(left: 0, right: 0, bottom: 0, child: Opacity(opacity: .85, child: SceneArt(env: SceneEnv.meadow, width: 350, height: 140))),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ExcludeSemantics(child: BaraArt(pose: BaraPose.resting, tone: app.tone, outfit: app.outfit, size: 170)),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                Semantics(header: true, child: Text('Nothing to keep up with here', style: BaraText.t2, textAlign: TextAlign.center)),
                const SizedBox(height: 8),
                Text(
                  'Bara isn’t counting anything on this page. Walk when it suits you. Every walk is saved in your activity.',
                  style: BaraText.sub.copyWith(color: BaraColors.text2),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                BaraButton('See your activity', onTap: () => Nav.go(context, 'C21')),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
