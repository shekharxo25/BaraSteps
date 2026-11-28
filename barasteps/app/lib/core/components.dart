import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'art.dart';
import 'motion.dart';
import 'tokens.dart';

// ---------------------------------------------------------------- buttons --

enum BtnKind { primary, secondary, outline, text, disabled }

/// `.btn` family: 54 pt, radius 16, full width unless [small].
class BaraButton extends StatelessWidget {
  const BaraButton(this.label, {super.key, this.onTap, this.kind = BtnKind.primary, this.icon, this.small = false, this.expand = true, this.semanticLabel});

  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final String? icon;
  final bool small;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final k = onTap == null && kind != BtnKind.text ? BtnKind.disabled : kind;
    final (Color bg, Color fg, Border? border) = switch (k) {
      BtnKind.primary => (BaraColors.espresso, BaraColors.vanilla, null),
      BtnKind.secondary => (BaraColors.peach, BaraColors.espresso, null),
      BtnKind.outline => (const Color(0x00000000), BaraColors.espresso, Border.all(color: const Color(0x3329231F), width: 1.5)),
      BtnKind.text => (const Color(0x00000000), BaraColors.caramelInk, null),
      BtnKind.disabled => (BaraColors.disabledBg, BaraColors.disabledText, null),
    };
    final h = small ? 40.0 : (k == BtnKind.text ? 44.0 : 54.0);
    final style = BaraText.button.copyWith(color: fg, fontSize: small ? 15 : 17);
    final content = Row(
      mainAxisSize: expand && !small ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[BaraIcon(icon!, size: small ? 18 : 20, color: fg, weight: 2), const SizedBox(width: 8)],
        Flexible(
          child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    final visual = Container(
      height: h,
      width: expand && !small ? double.infinity : null,
      padding: EdgeInsets.symmetric(horizontal: small ? 16 : 20),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(small ? 12 : 16), border: border),
      alignment: Alignment.center,
      child: ExcludeSemantics(child: content),
    );
    return PressScale(
      onTap: k == BtnKind.disabled ? null : onTap,
      semanticLabel: semanticLabel ?? label,
      // Small buttons look 40 pt tall but take touches across a full 44 pt.
      child: small ? Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: visual) : visual,
    );
  }
}

/// 44 pt round icon button (`.iconbtn`). Defaults to a back chevron.
class IconBtn extends StatelessWidget {
  const IconBtn({super.key, this.icon = 'back', required this.label, this.onTap, this.size = 22, this.dark = false});
  final String icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final bool dark;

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
        color: dark ? const Color(0x33FFFFFF) : const Color(0xEBFFFCF7),
        border: Border.all(color: dark ? const Color(0x33FFFFFF) : BaraColors.sep),
      ),
      alignment: Alignment.center,
      child: BaraIcon(icon, size: size, color: dark ? BaraColors.vanilla : BaraColors.text),
    ),
  );
}

// --------------------------------------------------------------- surfaces --

/// `.card`: surface, radius 20, soft shadow.
class BaraCard extends StatelessWidget {
  const BaraCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.radius = 20, this.color = BaraColors.surface, this.semanticLabel});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius), boxShadow: BaraShadows.sh1),
      child: child,
    );
    return onTap == null ? box : PressScale(onTap: onTap, semanticLabel: semanticLabel, child: box);
  }
}

/// `.tile`: surface, radius 16, hairline border.
class BaraTile extends StatelessWidget {
  const BaraTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color = BaraColors.surface,
    this.borderColor = BaraColors.sep,
    this.radius = 16,
    this.semanticLabel,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
    return onTap == null ? box : PressScale(onTap: onTap, semanticLabel: semanticLabel, child: box);
  }
}

/// `.group` with `.row` children separated by hairlines.
class BaraGroup extends StatelessWidget {
  const BaraGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.circular(16), boxShadow: BaraShadows.sh1),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const Hair(), children[i]],
      ],
    ),
  );
}

/// `.row`: 52 pt min height, 16 pt side padding. Tints on press when tappable.
class BaraRow extends StatefulWidget {
  const BaraRow({super.key, this.leading, required this.title, this.subtitle, this.trailing, this.onTap, this.minHeight = 52, this.titleStyle, this.semanticLabel, this.chevron = false});
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double minHeight;
  final TextStyle? titleStyle;
  final String? semanticLabel;
  final bool chevron;

  @override
  State<BaraRow> createState() => _BaraRowState();
}

