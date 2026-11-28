import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 15 · Walking session. Source: B15-Walk.dc.html on the canvas.
class B15Walk extends StatefulWidget {
  const B15Walk({super.key});

  @override
  State<B15Walk> createState() => _B15WalkState();
}

class _B15WalkState extends State<B15Walk> {
  final _walk = WalkSession.instance;
  Timer? _tick;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _walk.minimised = false;
    _walk.resume();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _walk.phase == WalkPhase.active) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _start() => setState(_walk.start);

  void _pause() {
    _walk.pause();
    Nav.replace(context, 'B16');
  }

  void _minimise() {
    _walk.minimised = _walk.inProgress;
    Nav.go(context, 'B11');
  }

  void _toggleLock() {
    setState(() => _locked = !_locked);
    showBaraToast(context, _locked ? 'Controls locked' : 'Controls unlocked', icon: 'lock', top: true, duration: const Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final active = _walk.phase == WalkPhase.active;
    final sec = _walk.seconds;
    final steps = _walk.steps;
    return BaraScreen(
      background: BaraColors.bg2,
      child: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 520,
          child: Stack(children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 390, height: 340)),
            Positioned(
              left: 82,
              bottom: 44,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: BaraArt(key: ValueKey(active), pose: active ? BaraPose.walking : BaraPose.stretching, tone: app.tone, outfit: app.outfit, size: 226),
              ),
            ),
          ]),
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
                  decoration: BoxDecoration(color: const Color(0xEBFFFCF7), borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    BreathDot(key: ValueKey(active), color: active ? BaraColors.sageStrong : BaraColors.caramel),
                    const SizedBox(width: 8),
                    Text(active ? 'Walking with Bara' : 'Ready when you are', style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 14, height: 18 / 14, color: BaraColors.text)),
                  ]),
                ),
                const SizedBox(width: 44),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Column(children: [
              Text(active ? 'Elapsed' : 'Duration', style: BaraText.cap.copyWith(color: BaraColors.text2)),
              Semantics(
                label: active ? '${sec ~/ 60} minutes elapsed' : 'Not started',
                excludeSemantics: true,
                child: Text(
                  active ? fmtClock(sec) : '0:00',
                  style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 64, height: 68 / 64, letterSpacing: -1, fontFeatures: BaraText.tab, color: BaraColors.text),
                ),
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
              (Odometer(active ? fmtInt(steps) : '0', style: BaraText.num(BaraText.t2), fast: true), 'steps'),
              (Text(active ? _walk.km.toStringAsFixed(2) : '0.00'), 'km'),
              (Text(active ? '12:28' : '–'), 'min / km'),
            ]),
            const SizedBox(height: 22),
            if (active) ...[
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(width: 56),
                const SizedBox(width: 28),
                Opacity(
                  opacity: _locked ? .4 : 1,
                  child: PressScale(
                    onTap: _locked ? null : _pause,
                    semanticLabel: 'Pause walk',
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: const BoxDecoration(color: BaraColors.espresso, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: const BaraIcon('pause', size: 30, color: BaraColors.vanilla),
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                Semantics(
                  toggled: _locked,
                  child: PressScale(
                    scale: .92,
                    onTap: _toggleLock,
                    semanticLabel: _locked ? 'Unlock controls' : 'Lock controls',
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _locked ? BaraColors.espresso : const Color(0xEBFFFCF7),
                        border: Border.all(color: _locked ? BaraColors.espresso : BaraColors.sep),
                      ),
                      alignment: Alignment.center,
                      child: BaraIcon('lock', size: 22, color: _locked ? BaraColors.vanilla : BaraColors.text),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              Text('Your walk also shows on the Lock Screen', textAlign: TextAlign.center, style: BaraText.cap.copyWith(color: BaraColors.text2)),
            ] else ...[
              BigWalkButton(label: 'Start walking', onTap: _start),
              const SizedBox(height: 12),
              Text('Bara counts every step from your iPhone in real time.', textAlign: TextAlign.center, style: BaraText.cap.copyWith(color: BaraColors.text2)),
            ],
          ]),
        ),
      ]),
    );
  }
}
