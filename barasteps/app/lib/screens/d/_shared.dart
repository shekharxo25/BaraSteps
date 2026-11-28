// Widgets and demo state shared by the Explore and collection screens (D31–D40).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';

// ------------------------------------------------------------ demo state --

/// Group-local demo state that AppState does not carry.
abstract final class DLocal {
  /// Name of the friend walking with the user (selected ring on D35).
  static final companion = ValueNotifier<String>('Bara');

  /// Friend opened from the collection (D35 → D36). Set before pushing D36.
  static String viewingFriend = 'Mochi';

  /// Place opened on the environment detail (D31/D33 → D32). Set before
  /// pushing D32.
  static SceneEnv detailPlace = SceneEnv.bamboo;

  /// D32 was opened from the active journey (D33), so its "keep walking"
  /// action goes back rather than pushing another journey screen.
  static bool detailFromJourney = false;

  /// Place chosen in the customization editor (D38).
  static SceneEnv place = SceneEnv.hotspring;

  static const toneNames = {
    BaraTone.caramel: 'Bara',
    BaraTone.oat: 'Mochi',
    BaraTone.mocha: 'Cocoa',
    BaraTone.honey: 'Yuzu',
  };

  /// Bara's look elsewhere in the group: the chosen tone and outfit.
  static (BaraTone, BaraOutfit) look(AppState s) => (s.tone, s.outfit);

  /// Makes [friend] the walking companion (recolouring Bara to their tone)
  /// and says so in a toast with Undo, which restores the previous look.
  static void walkWith(BuildContext context, DFriend friend, {VoidCallback? onUndo}) {
    final app = context.appRead;
    final prevTone = app.tone;
    final prevCompanion = companion.value;
    companion.value = friend.name;
    app.setTone(friend.tone);
    showBaraToast(
      context,
      '${friend.name} is walking with you',
      icon: 'paw',
      action: 'Undo',
      onAction: () {
        companion.value = prevCompanion;
        app.setTone(prevTone);
        onUndo?.call();
      },
    );
  }
}

// --------------------------------------------------------------- friends --

/// A friend in the collection, with what the detail screen (D36) shows.
class DFriend {
  const DFriend({
    required this.name,
    required this.tone,
    required this.outfit,
    required this.set,
    required this.scene,
    required this.bio,
    required this.tags,
    required this.unlock,
    required this.joined,
    required this.cheer,
  });

  final String name;
  final BaraTone tone;
  final BaraOutfit outfit;

  /// e.g. "Meadow friend 2 of 4".
  final String set;
  final SceneEnv scene;
  final String bio;
  final List<String> tags;
  final String unlock;
  final String joined;
  final String cheer;

  static const all = [
    DFriend(
      name: 'Bara',
      tone: BaraTone.caramel,
      outfit: BaraOutfit.none,
      set: 'Meadow friend 1 of 4',
      scene: SceneEnv.meadow,
      bio: 'Your first walking buddy. Bara loves a slow loop, a warm drink after and a good sit by the water.',
      tags: ['First friend', 'Steady', 'Cozy'],
      unlock: 'With you from your very first walk',
      joined: 'Joined you on 2 September',
      cheer: '“Every step counts, even the small ones.”',
    ),
    DFriend(
      name: 'Mochi',
      tone: BaraTone.oat,
      outfit: BaraOutfit.scarf,
      set: 'Meadow friend 2 of 4',
      scene: SceneEnv.meadow,
      bio: 'Soft-spoken and endlessly patient. Mochi loves early mornings and never passes a puddle without peeking in.',
      tags: ['Morning walker', 'Patient', 'Cozy'],
      unlock: 'Unlocked by walking 100 km',
      joined: 'Joined you on 14 October',
      cheer: '“Let’s take the scenic route.”',
    ),
    DFriend(
      name: 'Cocoa',
      tone: BaraTone.mocha,
      outfit: BaraOutfit.beanie,
      set: 'Meadow friend 3 of 4',
      scene: SceneEnv.meadow,
      bio: 'A big-hearted homebody who still never misses an evening stroll. Cocoa knows every bench with a view.',
      tags: ['Evening walker', 'Gentle', 'Cozy'],
      unlock: 'Unlocked by your first 10k day',
      joined: 'Joined you on 8 September',
      cheer: '“Let’s find a bench with a view.”',
    ),
    DFriend(
      name: 'Yuzu',
      tone: BaraTone.honey,
      outfit: BaraOutfit.sunhat,
      set: 'Meadow friend 4 of 4',
      scene: SceneEnv.meadow,
      bio: 'Bright, curious and always a few steps ahead. Yuzu stops for every flower and somehow still gets there first.',
      tags: ['Sunny', 'Curious', 'Quick'],
      unlock: 'Unlocked by finishing Meadow Path',
      joined: 'Joined you on 29 October',
      cheer: '“Race you to the next tree!”',
    ),
    DFriend(
      name: 'Pebble',
      tone: BaraTone.mocha,
      outfit: BaraOutfit.backpack,
      set: 'Onsen friend 1 of 4',
      scene: SceneEnv.hotspring,
      bio: 'A quiet explorer with a backpack full of snacks. Pebble waits at every bridge so nobody walks alone.',
      tags: ['Explorer', 'Thoughtful', 'Cozy'],
      unlock: 'Found at Steam Valley',
      joined: 'Joined you on 12 November',
      cheer: '“One more bridge, then a snack.”',
    ),
  ];