class _BaraRowState extends State<BaraRow> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final row = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: BaraMotion.easeOut,
      color: _down ? const Color(0x0D29231F) : const Color(0x00000000),
      constraints: BoxConstraints(minHeight: widget.minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          if (widget.leading != null) ...[widget.leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.title, style: widget.titleStyle ?? BaraText.sub),
                if (widget.subtitle != null) Text(widget.subtitle!, style: BaraText.cap.copyWith(color: BaraColors.text2)),
              ],
            ),
          ),
          // Pass `trailing: Flexible(...)` for long values (like an email) so
          // they give way to the title at large text sizes.
          if (widget.trailing != null) ...[const SizedBox(width: 12), widget.trailing!],
          if (widget.chevron) ...[const SizedBox(width: 8), const BaraIcon('next', size: 16, color: BaraColors.text3, weight: 2.2)],
        ],
      ),
    );
    if (widget.onTap == null) return row;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onTap: widget.onTap,
          child: row,
        ),
      ),
    );
  }
}

/// Leading icon for rows and tiles: a line icon in the secondary text colour,
/// centred in a fixed-width box so every label in a list starts on one line.
/// [framed] puts it in a neutral well, for slots that sit beside Bara
/// thumbnails and need the same footprint.
class IconWell extends StatelessWidget {
  const IconWell(this.icon, {super.key, this.size = 24, this.iconSize = 18, this.color = BaraColors.text2, this.framed = false});
  final String icon;
  final double size;
  final double iconSize;
  final Color color;
  final bool framed;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: framed ? BoxDecoration(color: BaraColors.track, borderRadius: BorderRadius.circular(12)) : null,
    alignment: Alignment.center,
    child: BaraIcon(icon, size: iconSize, color: color),
  );
}

class Hair extends StatelessWidget {
  const Hair({super.key});
  @override
  Widget build(BuildContext context) => Container(height: 1, color: BaraColors.sep);
}

// ----------------------------------------------------- chips, tags, toggles --

/// `.chip`; espresso when [on].
class BaraChip extends StatelessWidget {
  const BaraChip(this.label, {super.key, this.on = false, this.onTap, this.icon});
  final String label;
  final bool on;
  final VoidCallback? onTap;
  final String? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    child: PressScale(
      onTap: onTap,
      semanticLabel: label,
      // 36 pt chip, 44 pt touch area.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: BaraMotion.easeOut,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: on ? BaraColors.espresso : BaraColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? BaraColors.espresso : BaraColors.sep, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[BaraIcon(icon!, size: 16, color: on ? BaraColors.vanilla : BaraColors.text), const SizedBox(width: 6)],
              Text(
                label,
                style: BaraText.subb.copyWith(color: on ? BaraColors.vanilla : BaraColors.text, height: 18 / 15),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// `.tag`: 22 pt label pill.
class BaraTag extends StatelessWidget {
  const BaraTag(this.label, {super.key, this.icon, this.bg = BaraColors.bg2, this.fg = BaraColors.cocoa});
  final String label;
  final String? icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    height: 22,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[BaraIcon(icon!, size: 13, color: fg), const SizedBox(width: 4)],
        Text(
          label,
          style: BaraText.cap.copyWith(fontWeight: FontWeight.w600, color: fg),
        ),
      ],
    ),
  );
}

/// iOS-style switch (`.toggle`), 51 × 31.
class BaraToggle extends StatelessWidget {
  const BaraToggle({super.key, required this.value, required this.onChanged, required this.label});
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    label: label,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        // The switch is 31 pt tall; the touch area is 44 pt.
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: BaraMotion.easeOut,
            width: 51,
            height: 31,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: value ? BaraColors.sageStrong : const Color(0x2929231F), borderRadius: BorderRadius.circular(16)),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 280),
              curve: BaraMotion.drawer,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 27,
                height: 27,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x26000000), offset: Offset(0, 2), blurRadius: 4)],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Segmented control with a sliding, interruptible thumb (`.seg`).
