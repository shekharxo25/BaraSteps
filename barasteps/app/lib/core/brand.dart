import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'tokens.dart';

/// The BaraSteps logo (Side-eye). Artwork lives in `assets/brand/`, copied from the
/// logo kit by `brand/logo/tools/integrate_app.py`; don't hand-edit those SVGs.
///
/// Use the logo only where the brand itself speaks: launch, welcome, about.
/// Everywhere else Bara appears as the illustrated character (`BaraArt`).
abstract final class BaraBrand {
  static const appIcon = 'assets/brand/app_icon.svg';
  static const mark = 'assets/brand/mark.svg';
  static const markSmall = 'assets/brand/mark_small.svg';
  static const markOnDark = 'assets/brand/mark_on_dark.svg';
  static const glyph = 'assets/brand/glyph.svg';
  static const glyphSleeping = 'assets/brand/glyph_sleeping.svg';
  static const wordmark = 'assets/brand/wordmark.svg';

  /// Wordmark artwork is 921.5 × 210 (cap height 136 of it).
  static const wordmarkAspect = 921.5 / 210;

  /// The full drawing loses its brow and smile below this size; use the small cut.
  static const smallCutMax = 48.0;
}

/// The app icon as it appears on the home screen: Vanilla tile, Bara in Caramel,
/// continuous-corner mask (iOS uses ~22.4 % of the side).
class BaraAppIcon extends StatelessWidget {
  const BaraAppIcon({super.key, this.size = 60, this.shadow = false, this.semanticLabel});
  final double size;
  final bool shadow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: BaraColors.vanilla,
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(size * .224)),
        shadows: shadow
            ? const [
                BoxShadow(color: Color(0x0D29231F), offset: Offset(0, 1), blurRadius: 2),
                BoxShadow(color: Color(0x248B492A), offset: Offset(0, 10), blurRadius: 30),
              ]
            : null,
      ),
      child: SvgPicture.asset(BaraBrand.appIcon, width: size, height: size, fit: BoxFit.cover),
    );
    return semanticLabel == null ? ExcludeSemantics(child: icon) : Semantics(image: true, label: semanticLabel, child: icon);
  }
}

/// Bara's head on its own, in colour. Picks the small cut at 48 px and below, and the
/// filled-eye version on dark backgrounds so the pupil never reads inverted.
class BaraMark extends StatelessWidget {
  const BaraMark({super.key, this.size = 64, this.onDark = false, this.semanticLabel});
  final double size;
  final bool onDark;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final asset = onDark ? BaraBrand.markOnDark : (size <= BaraBrand.smallCutMax ? BaraBrand.markSmall : BaraBrand.mark);
    final art = SvgPicture.asset(asset, width: size, height: size);
    return semanticLabel == null ? ExcludeSemantics(child: art) : Semantics(image: true, label: semanticLabel, child: art);
  }
}

/// One-colour small cut, for places the system or the design tints (Lock Screen widgets).
/// The eye stays a cut-out, as iOS renders template images.
class BaraGlyph extends StatelessWidget {
  const BaraGlyph({super.key, this.size = 24, this.color = BaraColors.text, this.sleeping = false});
  final double size;
  final Color color;
  final bool sleeping;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SvgPicture.asset(
          sleeping ? BaraBrand.glyphSleeping : BaraBrand.glyph,
          width: size,
          height: size,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      );
}

/// The custom BaraSteps wordmark (never retype it in a font). [height] is the artwork
/// height; the capitals are 65 % of it.
class BaraWordmark extends StatelessWidget {
  const BaraWordmark({super.key, this.height = 32, this.color = BaraColors.text, this.semanticLabel = 'BaraSteps', this.header = false});
  final double height;
  final Color color;
  final String? semanticLabel;

  /// Announce it as a heading (where the wordmark is the screen's title).
  final bool header;

  @override
  Widget build(BuildContext context) {
    final art = SvgPicture.asset(
      BaraBrand.wordmark,
      height: height,
      width: height * BaraBrand.wordmarkAspect,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
    return semanticLabel == null ? ExcludeSemantics(child: art) : Semantics(label: semanticLabel, header: header, excludeSemantics: true, child: art);
  }
}
