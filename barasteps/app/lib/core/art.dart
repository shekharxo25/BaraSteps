import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'icon_data.dart';
import 'motion.dart';
import 'tokens.dart';

String _hex(Color c) {
  final v = c.toARGB32() & 0xFFFFFF;
  return '#${v.toRadixString(16).padLeft(6, '0')}';
}

/// Line icon from the canvas Icon component (24 × 24 grid, round caps).
class BaraIcon extends StatelessWidget {
  const BaraIcon(this.name, {super.key, this.size = 24, this.color, this.weight = 1.8, this.semanticLabel});

  final String name;
  final double size;
  final Color? color;
  final double weight;
  final String? semanticLabel;

  static final Map<String, String> _cache = {};

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? BaraColors.text;
    final def = kIcons[name] ?? kIcons['steps']!;
    final sw = name == 'more' ? 3.0 : weight;
    final key = '$name|${c.toARGB32()}|$sw';
    final svg = _cache.putIfAbsent(key, () {
      final paint = def.filled
          ? 'fill="${_hex(c)}" stroke="none"'
          : 'fill="none" stroke="${_hex(c)}" stroke-width="$sw" stroke-linecap="round" stroke-linejoin="round"';
      final op = c.a < 1 ? ' opacity="${c.a.toStringAsFixed(3)}"' : '';
      return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><g $paint$op>${def.paths.map((p) => '<path d="$p"/>').join()}</g></svg>';
    });
    final pic = SvgPicture.string(svg, width: size, height: size);
    if (semanticLabel == null) return ExcludeSemantics(child: pic);
    return Semantics(label: semanticLabel, image: true, child: pic);
  }
}

/// The 12 Bara states from the Character board.
enum BaraPose { idle, sleeping, waking, walking, running, stretching, celebrating, thinking, exploring, resting, encouraging, goal }

enum BaraTone { caramel, mocha, oat, honey, locked }

enum BaraOutfit { none, scarf, beanie, sunhat, backpack }

/// Bara, rendered from the canvas artwork. At 100 pt and up Bara is "live":
/// breathing at rest, bobbing on walks, hopping when celebrating. Smaller
/// sizes and Reduce Motion hold a still pose.
class BaraArt extends StatelessWidget {
  const BaraArt({
    super.key,
    this.pose = BaraPose.idle,
    this.tone = BaraTone.caramel,
    this.outfit = BaraOutfit.none,
    this.size = 240,
    this.still = false,
    this.semanticLabel,
  });

  final BaraPose pose;
  final BaraTone tone;
  final BaraOutfit outfit;
  final double size;
  final bool still;
  final String? semanticLabel;

  String get _asset => tone == BaraTone.locked
      ? 'assets/bara/bara_idle_locked_none.svg'
      : 'assets/bara/bara_${pose.name}_${tone.name}_${outfit.name}.svg';

  String get _label => semanticLabel ?? switch (pose) {
        BaraPose.sleeping => 'Bara, sleeping',
        BaraPose.walking || BaraPose.exploring => 'Bara, walking',
        BaraPose.running => 'Bara, running',
        BaraPose.celebrating || BaraPose.goal => 'Bara, celebrating',
        BaraPose.thinking => 'Bara, thinking',
        BaraPose.resting => 'Bara, resting',
        _ => 'Bara the capybara',
      };

  @override
  Widget build(BuildContext context) {
    Widget art = SvgPicture.asset(_asset, width: size, height: size, fit: BoxFit.contain);
    final live = size >= 100 && !still && tone != BaraTone.locked && !BaraMotion.reduced(context);
    if (live) {
      art = switch (pose) {
        BaraPose.walking || BaraPose.exploring => _bob(art, const Duration(milliseconds: 560), 3),
        BaraPose.running => _bob(art, const Duration(milliseconds: 340), 6),
        BaraPose.celebrating => _hop(art),
        BaraPose.sleeping || BaraPose.resting => _breathe(art, const Duration(milliseconds: 6000)),
        _ => _breathe(art, const Duration(milliseconds: 4200)),
      };
    }
    return Semantics(label: _label, image: true, child: SizedBox(width: size, height: size, child: art));
  }

  Widget _breathe(Widget art, Duration period) => LoopBuilder(
        period: period,
        child: art,
        builder: (context, t, child) {
          final w = (1 - math.cos(t * 2 * math.pi)) / 2; // 0→1→0
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(1 + .012 * w, 1 + .024 * w, 1),
            child: child,
          );
        },
      );

  Widget _bob(Widget art, Duration period, double px) => LoopBuilder(
        period: period,
        child: art,
        builder: (context, t, child) {
          final w = (1 - math.cos(t * 2 * math.pi)) / 2;
          return Transform.translate(offset: Offset(0, -px * w * size / 200), child: child);
        },
      );

  Widget _hop(Widget art) => LoopBuilder(
        period: const Duration(milliseconds: 2800),
        child: art,
        builder: (context, t, child) {
          double y = 0, sx = 1, sy = 1;
          if (t < .06) {
            final k = t / .06;
            y = 2 * k; sx = 1 + .04 * k; sy = 1 - .06 * k;
          } else if (t < .16) {
            final k = (t - .06) / .1;
            y = 2 - 18 * k; sx = 1.04 - .07 * k; sy = .94 + .1 * k;
          } else if (t < .26) {
            final k = (t - .16) / .1;
            y = -16 + 16 * k; sx = .97 + .08 * k; sy = 1.04 - .09 * k;
          } else if (t < .30) {
            final k = (t - .26) / .04;
            y = -8 * k; sx = 1.05 - .06 * k; sy = .95 + .07 * k;
          } else if (t < .38) {
            final k = (t - .30) / .08;
            y = -8 + 8 * k; sx = .99 + .03 * k; sy = 1.02 - .04 * k;
          } else if (t < .44) {
            final k = (t - .38) / .06;
            sx = 1.02 - .02 * k; sy = .98 + .02 * k;
          }
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.translationValues(0, y * size / 200, 0)..multiply(Matrix4.diagonal3Values(sx, sy, 1)),
            child: child,
          );
        },
      );
}

/// Loads Bara's default-look poses and every scene into the SVG cache so
/// pose swaps never flash empty while an asset is fetched.
Future<void> precacheBaraArt() async {
  final paths = [
    for (final p in BaraPose.values) 'assets/bara/bara_${p.name}_caramel_none.svg',
    'assets/bara/bara_idle_locked_none.svg',
    for (final e in SceneEnv.values) 'assets/scenes/${e.name}.svg',
  ];
  await Future.wait(paths.map((path) {
    final loader = SvgAssetLoader(path);
    return svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
  }));
}

enum SceneEnv { meadow, hotspring, bamboo, lake, orchard }

/// Environment scene, anchored to the bottom and cropped like
/// `preserveAspectRatio="xMidYMax slice"`.
class SceneArt extends StatelessWidget {
  const SceneArt({super.key, this.env = SceneEnv.meadow, this.width, this.height});
  final SceneEnv env;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRect(
          child: SvgPicture.asset(
            'assets/scenes/${env.name}.svg',
            width: width,
            height: height,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
      );
}