class BaraSeg extends StatelessWidget {
  const BaraSeg({super.key, required this.options, required this.index, required this.onChanged});
  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: const Color(0x0F29231F), borderRadius: BorderRadius.circular(12)),
    child: LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth / options.length;
        // 36 pt segments inside 4 pt padding: a 44 pt touch area.
        return SizedBox(
          height: 36,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: BaraMotion.drawer,
                left: w * index,
                top: 0,
                width: w,
                height: 36,
                child: Container(
                  decoration: BoxDecoration(
                    color: BaraColors.elevated,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [BoxShadow(color: Color(0x1F29231F), offset: Offset(0, 1), blurRadius: 3)],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < options.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onChanged(i),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                curve: BaraMotion.easeOut,
                                style: BaraText.subb.copyWith(fontSize: 14, height: 18 / 14, color: i == index ? BaraColors.text : BaraColors.text2),
                                child: Text(options[i]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

// --------------------------------------------------------------- progress --

/// `.track` + `.fill`: grows from the left on first view, then animates
/// between values.
class Track extends StatelessWidget {
  const Track({
    super.key,
    required this.value,
    this.height = 10,
    this.color = BaraColors.caramel,
    this.trackColor = BaraColors.track,
    this.paw = false,
    this.delay = const Duration(milliseconds: 250),
  });
  final double value;
  final double height;
  final Color color;
  final Color trackColor;
  final bool paw;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        return SizedBox(
          height: paw ? math.max(height, 22) : height,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: height,
                decoration: BoxDecoration(color: trackColor, borderRadius: BorderRadius.circular(height / 2)),
              ),
              _Grow(
                target: v,
                delay: delay,
                builder: (t) => Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      width: w * t,
                      height: height,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
                    ),
                    if (paw)
                      Positioned(
                        left: (w * t - 11).clamp(-2.0, w - 20),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: BaraColors.elevated,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Color(0x2E29231F), offset: Offset(0, 1), blurRadius: 3)],
                          ),
                          alignment: Alignment.center,
                          child: BaraIcon('paw', size: 13, color: color),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Animates from 0 to [target] on first build (after [delay]) and between
/// later targets. Rests on the final value under Reduce Motion.
class _Grow extends StatefulWidget {
  const _Grow({required this.target, required this.builder, this.delay = Duration.zero});
  final double target;
  final Duration delay;
  final Widget Function(double t) builder;

  @override
  State<_Grow> createState() => _GrowState();
}

class _GrowState extends State<_Grow> {
  double _shown = 0;

  /// The first reveal draws itself; later value changes are quick, since
  /// these bars and rings are seen many times a day.
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (BaraMotion.reduced(context)) {
        setState(() => _shown = widget.target);
      } else {
        Future.delayed(widget.delay, () {
          if (mounted) setState(() => _shown = widget.target);
        });
      }
    });
  }

  @override
  void didUpdateWidget(_Grow old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) {
      _shown = widget.target;
      _revealed = true;
    }
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: _shown),
    duration: BaraMotion.reduced(context) ? Duration.zero : Duration(milliseconds: _revealed ? 300 : 700),
    curve: BaraMotion.easeOut,
    builder: (context, t, _) => widget.builder(t),
  );
}

/// Public version of the grow animation for custom bars and charts.
class GrowTo extends StatelessWidget {
  const GrowTo({super.key, required this.value, required this.builder, this.delay = Duration.zero});
  final double value;
  final Duration delay;
  final Widget Function(double t) builder;

  @override
  Widget build(BuildContext context) => _Grow(target: value, delay: delay, builder: builder);
}

/// Progress ring that draws itself (`.m-ring`).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 228,
    this.stroke = 18,
    this.color = BaraColors.caramel,
    this.trackColor = BaraColors.track,
    this.child,
    this.delay = const Duration(milliseconds: 200),
  });
  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color trackColor;
  final Widget? child;
  final Duration delay;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: GrowTo(
      value: value.clamp(0, 1),
      delay: delay,
      builder: (t) => CustomPaint(
        painter: _RingPainter(t, stroke, color, trackColor),
        child: Center(child: child),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t, this.stroke, this.color, this.track);
  final double t;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (math.min(size.width, size.height) - stroke) / 2;
    final c = size.center(Offset.zero);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, p..color = track);
    if (t > 0) canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * t, false, p..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.color != color;
}

/// Odometer number (`Roll`): each digit rolls into place on first view and
/// whenever [value] changes. Screen readers get the plain value.
class Odometer extends StatefulWidget {
  const Odometer(this.value, {super.key, required this.style, this.fast = false, this.delay = Duration.zero});
  final String value;
  final TextStyle style;
  final bool fast;
  final Duration delay;

  @override
  State<Odometer> createState() => _OdometerState();
}

class _OdometerState extends State<Odometer> {
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _armed = true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style.copyWith(fontFeatures: BaraText.tab);
    final reduced = BaraMotion.reduced(context);
    // The digit window follows the user's text size, so large text never
    // clips the rolling digits.
    final h = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 17) * 1.08;
    final dur = Duration(milliseconds: widget.fast ? 380 : 900);
    final chars = widget.value.split('');
    var digitIndex = 0;
    return Semantics(
      label: widget.value,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final ch in chars)
              if (RegExp(r'\d').hasMatch(ch))
                _Digit(
                  digit: (_armed || reduced) ? int.parse(ch) : 0,
                  height: h,
                  style: style,
                  duration: reduced ? Duration.zero : dur + Duration(milliseconds: 40 * digitIndex++),
                )
              else
                SizedBox(
                  height: h,
                  child: Text(ch, style: style.copyWith(height: 1.08)),
                ),
          ],
        ),
      ),
    );
  }
}

