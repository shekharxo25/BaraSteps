import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Motion tokens from the canvas motion layer. UI motion stays under 300 ms
/// except sheets, toasts and rewards; only transform and opacity animate.
abstract final class BaraMotion {
  static const easeOut = Cubic(.23, 1, .32, 1);
  static const easeInOut = Cubic(.77, 0, .175, 1);
  static const drawer = Cubic(.32, .72, 0, 1);

  /// Stagger step used by `.m-d1`…`.m-d8`. Short enough that the eighth
  /// item has landed within about 0.8 s.
  static const stagger = Duration(milliseconds: 60);

  /// True when the system asks for reduced motion. Every animation in the
  /// app checks this and rests on its final frame.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

enum EnterKind { enter, rise, fade, pop, slide, drop, sheet, toastDown, toastUp }

/// One-shot entrance animation (`.m-enter`, `.m-rise`, `.m-pop`…).
/// Entrances start from 0.97 scale or 12 px, never from nothing.
class Enter extends StatefulWidget {
  const Enter({
    super.key,
    required this.child,
    this.kind = EnterKind.rise,
    this.delay = Duration.zero,
    this.duration,
    this.alignment = Alignment.center,
  });

  /// Stagger helper: `Enter.step(i, child)` = `.m-d{i}`.
  factory Enter.step(int i, Widget child, {EnterKind kind = EnterKind.rise, Key? key}) =>
      Enter(key: key, kind: kind, delay: BaraMotion.stagger * i, child: child);

  final Widget child;
  final EnterKind kind;
  final Duration delay;
  final Duration? duration;
  final Alignment alignment;

  @override
  State<Enter> createState() => _EnterState();
}

class _EnterState extends State<Enter> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  // Routine entrances (enter, rise, fade, slide) stay at or under 300 ms so
  // content never feels like it is waiting on an animation. Reward moments
  // (pop, drop), sheets and toasts keep longer, softer timings.
  Duration get _dur => widget.duration ?? switch (widget.kind) {
        EnterKind.enter => const Duration(milliseconds: 250),
        EnterKind.rise => const Duration(milliseconds: 280),
        EnterKind.fade => const Duration(milliseconds: 250),
        EnterKind.pop => const Duration(milliseconds: 560),
        EnterKind.slide => const Duration(milliseconds: 300),
        EnterKind.drop => const Duration(milliseconds: 820),
        EnterKind.sheet => const Duration(milliseconds: 440),
        EnterKind.toastDown || EnterKind.toastUp => const Duration(milliseconds: 380),
      };

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _dur);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (BaraMotion.reduced(context)) {
        _c.value = 1;
      } else if (widget.delay == Duration.zero) {
        _c.forward();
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
  Widget build(BuildContext context) {
    final curve = switch (widget.kind) {
      EnterKind.enter || EnterKind.slide || EnterKind.sheet || EnterKind.toastDown || EnterKind.toastUp => BaraMotion.drawer,
      EnterKind.fade => Curves.ease,
      _ => BaraMotion.easeOut,
    };
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = curve.transform(_c.value);
        double opacity = t;
        Matrix4 m = Matrix4.identity();
        switch (widget.kind) {
          case EnterKind.enter:
            final s = .97 + .03 * t;
            m = Matrix4.diagonal3Values(s, s, 1);
          case EnterKind.rise:
            m = Matrix4.translationValues(0, 12 * (1 - t), 0);
          case EnterKind.fade:
            break;
          case EnterKind.pop:
            // 0 → .88, 55% → 1.04, 100% → 1
            final v = _c.value;
            final e = BaraMotion.easeOut.transform(v);
            final s = e < .55 ? .88 + (1.04 - .88) * (e / .55) : 1.04 - .04 * ((e - .55) / .45);
            opacity = math.min(1, e / .55);
            m = Matrix4.diagonal3Values(s, s, 1);
          case EnterKind.slide:
            m = Matrix4.translationValues(28 * (1 - t), 0, 0);
          case EnterKind.drop:
            m = Matrix4.translationValues(0, -40 * (1 - t), 0);
          case EnterKind.sheet:
            opacity = 1;
            m = Matrix4.translationValues(0, 600 * (1 - t), 0);
          case EnterKind.toastDown:
            final s = .97 + .03 * t;
            m = Matrix4.translationValues(0, -14 * (1 - t), 0)..scaleByDouble(s, s, 1, 1);
          case EnterKind.toastUp:
            final s = .97 + .03 * t;
            m = Matrix4.translationValues(0, 14 * (1 - t), 0)..scaleByDouble(s, s, 1, 1);
        }
        return Opacity(
          opacity: opacity.clamp(0, 1),
          child: Transform(transform: m, alignment: widget.alignment, child: child),
        );
      },
    );
  }
}

/// Press feedback: scales to 0.97 (0.92 for icon buttons) on pointer-down.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.onTap, this.scale = .97, this.semanticLabel, this.enabled = true});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    return Semantics(
      button: true,
      enabled: active,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: active ? (_) => _set(true) : null,
          onTapUp: active ? (_) => _set(false) : null,
          onTapCancel: active ? () => _set(false) : null,
          onTap: active ? widget.onTap : null,
          child: AnimatedScale(
            scale: _down ? widget.scale : 1,
            duration: const Duration(milliseconds: 150),
            curve: BaraMotion.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Horizontal shake used on errors (`.m-shake`). Change [trigger] to replay.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.child, required this.trigger});
  final Widget child;
  final int trigger;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 460));

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !BaraMotion.reduced(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) {
          final v = _c.value;
          final dx = v == 0 || v == 1 ? 0.0 : math.sin(v * math.pi * 6) * 8 * (1 - v);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
      );
}

/// A repeating 0→1 animation for ambient loops (breathing dot, pulse, march).
/// Holds at [restValue] under Reduce Motion.
class LoopBuilder extends StatefulWidget {
  const LoopBuilder({super.key, required this.period, required this.builder, this.restValue = 0, this.child, this.reverse = false});
  final Duration period;
  final Widget Function(BuildContext context, double t, Widget? child) builder;
  final double restValue;
  final bool reverse;
  final Widget? child;

  @override
  State<LoopBuilder> createState() => _LoopBuilderState();
}

class _LoopBuilderState extends State<LoopBuilder> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.period);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = BaraMotion.reduced(context);
    if (reduced) {
      _c.stop();
      _c.value = widget.restValue;
    } else if (!_started) {
      _started = true;
      _c.repeat(reverse: widget.reverse);
    }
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