  /// The friend called [name], or Mochi when there is none.
  static DFriend byName(String name) => all.firstWhere((f) => f.name == name, orElse: () => all[1]);
}

/// Hot Spring Trail progress, derived from the shared journey steps.
class TrailInfo {
  TrailInfo(AppState s)
      : steps = s.journeySteps,
        length = s.journeyLength;

  final int steps;
  final int length;

  static const stops = [
    ('Pebble Bridge', 2000),
    ('Maple Steps', 7000),
    ('Steam Valley', 13000),
    ('Lantern Bath', 20000),
    ('The Hot Spring', 25000),
  ];

  double get progress => (steps / length).clamp(0.0, 1.0);
  int get percent => (progress * 100).round();
  int get remaining => math.max(0, length - steps);
  (String, int) get next => stops.firstWhere((s) => s.$2 > steps, orElse: () => stops.last);
  String get nextName => next.$1;
  int get toNext => math.max(0, next.$2 - steps);
  int get easyDays => math.max(1, (remaining / 1750).ceil());
}

// ---------------------------------------------------------------- scenes --

/// Scene cropped like the canvas Scene component (`xMidYMax slice`): the
/// 390 × 300 artwork is scaled to cover [width] × [height] and pinned to the
/// bottom centre. Renders the art at its native aspect so nothing is lost.
class DScene extends StatelessWidget {
  const DScene({super.key, required this.env, required this.width, required this.height});
  final SceneEnv env;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = math.max(width / 390, height / 300);
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.bottomCenter,
          minWidth: 390 * s,
          maxWidth: 390 * s,
          minHeight: 300 * s,
          maxHeight: 300 * s,
          child: SceneArt(env: env, width: 390 * s, height: 300 * s),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- controls --

/// A `.btn` with free colours and size (light-on-dark buttons, small pills,
/// icon-only share buttons).
class DBtn extends StatelessWidget {
  const DBtn({
    super.key,
    this.label,
    this.icon,
    this.iconSize = 20,
    this.iconWeight = 1.8,
    this.bg = BaraColors.espresso,
    this.fg = BaraColors.vanilla,
    this.width,
    this.height = 54,
    this.radius = 16,
    this.fontSize = 17,
    this.hPad = 20,
    this.onTap,
    this.semanticLabel,
    this.status = false,
    this.expand = true,
    this.hitPad = 0,
  });

  final String? label;
  final String? icon;
  final double iconSize;
  final double iconWeight;
  final Color bg;
  final Color fg;
  final double? width;
  final double height;
  final double radius;
  final double fontSize;
  final double hPad;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Renders as a status line (no press, announced politely).
  final bool status;

  /// Fills the available width unless [width] is set or this is false.
  final bool expand;

