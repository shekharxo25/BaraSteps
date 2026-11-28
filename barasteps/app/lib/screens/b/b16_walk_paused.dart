import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 16 · Walk paused. Source: B16-WalkPaused.dc.html on the canvas.
class B16WalkPaused extends StatefulWidget {
  const B16WalkPaused({super.key});

  @override
  State<B16WalkPaused> createState() => _B16WalkPausedState();
}

class _B16WalkPausedState extends State<B16WalkPaused> {
  static const _max = 290.0;
  final _walk = WalkSession.instance;
  late final int _sec;
  late final int _steps;
  double _x = 0;
  bool _dragging = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _walk.minimised = false;
    _walk.ensurePaused();
    _sec = _walk.seconds;
    _steps = _walk.steps;
  }

  void _finish() {
    if (_done) return;
    setState(() {
      _x = _max;
      _dragging = false;
      _done = true;
    });
    _walk.end(context.appRead);
    showBaraToast(context, 'Walk saved', icon: 'check', top: true, action: 'Undo', onAction: _undo);
  }

  /// Undo from the toast: the walk is paused again, Resume comes back.
  void _undo() {
    if (!mounted) return;
    if (!_walk.undoEnd(context.appRead)) return;
    setState(() {
      _done = false;
      _x = 0;
    });
  }

  void _resume() {
    _walk.resume();
    Nav.replace(context, 'B15');
  }

  void _minimise() {
    _walk.minimised = !_done;
    Nav.go(context, 'B11');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final mins = _sec ~/ 60, secs = _sec % 60;
    return BaraScreen(
      background: const Color(0xFFF3E3D2),
      child: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 520,
          child: Opacity(
            opacity: .9,
            child: Stack(children: [
              const Positioned(left: 0, right: 0, bottom: 0, child: Opacity(opacity: .7, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 340))),
              Positioned(left: 92, bottom: 44, child: BaraArt(pose: BaraPose.resting, tone: app.tone, outfit: app.outfit, size: 210)),
            ]),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          SizedBox(
            height: BaraGeo.navH,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                IconBtn(icon: 'down', label: 'Minimise walk', onTap: _minimise),
                Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(12)),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    BaraIcon('pause', size: 14, color: BaraColors.vanilla),
                    SizedBox(width: 8),
                    Text('Paused', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 14, height: 18 / 14, color: BaraColors.vanilla)),
                  ]),
                ),
                const SizedBox(width: 44),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Column(children: [
              Text('Paused at', style: BaraText.cap.copyWith(color: BaraColors.text2)),
              Semantics(
                label: 'Paused at $mins minutes $secs seconds',
                liveRegion: true,
                excludeSemantics: true,
                child: Text(
                  fmtClock(_sec),
                  style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 64, height: 68 / 64, letterSpacing: -1, fontFeatures: BaraText.tab, color: BaraColors.caramelInk),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: BaraColors.elevated, borderRadius: BorderRadius.circular(18), boxShadow: BaraShadows.sh1),
                child: Text('Tea break! Steps still count while we rest.', style: BaraText.sub.copyWith(fontWeight: FontWeight.w500, fontSize: 14)),
              ),
            ]),
          ),
        ]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: WalkPanel(children: [
            MetricTrio(items: [
              (Text(fmtInt(_steps)), 'steps'),
              (Text((_steps * 0.74 / 1000).toStringAsFixed(1)), 'km'),
              (const Text('12:28'), 'min / km'),
            ]),
            const SizedBox(height: 22),
            // Once saved there is nothing to resume; Undo lives in the toast.
            if (!_done) ...[
              BigWalkButton(label: 'Resume', onTap: _resume),
              const SizedBox(height: 16),
            ],
            if (_done)
              Enter(
                kind: EnterKind.pop,
                child: PressScale(
                  onTap: () => Nav.replace(context, 'B17'),
                  semanticLabel: 'Walk saved. See your summary',
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: BaraColors.sageStrong, width: 1.5)),
                    child: ExcludeSemantics(
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const BaraIcon('check', size: 18, weight: 2.6, color: Color(0xFF3F4C33)),
                        const SizedBox(width: 8),
                        Text('Walk saved. See your summary', style: BaraText.button.copyWith(color: const Color(0xFF3F4C33))),
                      ]),
                    ),
                  ),
                ),
              )
            else
              _slider(),
            if (!_done) ...[
              const SizedBox(height: 16),
              Text('Sliding prevents an accidental end.', textAlign: TextAlign.center, style: BaraText.cap.copyWith(color: BaraColors.text2)),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _slider() {
    final reduced = BaraMotion.reduced(context);
    // Snap-back moves by transform only, 250 ms ease-out; drags track 1:1.
    final dur = _dragging || reduced ? Duration.zero : const Duration(milliseconds: 250);
    final thumb = Focus(
      onKeyEvent: (node, e) {
        if (e is KeyDownEvent && (e.logicalKey == LogicalKeyboardKey.enter || e.logicalKey == LogicalKeyboardKey.space)) {
          _finish();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        button: true,
        label: 'End walk. Slide right, or double-tap to confirm',
        onTap: _finish,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => setState(() => _dragging = true),
            onHorizontalDragUpdate: (d) => setState(() => _x = (_x + d.delta.dx).clamp(0, _max)),
            onHorizontalDragEnd: (_) => _release(),
            onHorizontalDragCancel: _release,
            child: Container(
              decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: const BaraIcon('arrow', size: 22, color: BaraColors.vanilla),
            ),
          ),
        ),
      ),
    );
    return Container(
      height: 60,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: BaraColors.peach, borderRadius: BorderRadius.circular(18)),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _x),
        duration: dur,
        curve: BaraMotion.easeOut,
        child: thumb,
        builder: (context, x, thumb) => Stack(children: [
          // A full-length fill slid in from the left; the box clips it.
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: _max + 56,
            child: Transform.translate(
              offset: Offset(x - _max, 0),
              child: Container(decoration: BoxDecoration(color: const Color(0xFFE9C9A8), borderRadius: BorderRadius.circular(18))),
            ),
          ),
          Positioned.fill(
            child: ExcludeSemantics(
              child: Center(
                child: Opacity(
                  opacity: (1 - x / 180).clamp(0.0, 1.0),
                  child: Text('Slide to end walk', style: BaraText.button.copyWith(color: BaraColors.espresso)),
                ),
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: 4,
            width: 52,
            height: 52,
            child: Transform.translate(offset: Offset(x, 0), child: thumb),
          ),
        ]),
      ),
    );
  }

  void _release() {
    if (!_dragging) return;
    if (_x > _max * .82) {
      _finish();
    } else {
      setState(() {
        _x = 0;
        _dragging = false;
      });
    }
  }
}
