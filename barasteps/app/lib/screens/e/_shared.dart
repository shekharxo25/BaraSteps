import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// Shared pieces for group E (Challenges, Premium and profile).

/// Rounded display style. Heavy (800) only at display sizes; small text
/// stays at 700 so it doesn't clot.
TextStyle eRound(double size, {FontWeight? weight, double? height, Color color = BaraColors.text}) =>
    TextStyle(fontFamily: 'Nunito', fontWeight: weight ?? (size >= 20 ? FontWeight.w800 : FontWeight.w700), fontSize: size, height: height == null ? null : height / size, color: color, fontFeatures: BaraText.tab);

/// `font:<w> <size>px/<lh>px var(--ft)` style helper.
TextStyle eText(double size, {FontWeight weight = FontWeight.w400, double? height, Color color = BaraColors.text}) =>
    TextStyle(fontFamily: 'Inter', fontWeight: weight, fontSize: size, height: height == null ? null : height / size, color: color);

/// `.iconbtn` with custom fill (used on dark heroes: translucent vanilla, no border).
class GhostIconBtn extends StatelessWidget {
  const GhostIconBtn({super.key, required this.icon, required this.label, required this.onTap, this.bg = const Color(0x29FFF5E9), this.fg = BaraColors.vanilla, this.iconSize = 22});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;
  final double iconSize;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: .92,
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
          alignment: Alignment.center,
          child: BaraIcon(icon, size: iconSize, color: fg),
        ),
      );
}

/// Standard light `.iconbtn` with a configurable icon size.
class EIconBtn extends StatelessWidget {
  const EIconBtn({super.key, required this.icon, required this.label, required this.onTap, this.iconSize = 22});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) => PressScale(
        scale: .92,
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xEBFFFCF7), border: Border.all(color: BaraColors.sep)),
          alignment: Alignment.center,
          child: BaraIcon(icon, size: iconSize, color: BaraColors.text),
        ),
      );
}

/// 16 pt chevron in text3, as used at the end of list rows.
class EChevron extends StatelessWidget {
  const EChevron({super.key, this.color = BaraColors.text3});
  final Color color;
  @override
  Widget build(BuildContext context) => BaraIcon('next', size: 16, color: color);
}

/// A 52 pt rounded square holding a cropped Bara (reward thumbnails, friend avatars).
class BaraThumb extends StatelessWidget {
  const BaraThumb({super.key, required this.size, required this.radius, required this.baraSize, required this.offset, this.pose = BaraPose.idle, this.tone = BaraTone.caramel, this.outfit = BaraOutfit.none, this.bg = BaraColors.peachSoft, this.border});
  final double size;
  final double radius;
  final double baraSize;
  final Offset offset;
  final BaraPose pose;
  final BaraTone tone;
  final BaraOutfit outfit;
  final Color bg;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius), border: border),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: offset.dx, top: offset.dy, child: BaraArt(pose: pose, tone: tone, outfit: outfit, size: baraSize, still: true)),
        ]),
      );
}

/// `.row` with a title (+ optional caption) and a toggle on the right.
class EToggleRow extends StatelessWidget {
  const EToggleRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.minHeight = 52});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double minHeight;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Container(
            constraints: BoxConstraints(minHeight: minHeight),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(title, style: BaraText.sub),
                    if (subtitle != null) Text(subtitle!, style: BaraText.cap.copyWith(color: BaraColors.text2)),
                  ]),
                ),
              ),
              const SizedBox(width: 12),
              BaraToggle(value: value, onChanged: onChanged, label: title),
            ]),
          ),
        ),
      );
}

/// `.sec` label with the margins the E screens use (`margin:0 4px 6px`).
class ESec extends StatelessWidget {
  const ESec(this.text, {super.key, this.top = 0, this.color});
  final String text;
  final double top;
  final Color? color;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(4, top, 4, 6),
        child: Semantics(header: true, child: Text(text, style: color == null ? BaraText.sec : BaraText.sec.copyWith(color: color))),
      );
}

/// Dashed rounded rectangle (future days on the challenge bar chart).
class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter({this.color = const Color(0x4029231F), this.radius = 6, this.width = 1.5, this.dash = 4, this.gap = 3});
  final Color color;
  final double radius;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(width / 2);
    final path = Path()..addRRect(r);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), p);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) => false;
}

/// Six-dot cheer burst (`.burst`): dots fly out radially and fade, 520 ms.
class CheerBurst extends StatelessWidget {
  const CheerBurst({super.key, required this.center});
  final Offset center;

  @override
  Widget build(BuildContext context) {
    if (BaraMotion.reduced(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: BaraMotion.easeOut,
        builder: (context, t, _) => Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 6; i++)
            Positioned(
              left: center.dx - 2.5,
              top: center.dy - 2.5,
              child: Opacity(
                opacity: (1 - t).clamp(0, 1),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationZ(i * math.pi / 3)
                    ..translateByDouble(0, -26 * t, 0, 1)
                    ..scaleByDouble(1 - .6 * t, 1 - .6 * t, 1, 1),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(color: i.isEven ? BaraColors.caramel : BaraColors.sage, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Terms of Use and Privacy Policy are web pages that open in Safari in the
/// store build. The preview says so instead of leaving the app.
void showLegalDoc(BuildContext context, String doc, {double bottom = 110}) =>
    showBaraToast(context, '$doc opens in Safari', icon: 'info', bottom: bottom);

/// The preview's invite link for a challenge.
String inviteUrl(String slug) => 'https://barasteps.app/i/$slug';

/// Confirmation sheet used for leave / sign out / delete. Returns true on confirm.
Future<bool> showEConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  String cancel = 'Cancel',
  bool destructive = false,
}) async {
  final r = await showBaraSheet<bool>(
    context,
    builder: (c) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: BaraText.t2),
        const SizedBox(height: 6),
        Text(body, style: BaraText.sub.copyWith(color: BaraColors.text2)),
        const SizedBox(height: 20),
        destructive
            ? PressScale(
                onTap: () => Navigator.of(c).pop(true),
                semanticLabel: confirm,
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(color: BaraColors.error, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: Text(confirm, style: BaraText.button.copyWith(color: BaraColors.vanilla)),
                ),
              )
            : BaraButton(confirm, onTap: () => Navigator.of(c).pop(true)),
        const SizedBox(height: 8),
        BaraButton(cancel, kind: BtnKind.outline, onTap: () => Navigator.of(c).pop(false)),
      ]),
    ),
  );
  return r ?? false;
}