class _Digit extends StatelessWidget {
  const _Digit({required this.digit, required this.height, required this.style, required this.duration});
  final int digit;
  final double height;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final s = style.copyWith(height: 1.08);
    // An explicit clip: the roll is a transform, which a Stack's own
    // overflow check doesn't see.
    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Sizes the column to the widest digit; never painted.
            Opacity(opacity: 0, child: Text('0', style: s)),
            TweenAnimationBuilder<double>(
              tween: Tween(end: digit.toDouble()),
              duration: duration,
              curve: BaraMotion.easeOut,
              // Moves by transform, not layout, so rolling never relayouts.
              builder: (context, v, child) => Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Transform.translate(offset: Offset(0, -v * height), child: child),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 10; i++)
                    SizedBox(
                      height: height,
                      child: Center(child: Text('$i', style: s)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Onboarding progress (`.obar`): [count] segments, the first [done] filled.
class OBar extends StatelessWidget {
  const OBar({super.key, required this.done, this.count = 5});
  final int done;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(color: i < done ? BaraColors.espresso : BaraColors.track, borderRadius: BorderRadius.circular(2)),
          ),
        ),
      ],
    ],
  );
}

/// Shimmering skeleton block (`.skel`).
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 10});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => LoopBuilder(
    period: const Duration(milliseconds: 1400),
    reverse: true,
    builder: (context, t, _) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: Color.lerp(const Color(0x0F29231F), const Color(0x1F29231F), t)),
    ),
  );
}

// ----------------------------------------------------- bubbles and avatars --

/// Bara's speech bubble (`.bubble`), pops from its tail.
class Bubble extends StatelessWidget {
  const Bubble(this.text, {super.key, this.delay = const Duration(milliseconds: 250), this.maxWidth = 240});
  final String text;
  final Duration delay;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Enter(
    kind: EnterKind.pop,
    delay: delay,
    alignment: const Alignment(-.8, 1),
    child: Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: BaraColors.elevated, borderRadius: BorderRadius.circular(18), boxShadow: BaraShadows.sh1),
      child: Text(text, style: BaraText.sub.copyWith(fontWeight: FontWeight.w500)),
    ),
  );
}

/// Initial avatar (`.av`).
class Avatar extends StatelessWidget {
  const Avatar(this.initial, {super.key, this.size = 36, this.bg = BaraColors.peach, this.fg = BaraColors.cocoa, this.onTap, this.label});
  final String initial;
  final double size;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final a = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: size * 15 / 36, color: fg, height: 1),
      ),
    );
    if (onTap == null) return a;
    // A tappable avatar takes touches across at least 44 × 44 pt.
    final pad = size < 44 ? (44 - size) / 2 : 0.0;
    return PressScale(
      onTap: onTap,
      semanticLabel: label,
      child: Padding(padding: EdgeInsets.all(pad), child: a),
    );
  }
}

/// Dark toast with an optional action (`.toast`).
class BaraToast extends StatelessWidget {
  const BaraToast(this.text, {super.key, this.icon, this.action, this.onAction});
  final String text;
  final String? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Container(
      padding: EdgeInsets.fromLTRB(14, action == null ? 12 : 2, action == null ? 14 : 6, action == null ? 12 : 2),
      decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(16), boxShadow: BaraShadows.sh2),
      child: Row(
        children: [
          if (icon != null) ...[BaraIcon(icon!, size: 20, color: BaraColors.peach), const SizedBox(width: 10)],
          Expanded(
            child: Text(
              text,
              style: BaraText.sub.copyWith(fontWeight: FontWeight.w500, color: BaraColors.vanilla),
            ),
          ),
          if (action != null)
            PressScale(
              onTap: onAction,
              semanticLabel: action,
              child: Container(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(action!, style: BaraText.subb.copyWith(color: BaraColors.peach)),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Section label (`.sec`).
class SecLabel extends StatelessWidget {
  const SecLabel(this.text, {super.key, this.padding = const EdgeInsets.fromLTRB(4, 0, 4, 6)});
  final String text;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Text(text, style: BaraText.sec),
  );
}
