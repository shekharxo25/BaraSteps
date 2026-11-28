import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// Colours used only by the activity group (inline values on the canvas).
abstract final class CColors {
  /// Bars for days under the goal (`#E9C9A8`). Never red for "missed".
  static const lightCaramel = Color(0xFFE9C9A8);

  /// Deep sage used for text on sage surfaces (`#3F4C33`).
  static const sageDeep = Color(0xFF3F4C33);

  /// Light sage fills (`#AFC198`).
  static const sageLight = Color(0xFFAFC198);

  /// Monthly recap header (`#F6E6D2`).
  static const recapPeach = Color(0xFFF6E6D2);

  /// Hairline between week rows (`rgba(41,35,31,.08)`).
  static const rowSep = Color(0x1429231F);
}

/// Today on the canvas.
const kToday = 26;

/// Weekday of a November date. On the canvas 1 November is a Saturday.
String novWeekday(int d) => const ['Saturday', 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'][(d - 1) % 7];

/// Distance as the canvas computes it (about 0.74 m a step), e.g. "42.3".
String kmFor(int steps) => (steps * 0.00074).toStringAsFixed(1);

// ------------------------------------------------------------ month stats --

/// November so far, computed from [kNovSteps] (the one list the charts,
/// calendar and streak read), so every activity screen quotes the same
/// total, average and goal days.
class NovStats {
  NovStats(int goal)
      : days = kNovSteps.length,
        total = kNovSteps.fold(0, (a, b) => a + b),
        goalDays = kNovSteps.where((v) => v >= goal).length,
        best = kNovSteps.reduce(math.max);

  final int days;
  final int total;
  final int goalDays;
  final int best;

  int get average => (total / days).round();
  double get goalRate => goalDays / days;
  int get goalPercent => (goalRate * 100).round();
}

/// Steps in the November week starting on Monday [monday] (up to today).
int novWeekTotal(int monday) {
  var sum = 0;
  for (var d = monday; d < monday + 7 && d <= kToday; d++) {
    sum += kNovSteps[d - 1];
  }
  return sum;
}

/// October on the canvas (the monthly recap).
const kOctSteps = 221304;
const kOctGoalDays = 17;
const kOctDays = 31;
double get octGoalRate => kOctGoalDays / kOctDays;

// ------------------------------------------------------------- milestones --

/// A milestone medal. [howTo] is the gentle "how to earn it" line shown for
/// medals not earned yet.
class Milestone {
  const Milestone(this.icon, this.label, {this.earned = false, this.howTo = ''});
  final String icon;
  final String label;
  final bool earned;
  final String howTo;
}

/// Every milestone, earned first. Activity (C21) and Milestones (C26) both
/// count from this list.
final List<Milestone> kMilestones = [
  const Milestone('flag', 'First walk', earned: true),
  const Milestone('star', '10k day', earned: true),
  const Milestone('route', '100 km walked', earned: true),
  const Milestone('trophy', 'Marathon week', earned: true),
  const Milestone('map', 'Meadow Path', earned: true),
  Milestone('sparkle', '20k day', howTo: 'Walk 20,000 steps in one day. Your best so far is ${fmtInt(kNovSteps.reduce(math.max))}.'),
  const Milestone('moon', 'Night stroll', howTo: 'Take a walk after 8 pm. Any evening counts.'),
  const Milestone('steps', 'One million steps', howTo: 'Walk a million steps with Bara. You’re at 712,480.'),
  const Milestone('sun', 'Early bird', howTo: 'Take 10 walks before 8 am. You’ve done 7.'),
];

/// Milestones earned so far.
final int kMilestonesEarned = kMilestones.where((m) => m.earned).length;

/// Inline text helper: a `<p>` with a style.
Text p(String text, TextStyle style, {TextAlign? align, int? maxLines}) => Text(text, style: style, textAlign: align, maxLines: maxLines);

/// `.cap .c2`
final TextStyle capC2 = BaraText.cap.copyWith(color: BaraColors.text2);

/// `.fn .c2`
final TextStyle fnC2 = BaraText.fn.copyWith(color: BaraColors.text2);

/// The `.nav` row for this group: back (to Activity when there is nothing
/// to pop), a centred title or custom middle, and a 44 pt trailing slot.
class CNav extends StatelessWidget {
  const CNav({super.key, this.title, this.middle, this.trailing, this.backLabel = 'Back to Activity'});
  final String? title;
  final Widget? middle;
  final Widget? trailing;
  final String backLabel;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: BaraGeo.navH,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            IconBtnPlain(icon: 'back', label: backLabel, onTap: () => Nav.back(context, fallback: 'C21')),
            const SizedBox(width: 8),
            Expanded(
              child: Center(
                child: middle ??
                    (title == null
                        ? const SizedBox()
                        : Semantics(header: true, child: Text(title!, style: BaraText.navTitle, maxLines: 1, overflow: TextOverflow.ellipsis))),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(width: 44, child: trailing),
          ]),
        ),
      );
}

