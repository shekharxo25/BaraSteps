import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Material, MaterialType;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'art.dart';
import 'motion.dart';
import 'tokens.dart';

// ------------------------------------------------------------- navigation --

/// Navigation between design screens. Screen ids are the canvas ids
/// (`'B14'`, `'D33'`…). Tab roots are B11, C21, D31 and D35.
abstract final class Nav {
  /// Push a screen on top of the current one (a link on the canvas).
  static void push(BuildContext context, String id) => context.push('/$id');

  /// Replace the whole stack (tab switches, finishing onboarding).
  static void go(BuildContext context, String id) => context.go('/$id');

  /// Replace only the current screen (step-to-step flows such as walk → done).
  static void replace(BuildContext context, String id) => context.pushReplacement('/$id');

  /// Back button: pops, or goes to [fallback] when there is nothing to pop.
  static void back(BuildContext context, {String fallback = 'B11'}) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/$fallback');
    }
  }
}

// ----------------------------------------------------------------- screen --

/// A 390 × 844 design screen. The host scales it to fit the viewport, so
/// screens can use the canvas coordinates directly (`Stack` + `Positioned`
/// is fine). The top 59 pt hold the status bar.
class BaraScreen extends StatelessWidget {
  const BaraScreen({super.key, required this.child, this.background = BaraColors.bg, this.lightStatus = false, this.tab, this.semanticLabel});

  final Widget child;
  final Color background;

  /// Light status-bar glyphs for dark screens.
  final bool lightStatus;

  /// When set, draws the floating capsule tab bar with that tab active:
  /// 'today', 'activity', 'explore' or 'bara'.
  final String? tab;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Semantics(
          label: semanticLabel,
          explicitChildNodes: true,
          child: Container(
            width: BaraGeo.screenW,
            height: BaraGeo.screenH,
            color: background,
            child: DefaultTextStyle(
              style: BaraText.body,
              child: Stack(children: [
                Positioned.fill(child: child),
                Positioned(left: 0, right: 0, top: 0, child: StatusBar(light: lightStatus)),
                if (tab != null) Positioned(left: 0, right: 0, bottom: 0, child: CapsuleTabBar(active: tab!)),
              ]),
            ),
          ),
        ),
      );
}

/// Simulated iOS status bar (time, signal, Wi-Fi, battery).
class StatusBar extends StatelessWidget {
  const StatusBar({super.key, this.light = false});
  final bool light;

  @override
  Widget build(BuildContext context) {
    final c = light ? BaraColors.vanilla : BaraColors.text;
    return ExcludeSemantics(
      child: SizedBox(
        height: 54,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(46, 18, 30, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('9:41', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 17, height: 1.2, color: c)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                for (final h in [4.0, 6.0, 8.5, 11.0]) ...[
                  Container(width: 3, height: h, margin: const EdgeInsets.only(right: 1.5), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(1))),
                ],
                const SizedBox(width: 5),
                CustomPaint(size: const Size(15, 11), painter: _WifiPainter(c)),
                const SizedBox(width: 6),
                Container(
                  width: 25,
                  height: 12,
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(border: Border.all(color: c.withValues(alpha: .4)), borderRadius: BorderRadius.circular(4)),
                  child: Container(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _WifiPainter extends CustomPainter {
  _WifiPainter(this.c);
  final Color c;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final o = Offset(s.width / 2, s.height);
    for (final r in [4.0, 8.0, 12.0]) {
      canvas.drawArc(Rect.fromCircle(center: o, radius: r), -2.36, 1.57, false, p);
    }
  }

  @override
  bool shouldRepaint(_WifiPainter old) => old.c != c;
}

/// Top navigation row (`.nav`): back button, centred title, trailing slot.
class NavBar extends StatelessWidget {
  const NavBar({super.key, this.title, this.onBack, this.backLabel = 'Back', this.trailing, this.leadingIcon = 'back', this.dark = false, this.showBack = true});
  final String? title;
  final VoidCallback? onBack;
  final String backLabel;
  final Widget? trailing;
  final String leadingIcon;
  final bool dark;
  final bool showBack;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: BaraGeo.navH,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            showBack
                ? IconBtnPlain(icon: leadingIcon, label: backLabel, dark: dark, onTap: onBack ?? () => Nav.back(context))
                : const SizedBox(width: 44),
            Expanded(
              child: title == null
                  ? const SizedBox()
                  : Text(title!, textAlign: TextAlign.center, style: BaraText.navTitle.copyWith(color: dark ? BaraColors.vanilla : BaraColors.text), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 44, child: trailing == null ? null : Align(alignment: Alignment.centerRight, child: trailing)),
          ]),
        ),
      );
}

/// The canvas `.iconbtn` (kept here so NavBar has no dependency cycle).
class IconBtnPlain extends StatelessWidget {
  const IconBtnPlain({super.key, required this.icon, required this.label, this.onTap, this.dark = false});
  final String icon;
  final String label;
  final VoidCallback? onTap;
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
          child: BaraIcon(icon, size: 22, color: dark ? BaraColors.vanilla : BaraColors.text),
        ),
      );
}