  /// Extra vertical hit area around a short pill so taps reach 44 pt.
  final double hitPad;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      height: height,
      width: width ?? (expand ? double.infinity : null),
      padding: EdgeInsets.symmetric(horizontal: hPad),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) BaraIcon(icon!, size: iconSize, color: fg, weight: iconWeight),
          if (icon != null && label != null) const SizedBox(width: 8),
          if (label != null)
            Flexible(
              child: Text(label!, maxLines: 1, overflow: TextOverflow.ellipsis, style: BaraText.button.copyWith(color: fg, fontSize: fontSize, height: 22 / 17)),
            ),
        ]),
      ),
    );
    if (status) return Semantics(liveRegion: true, label: semanticLabel ?? label, child: box);
    return PressScale(
      onTap: onTap,
      semanticLabel: semanticLabel ?? label,
      child: hitPad == 0 ? box : Padding(padding: EdgeInsets.symmetric(vertical: hitPad), child: box),
    );
  }
}

/// `.iconbtn` with free colours (close buttons on dark covers).
class DRoundBtn extends StatelessWidget {
  const DRoundBtn({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.iconSize = 22,
    this.bg = const Color(0xEBFFFCF7),
    this.fg = BaraColors.text,
    this.border = true,
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;
  final double iconSize;
  final Color bg;
  final Color fg;
  final bool border;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: .92,
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: border ? Border.all(color: BaraColors.sep) : null,
          ),
          alignment: Alignment.center,
          child: BaraIcon(icon, size: iconSize, color: fg),
        ),
      );
}

/// `.nav`: 52 pt row, 16 pt side padding, leading / centred title / trailing.
class DNav extends StatelessWidget {
  const DNav({super.key, this.leading, this.title, this.trailing});
  final Widget? leading;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: BaraGeo.navH,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            leading ?? const SizedBox(width: 44),
            Expanded(
              child: title == null
                  ? const SizedBox()
                  : Semantics(header: true, child: Text(title!, textAlign: TextAlign.center, style: BaraText.navTitle, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ),
            trailing ?? const SizedBox(width: 44),
          ]),
        ),
      );
}

/// Segmented control whose segments are separate screens: the thumb slides,
/// then the screen swaps.
class NavSeg extends StatefulWidget {
  const NavSeg({super.key, required this.options, required this.routes, required this.index});
  final List<String> options;
  final List<String> routes;
  final int index;

  @override
  State<NavSeg> createState() => _NavSegState();
}

class _NavSegState extends State<NavSeg> {
  late int _i = widget.index;

  void _pick(int i) {
    if (i == _i) return;
    setState(() => _i = i);
    if (BaraMotion.reduced(context)) {
      Nav.go(context, widget.routes[i]);
      return;
    }
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) Nav.go(context, widget.routes[i]);
    });
  }

  @override
  Widget build(BuildContext context) => BaraSeg(options: widget.options, index: _i, onChanged: _pick);
}

/// Large-title header shared by the Bara tab (D35, D37): title, Customize
/// pill and the Friends / Wardrobe segment.
class CollectionHeader extends StatelessWidget {
  const CollectionHeader({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: BaraGeo.safeTop),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(
            height: 52,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Semantics(header: true, child: const Text('Bara', style: BaraText.lt)),
              DBtn(
                label: 'Customize',
                icon: 'edit',
                iconSize: 16,
                height: 36,
                radius: 12,
                fontSize: 15,
                hPad: 16,
                expand: false,
                hitPad: 4,
                bg: BaraColors.peach,
                fg: BaraColors.espresso,
                onTap: () => Nav.push(context, 'D38'),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Semantics(
            label: 'Collection',
            child: NavSeg(options: const ['Friends', 'Wardrobe'], routes: const ['D35', 'D37'], index: index),
          ),
        ),
      ]);
}

/// Smaller radio chip (`.chip` at 32 pt, 14 px).
class DChip extends StatelessWidget {
  const DChip(this.label, {super.key, required this.on, required this.onTap});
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
          child: Padding(
            // Keeps the hit area at 44 pt while the chip draws at 32.
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? BaraColors.espresso : BaraColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: on ? BaraColors.espresso : BaraColors.sep, width: 1.5),
              ),
              child: Text(label, style: BaraText.subb.copyWith(fontSize: 14, height: 18 / 14, color: on ? BaraColors.vanilla : BaraColors.text)),
            ),
          ),
        ),
      );
}

/// Bara cropped inside a rounded well, offset like the canvas avatars.
class BaraWell extends StatelessWidget {
  const BaraWell({
    super.key,
    required this.size,
    required this.artSize,
    this.dx = -4,
    this.dy = -2,
    this.pose = BaraPose.idle,
    this.tone = BaraTone.caramel,
    this.outfit = BaraOutfit.none,
    this.bg = BaraColors.peachSoft,
    this.radius = 12,
    this.border,
  });

