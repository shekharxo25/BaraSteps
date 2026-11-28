import 'package:flutter/material.dart';

import '../../core/core.dart';

/// Widgets shared by the onboarding screens (A01–A10).

/// The email shown in onboarding. The demo state starts with the profile
/// address; the canvas copy uses maya.walks@example.com until the user
/// types their own on 05.
String onbEmail(AppState s) => s.email == 'maya@example.com' ? 'maya.walks@example.com' : s.email;

/// `.nav` with a back button, the setup progress line (`.obar`) and a
/// 44 pt spacer, as on screens 04–10.
class OnbNav extends StatelessWidget {
  const OnbNav({super.key, required this.step, required this.back});

  /// Setup step, 1 to [steps]. Notifications are no longer a setup step:
  /// they are asked after the first goal day, when a reminder clearly helps.
  final int step;

  /// Where Back goes when there is nothing to pop.
  final String back;

  static const steps = 6;
  static const _fill = [1 / 6, 2 / 6, 3 / 6, 4 / 6, 5 / 6, 1.0];

  @override
  Widget build(BuildContext context) {
    final to = _fill[step - 1];
    final from = step > 1 ? _fill[step - 2] : 0.0;
    final reduced = BaraMotion.reduced(context);
    return SizedBox(
      height: BaraGeo.navH,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          IconBtnPlain(icon: 'back', label: 'Back', onTap: () => Nav.back(context, fallback: back)),
          const SizedBox(width: 16),
          Expanded(
            child: Semantics(
              label: 'Setup step $step of $steps',
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduced ? to : from, end: to),
                duration: reduced ? Duration.zero : const Duration(milliseconds: 300),
                curve: BaraMotion.easeOut,
                builder: (context, v, _) => Container(
                  height: 4,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: BaraColors.track, borderRadius: BorderRadius.circular(2)),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: v,
                    heightFactor: 1,
                    child: Container(decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(2))),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const SizedBox(width: 44),
        ]),
      ),
    );
  }
}

enum FieldTone { idle, focus, error, ok }

/// `.field` box: 56 pt, radius 14, 1.5 pt border that follows [tone].
class FieldBox extends StatelessWidget {
  const FieldBox({super.key, required this.children, this.tone = FieldTone.focus});
  final List<Widget> children;
  final FieldTone tone;

  @override
  Widget build(BuildContext context) {
    final border = switch (tone) {
      FieldTone.idle => BaraColors.sep,
      FieldTone.focus => BaraColors.espresso,
      FieldTone.error => BaraColors.error,
      FieldTone.ok => BaraColors.sageStrong,
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: tone == FieldTone.error ? const Color(0xFFFFF8F5) : BaraColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 10), children[i]],
      ]),
    );
  }
}

/// Text style for the `.field` input (400 17/22).
const onbFieldStyle = TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w400, fontSize: 17, height: 22 / 17, color: BaraColors.text);

/// Bare input decoration: no Material chrome, placeholder in text3.
InputDecoration onbDecoration(String hint) => InputDecoration.collapsed(
      hintText: hint,
      hintStyle: onbFieldStyle.copyWith(color: BaraColors.text3),
    );

/// Hides the Material length counter.
Widget? onbNoCounter(BuildContext context, {required int currentLength, required bool isFocused, required int? maxLength}) => null;

/// A full-width `.btn` with custom colours (Sign in with Apple, the Mail
/// code button).
class OnbButton extends StatelessWidget {
  const OnbButton({
    super.key,
    required this.label,
    required this.onTap,
    this.bg = BaraColors.espresso,
    this.fg = BaraColors.vanilla,
    this.icon,
    this.iconSize = 20,
    this.height = 54,
    this.radius = 16,
    this.fontSize = 17,
  });

  final String label;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;
  final String? icon;
  final double iconSize;
  final double height;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius)),
          alignment: Alignment.center,
          child: ExcludeSemantics(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[BaraIcon(icon!, size: iconSize, color: fg), const SizedBox(width: 8)],
              Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: BaraText.button.copyWith(color: fg, fontSize: fontSize))),
            ]),
          ),
        ),
      );
}

/// The onboarding page body: status-bar spacer, then [children] in a
/// column, with an optional docked bottom area. Tapping empty space
/// dismisses the keyboard.
class OnbPage extends StatelessWidget {
  const OnbPage({super.key, required this.children, this.bottom, this.overlays = const []});
  final List<Widget> children;

  /// Docked to the bottom edge (usually a [BottomCta]).
  final Widget? bottom;

  /// Extra [Positioned] layers, such as a CTA docked above the keyboard.
  final List<Widget> overlays;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(children: [
          // Scrolls, with room below for the docked CTA, so large text never
          // slides under the buttons.
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottom == null ? 34 : 170),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SizedBox(height: BaraGeo.safeTop),
                ...children,
              ]),
            ),
          ),
          if (bottom != null) Positioned(left: 0, right: 0, bottom: 0, child: bottom!),
          ...overlays,
        ]),
      );
}