/// Floating capsule tab bar (canvas TabBar component), 96 pt tall.
class CapsuleTabBar extends StatelessWidget {
  const CapsuleTabBar({super.key, required this.active});
  final String active;

  static const tabs = [
    ('today', 'Today', 'home', 'B11'),
    ('activity', 'Activity', 'chart', 'C21'),
    ('explore', 'Explore', 'map', 'D31'),
    ('bara', 'Bara', 'bara', 'D35'),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 96,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: const Color(0xE6FFFCF7),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: const Color(0x1229231F)),
                ),
                child: Row(children: [
                  for (final (id, label, icon, route) in tabs)
                    Expanded(
                      child: Semantics(
                        selected: id == active,
                        child: PressScale(
                          onTap: () => id == active ? null : Nav.go(context, route),
                          semanticLabel: label,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: BaraMotion.easeOut,
                            height: 52,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(color: id == active ? BaraColors.peach : const Color(0x00000000), borderRadius: BorderRadius.circular(26)),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              BaraIcon(icon, size: 24, color: id == active ? BaraColors.text : BaraColors.text2),
                              const SizedBox(height: 2),
                              // The bar is a fixed 52 pt; labels stay on one line and
                              // stop growing at 1.3x, while VoiceOver reads them in full.
                              MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.3,
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 11, height: 13 / 11, color: id == active ? BaraColors.text : BaraColors.text2),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Docked bottom CTA area (`.bottom-cta`): 12 pt top, 34 pt bottom padding.
class BottomCta extends StatelessWidget {
  const BottomCta({super.key, required this.children, this.background});
  final List<Widget> children;
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
        color: background,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 8), children[i]],
        ]),
      );
}

// -------------------------------------------------------- sheets & toasts --

/// A route for sheets and alerts. Being a popup (not a page) route, it
/// leaves the screen underneath in place instead of running the page
/// push transition on it.
class _OverlayRoute<T> extends PopupRoute<T> {
  _OverlayRoute({
    required this.pageBuilder,
    required this.transitionsBuilder,
    required this.barrierColor,
    required this.barrierDismissible,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    this.barrierLabel,
  });

  final RoutePageBuilder pageBuilder;
  final RouteTransitionsBuilder transitionsBuilder;

  @override
  final Color barrierColor;

  @override
  final bool barrierDismissible;

  @override
  final String? barrierLabel;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      pageBuilder(context, animation, secondaryAnimation);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      transitionsBuilder(context, animation, secondaryAnimation, child);
}

/// Presents a bottom sheet inside the phone frame: scrim, drawer curve,
/// radius 28, grabber. Returns the value passed to `Navigator.pop`.
Future<T?> showBaraSheet<T>(BuildContext context, {required WidgetBuilder builder, double? height}) {
  return Navigator.of(context).push<T>(_OverlayRoute<T>(
    barrierDismissible: true,
    // Lets VoiceOver close sheets that have no Cancel button.
    barrierLabel: 'Close',
    barrierColor: const Color(0x5729231F),
    transitionDuration: const Duration(milliseconds: 440),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, a, b) => Align(
      alignment: Alignment.bottomCenter,
      child: _SwipeToDismiss(
        child: Container(
          width: BaraGeo.screenW,
          height: height,
          constraints: height == null ? const BoxConstraints(maxHeight: BaraGeo.screenH * .9) : null,
          decoration: const BoxDecoration(
            color: BaraColors.elevated,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [BoxShadow(color: Color(0x1F29231F), offset: Offset(0, -8), blurRadius: 32)],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: DefaultTextStyle(
              style: BaraText.body,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 36, height: 5, margin: const EdgeInsets.only(top: 8), decoration: BoxDecoration(color: const Color(0x2E29231F), borderRadius: BorderRadius.circular(3))),
                // Content-sized sheets scroll instead of overflowing at
                // large text sizes; fixed-height sheets lay out as before.
                Flexible(child: height == null ? SingleChildScrollView(child: Builder(builder: builder)) : Builder(builder: builder)),
              ]),
            ),
          ),
        ),
      ),
    ),
    transitionsBuilder: (context, a, b, child) {
      final reduced = BaraMotion.reduced(context);
      final t = CurvedAnimation(parent: a, curve: BaraMotion.drawer, reverseCurve: Curves.easeIn);
      if (reduced) return FadeTransition(opacity: a, child: child);
      return SlideTransition(position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(t), child: child);
    },
  ));
}

/// Lets a sheet follow the finger down and close on release. Dragging up
/// past the top meets resistance (rubber banding); a short or slow drag
/// springs back.
class _SwipeToDismiss extends StatefulWidget {
  const _SwipeToDismiss({required this.child});
  final Widget child;

  @override
  State<_SwipeToDismiss> createState() => _SwipeToDismissState();
}