  final double size;
  final double artSize;
  final double dx;
  final double dy;
  final BaraPose pose;
  final BaraTone tone;
  final BaraOutfit outfit;
  final Color bg;
  final double radius;
  final Border? border;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius), border: border),
        child: ExcludeSemantics(
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            Positioned(left: dx, top: dy, child: BaraArt(pose: pose, tone: tone, outfit: outfit, size: artSize)),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- motion --

/// One-shot 0→1 driver for keyframe animations the core Enter kinds don't
/// cover (postcard drop, stamp, path draw, burst). Rests at 1 under Reduce
/// Motion. The builder receives the raw linear progress.
class OneShot extends StatefulWidget {
  const OneShot({super.key, required this.duration, this.delay = Duration.zero, required this.builder, this.child});
  final Duration duration;
  final Duration delay;
  final Widget Function(BuildContext context, double t, Widget? child) builder;
  final Widget? child;

  @override
  State<OneShot> createState() => _OneShotState();
}

class _OneShotState extends State<OneShot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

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
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AnimatedBuilder(animation: _c, child: widget.child, builder: (c, child) => widget.builder(c, _c.value, child));
}

/// Two-segment keyframe helper: CSS applies the timing function per segment.
double seg2(double v, double split, double a, double b, double c) {
  final e = BaraMotion.easeOut;
  if (v < split) return a + (b - a) * e.transform(v / split);
  return b + (c - b) * e.transform((v - split) / (1 - split));
}

/// Eight confetti dots flying out from the centre (`.burst`).
class Burst extends StatelessWidget {
  const Burst({super.key});

  static const _colors = [Color(0xFFE3A25F), BaraColors.sage, BaraColors.peach, BaraColors.caramel];

  @override
  Widget build(BuildContext context) {
    if (BaraMotion.reduced(context)) return const SizedBox.shrink();
    return Stack(clipBehavior: Clip.none, children: [
      for (var i = 0; i < 8; i++)
        Positioned(
          left: -2.5,
          top: -2.5,
          child: OneShot(
            duration: const Duration(milliseconds: 520),
            delay: Duration(milliseconds: i.isEven ? 120 : 180),
            builder: (context, v, child) {
              final t = BaraMotion.easeOut.transform(v);
              return Opacity(
                opacity: (1 - t).clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: i * math.pi / 4,
                  child: Transform.translate(
                    offset: Offset(0, -26 * t),
                    child: Transform.scale(scale: 1 - .6 * t, child: child),
                  ),
                ),
              );
            },
            child: Container(width: 5, height: 5, decoration: BoxDecoration(color: _colors[i % 4], borderRadius: BorderRadius.circular(3))),
          ),
        ),
    ]);
  }
}

/// Dashed circular outline (CSS `border: 2px dashed`).
class DashedCirclePainter extends CustomPainter {
  DashedCirclePainter({required this.color, this.width = 2, this.dash = 6, this.gap = 4});
  final Color color;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (math.min(size.width, size.height) - width) / 2;
    final c = size.center(Offset.zero);
    final circ = 2 * math.pi * r;
    final n = (circ / (dash + gap)).floor();
    final step = 2 * math.pi / n;
    final sweep = step * dash / (dash + gap);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), i * step, sweep, false, p);
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter old) => old.color != color;
}

// ---------------------------------------------------------------- sheets --

/// Sheet explaining how a locked item is earned.
Future<void> showLockedSheet(BuildContext context, {required String title, required String body, bool premium = false}) {
  return showBaraSheet<void>(
    context,
    builder: (c) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconWell(premium ? 'crown' : 'lock', size: 40, iconSize: 20, framed: true),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: BaraText.t3)),
        ]),
        const SizedBox(height: 10),
        Text(body, style: BaraText.call.copyWith(color: BaraColors.text2)),
        const SizedBox(height: 20),
        if (premium) ...[
          BaraButton('See Premium', onTap: () {
            Navigator.of(c).pop();
            Nav.push(context, 'E46');
          }),
          const SizedBox(height: 8),
        ],
        BaraButton(premium ? 'Not now' : 'OK', kind: premium ? BtnKind.text : BtnKind.secondary, onTap: () => Navigator.of(c).pop()),
      ]),
    ),
  );
}