/// `.tag` with a configurable icon size (the canvas uses 13 and 14 pt).
class CTag extends StatelessWidget {
  const CTag(this.label, {super.key, this.icon, this.bg = BaraColors.bg2, this.fg = BaraColors.cocoa, this.iconSize = 14});
  final String label;
  final String? icon;
  final Color bg;
  final Color fg;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[BaraIcon(icon!, size: iconSize, color: fg), const SizedBox(width: 4)],
          Text(label, style: BaraText.cap.copyWith(fontWeight: FontWeight.w600, color: fg)),
        ]),
      );
}

/// Trailing chevron (`.c3` next, 16 pt).
class CChevron extends StatelessWidget {
  const CChevron({super.key});
  @override
  Widget build(BuildContext context) => const BaraIcon('next', size: 16, color: BaraColors.text3);
}

/// A link surface (`a.row`, `a.card`): button semantics, click cursor and a
/// soft tint while pressed.
class CTap extends StatefulWidget {
  const CTap({super.key, required this.child, required this.onTap, this.label, this.tint = true, this.radius = 0});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final bool tint;
  final double radius;

  @override
  State<CTap> createState() => _CTapState();
}

class _CTapState extends State<CTap> {
  bool _down = false;

  void _set(bool v) {
    if (v != _down) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return Semantics(
      button: on,
      enabled: on,
      label: widget.label,
      excludeSemantics: widget.label != null,
      child: MouseRegion(
        cursor: on ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: on ? (_) => _set(true) : null,
          onTapUp: on ? (_) => _set(false) : null,
          onTapCancel: on ? () => _set(false) : null,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: _down && widget.tint ? const Color(0x0D29231F) : const Color(0x00000000),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// A stat in a trio: `.cap .c2` label over a `.t3 .num` value.
class CStat extends StatelessWidget {
  const CStat(this.label, this.value, {super.key, this.valueColor = BaraColors.text});
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label, $value',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: capC2),
          Text(value, style: BaraText.num(BaraText.t3).copyWith(color: valueColor)),
        ]),
      );
}

/// Info tile: leading line icon, title and note.
class CInfoTile extends StatelessWidget {
  const CInfoTile({super.key, required this.icon, required this.title, required this.note, this.card = false, this.extra, this.noteGap = 0});
  final String icon;
  final String title;
  final String note;
  final bool card;
  final Widget? extra;
  final double noteGap;

  @override
  Widget build(BuildContext context) {
    final body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconWell(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: BaraText.subb),
            SizedBox(height: noteGap),
            Text(note, style: fnC2),
          ]),
        ),
      ]),
      ?extra,
    ]);
    return card ? BaraCard(child: body) : BaraTile(child: body);
  }
}

/// A Bara crop inside a rounded well (recap row thumbnails, chapter avatars).
class CBaraThumb extends StatelessWidget {
  const CBaraThumb({super.key, required this.pose, this.tone, this.outfit, required this.size, required this.artSize, required this.dx, required this.dy, this.radius = 9, this.bg = BaraColors.peach});
  final BaraPose pose;
  final BaraTone? tone;
  final BaraOutfit? outfit;
  final double size;
  final double artSize;
  final double dx;
  final double dy;
  final double radius;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: dx,
          top: dy,
          child: ExcludeSemantics(child: BaraArt(pose: pose, tone: tone ?? app.tone, outfit: outfit ?? app.outfit, size: artSize)),
        ),
      ]),
    );
  }
}

/// Horizontal dashed rule (`border-top: dashed`).
class CDashedLine extends StatelessWidget {
  const CDashedLine({super.key, this.color = const Color(0x4729231F), this.width = 1.5, this.dash = 4, this.gap = 4});
  final Color color;
  final double width;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: width,
        child: CustomPaint(painter: _DashPainter(color, width, dash, gap), size: Size.infinite),
      );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.width, this.dash, this.gap);
  final Color color;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    final y = width / 2;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset((x + dash).clamp(0, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Share action for screens whose canvas share button has no destination.
void cShare(BuildContext context, String text) => showBaraToast(context, text, icon: 'share');