class _SwipeToDismissState extends State<_SwipeToDismiss> with SingleTickerProviderStateMixin {
  late final AnimationController _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 240))
    ..addListener(() => setState(() => _dy = _from * (1 - BaraMotion.drawer.transform(_back.value))));
  double _dy = 0;
  double _from = 0;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails d) {
    _back.stop();
    setState(() {
      final next = _dy + d.delta.dy;
      // Upward pulls get heavier the further they go.
      _dy = next >= 0 ? next : -24 * (-next / (-next + 120));
    });
  }

  void _end(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond.dy;
    if (_dy > 120 || v > 700) {
      Navigator.of(context).maybePop();
      return;
    }
    _from = _dy;
    _back.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onVerticalDragUpdate: _update,
        onVerticalDragEnd: _end,
        child: Transform.translate(offset: Offset(0, _dy), child: widget.child),
      );
}

/// Stand-in for an iOS system permission alert, so the preview can show
/// what happens after the app's own Continue screen. Returns `true` for
/// [allow]. Only the system's alert offers a choice; the app's screen
/// before it has a single Continue.
Future<bool> showSystemAlert(
  BuildContext context, {
  required String title,
  required String message,
  String allow = 'Allow',
  String deny = 'Don’t Allow',
}) async {
  final result = await Navigator.of(context).push<bool>(_OverlayRoute<bool>(
    barrierDismissible: false,
    barrierColor: const Color(0x6629231F),
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (context, a, b) => Center(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: 'System alert',
        child: Material(
          type: MaterialType.transparency,
          child: Container(
          width: 270,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: const Color(0xF2F6F2EE), borderRadius: BorderRadius.circular(14)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 19, 16, 16),
              child: Column(children: [
                Text(title, textAlign: TextAlign.center, style: BaraText.hl.copyWith(fontSize: 17)),
                const SizedBox(height: 4),
                Text(message, textAlign: TextAlign.center, style: BaraText.fn),
              ]),
            ),
            Container(height: 1, color: BaraColors.sep),
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: _AlertAction(deny, onTap: () => Navigator.of(context).pop(false))),
                Container(width: 1, color: BaraColors.sep),
                Expanded(child: _AlertAction(allow, bold: true, onTap: () => Navigator.of(context).pop(true))),
              ]),
            ),
          ]),
          ),
        ),
      ),
    ),
    transitionsBuilder: (context, a, b, child) {
      final t = CurvedAnimation(parent: a, curve: BaraMotion.drawer);
      if (BaraMotion.reduced(context)) return FadeTransition(opacity: a, child: child);
      return FadeTransition(
        opacity: t,
        child: ScaleTransition(scale: Tween(begin: .97, end: 1.0).animate(t), child: child),
      );
    },
  ));
  return result ?? false;
}

class _AlertAction extends StatelessWidget {
  const _AlertAction(this.label, {required this.onTap, this.bold = false});
  final String label;
  final VoidCallback onTap;
  final bool bold;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: BaraText.body.copyWith(color: const Color(0xFF0A6CD9), fontWeight: bold ? FontWeight.w600 : FontWeight.w400),
          ),
        ),
      );
}

/// Shows a toast inside the phone frame for [duration]. [top] slides it in
/// from the top edge, otherwise from the bottom (above the tab bar).
void showBaraToast(
  BuildContext context,
  String text, {
  String? icon,
  String? action,
  VoidCallback? onAction,
  bool top = false,
  double bottom = 110,
  Duration duration = const Duration(seconds: 4),
}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: 16,
      right: 16,
      top: top ? 62 : null,
      bottom: top ? null : bottom,
      child: Enter(
        kind: top ? EnterKind.toastDown : EnterKind.toastUp,
        child: Material(
          type: MaterialType.transparency,
          child: _ToastBody(text: text, icon: icon, action: action, onAction: () {
            remove();
            onAction?.call();
          }),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(duration, remove);
}

class _ToastBody extends StatelessWidget {
  const _ToastBody({required this.text, this.icon, this.action, this.onAction});
  final String text;
  final String? icon;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
        // Screen readers announce every toast: often it's the only feedback.
        liveRegion: true,
        container: true,
        child: Container(
        padding: EdgeInsets.fromLTRB(14, action == null ? 12 : 2, action == null ? 14 : 6, action == null ? 12 : 2),
        decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(16), boxShadow: BaraShadows.sh2),
        child: Row(children: [
          if (icon != null) ...[BaraIcon(icon!, size: 20, color: BaraColors.peach), const SizedBox(width: 10)],
          Expanded(child: Text(text, style: BaraText.sub.copyWith(fontWeight: FontWeight.w500, color: BaraColors.vanilla))),
          if (action != null)
            PressScale(
              onTap: onAction,
              semanticLabel: action,
              // The visible label is small; the touch area is a full 44 pt.
              child: Container(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(action!, style: BaraText.subb.copyWith(color: BaraColors.peach)),
              ),
            ),
        ]),
        ),
      );
}
