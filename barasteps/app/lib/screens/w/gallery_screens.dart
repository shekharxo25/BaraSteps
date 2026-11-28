import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import 'widget_view.dart';

/// Shared "play the day" timeline: every 3.2 s the next WidgetKit entry
/// arrives, as it would on a phone over a day. Tapping a time pauses it.
mixin _Timeline<T extends StatefulWidget> on State<T> {
  int entry = 1;
  bool playing = true;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (playing && mounted) setState(() => entry = (entry + 1) % 4);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && BaraMotion.reduced(context)) setState(() => playing = false);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Widget timelineBar({bool dark = false}) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: [
          for (var i = 0; i < 4; i++) ...[
            _TimeChip(
              time: kWEntries[i].time,
              label: kWEntries[i].label,
              on: i == entry,
              dark: dark,
              onTap: () => setState(() {
                playing = false;
                entry = i;
              }),
            ),
            const SizedBox(width: 8),
          ],
          _TimeChip(
            time: playing ? 'Pause' : 'Play',
            label: playing ? '' : 'the day',
            icon: playing ? 'pause' : 'play',
            on: false,
            dark: dark,
            onTap: () => setState(() => playing = !playing),
          ),
        ]),
      );
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.time, required this.label, required this.on, required this.onTap, this.icon, this.dark = false});
  final String time, label;
  final bool on, dark;
  final String? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? BaraColors.vanilla : (dark ? BaraColors.vanilla : BaraColors.text);
    // 36 pt pill inside a 44 pt touch area.
    return PressScale(
      onTap: onTap,
      semanticLabel: '$time $label',
      child: Container(
        height: 44,
        alignment: Alignment.center,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: on ? BaraColors.espresso : (dark ? const Color(0x29FFFFFF) : BaraColors.surface),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: on ? BaraColors.espresso : (dark ? const Color(0x33FFFFFF) : BaraColors.sep)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[BaraIcon(icon!, size: 14, color: fg, weight: 2.2), const SizedBox(width: 6)],
            Text(time, style: BaraText.num(BaraText.subb.copyWith(fontSize: 14, color: fg))),
            if (label.isNotEmpty) ...[const SizedBox(width: 6), Text(label, style: BaraText.cap.copyWith(color: fg.withValues(alpha: .7)))],
          ]),
        ),
      ),
    );
  }
}

Widget _label(String s, {bool light = false}) =>
    Padding(padding: const EdgeInsets.only(top: 8), child: Text(s, style: BaraText.cap.copyWith(fontWeight: FontWeight.w600, color: light ? BaraColors.vanilla : BaraColors.text)));

// ------------------------------------------------------------------ W01 --

/// Home Screen widgets: small, medium and large in full colour, dark and
/// tinted, animating through a day of timeline entries.
class W01HomeWidgets extends StatefulWidget {
  const W01HomeWidgets({super.key});
  @override
  State<W01HomeWidgets> createState() => _W01State();
}

class _W01State extends State<W01HomeWidgets> with _Timeline {
  int mode = 0;

  @override
  Widget build(BuildContext context) {
    final m = [WMode.color, WMode.dark, WMode.tinted][mode];
    final wall = switch (m) {
      WMode.dark => const [Color(0xFF1B1F1A), Color(0xFF2A2620), Color(0xFF3A2E24)],
      WMode.tinted => const [Color(0xFF5E8C8A), Color(0xFF2F5E66), Color(0xFF1F3A4A)],
      _ => const [Color(0xFFF4D9BF), Color(0xFFEFC9A6), Color(0xFFC9D3B4)],
    };
    final light = m != WMode.color;
    return BaraScreen(
      lightStatus: light,
      child: AnimatedContainer(
        duration: BaraMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 250),
        curve: BaraMotion.easeOut,
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: wall)),
        child: Column(children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(title: 'Home Screen widgets', dark: light, onBack: () => Nav.back(context, fallback: 'B11')),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              decoration: BoxDecoration(color: const Color(0xD9FFFCF7), borderRadius: BorderRadius.circular(15)),
              child: BaraSeg(options: const ['Colour', 'Dark', 'Tinted'], index: mode, onChanged: (i) => setState(() => mode = i)),
            ),
          ),
          timelineBar(dark: light),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 40),
              child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Column(children: [BaraWidgetView(family: WFamily.small, mode: m, entry: entry), _label('Small', light: light)]),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Each time below is one WidgetKit timeline entry. A widget moves only when its entry changes: steps roll, the ring and trail fill, Bara pushes in with a new pose. Nothing loops.',
                        style: BaraText.fn.copyWith(color: light ? const Color(0xE6FFF5E9) : BaraColors.text),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                BaraWidgetView(family: WFamily.medium, mode: m, entry: entry),
                _label('Medium', light: light),
                const SizedBox(height: 20),
                BaraWidgetView(family: WFamily.large, mode: m, entry: entry),
                _label('Large', light: light),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------------ W02 --

/// Lock Screen widgets and the walk Live Activity with its ticking timer.
class W02LockScreen extends StatefulWidget {
  const W02LockScreen({super.key});
  @override
  State<W02LockScreen> createState() => _W02State();
}

class _W02State extends State<W02LockScreen> with _Timeline {
  bool walking = false;
  bool paused = false;
  int sec = 1122;
  int walkSteps = 2014;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !walking || paused) return;
      setState(() {
        sec++;
        if (sec % 6 == 0) walkSteps += 11;
      });
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  String get timer => '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return BaraScreen(
      lightStatus: true,
      background: const Color(0xFF2C3A3A),
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-.4, -.8),
            radius: 1.4,
            colors: walking
                ? const [Color(0xFF8FA67F), Color(0xFF5C6E4B), Color(0xFF33402F), Color(0xFF1F2620)]
                : const [Color(0xFFE7A97A), Color(0xFFB8714A), Color(0xFF5E5A4E), Color(0xFF2C3A3A)],
            stops: const [0, .32, .68, 1],
          ),
        ),
        child: Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: BaraGeo.safeTop,
            child: NavBar(
              title: walking ? 'Live Activity' : 'Lock Screen',
              dark: true,
              onBack: () => Nav.back(context, fallback: 'B11'),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 118,
            child: Column(children: [
              if (!walking) BaraWidgetView(family: WFamily.inline, mode: WMode.vibrant, entry: entry) else Text('Thursday 27 November', style: BaraText.hl.copyWith(color: const Color(0xD9FFFFFF))),
              const SizedBox(height: 2),
              Text(walking ? '7:${(12 + (sec ~/ 60) % 48).toString().padLeft(2, '0')}' : kWEntries[entry].time,
                  style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 92, height: 1, color: Color(0xEBFFFFFF), letterSpacing: -1, fontFeatures: BaraText.tab)),
              const SizedBox(height: 18),
              if (!walking)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  BaraWidgetView(family: WFamily.circular, mode: WMode.vibrant, entry: entry),
                  const SizedBox(width: 14),
                  BaraWidgetView(family: WFamily.rectangular, mode: WMode.vibrant, entry: entry),
                ]),
            ]),
          ),
          if (!walking) Positioned(left: 0, right: 0, top: 380, child: timelineBar(dark: true)),
          if (walking)
            Positioned(
              left: 13,
              right: 13,
              bottom: 150,
              child: Enter(
                kind: EnterKind.toastUp,
                child: _LiveActivity(
                  timer: timer,
                  steps: walkSteps,
                  paused: paused,
                  onPause: () => setState(() => paused = !paused),
                  onEnd: () => setState(() {
                    walking = false;
                    paused = false;
                  }),
                ),
              ),
            ),
          if (walking)
            Positioned(
              left: 0,
              right: 0,
              top: 380,
              child: Column(children: [
                Container(
                  width: 250,
                  height: 37,
                  padding: const EdgeInsets.fromLTRB(6, 0, 12, 0),
                  decoration: BoxDecoration(color: const Color(0xFF000000), borderRadius: BorderRadius.circular(19)),
                  child: Row(children: [
                    Container(
                      width: 30,
                      height: 30,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(color: Color(0xFF3A2F28), shape: BoxShape.circle),
                      alignment: Alignment.bottomCenter,
                      child: const OverflowBox(maxWidth: 40, maxHeight: 40, alignment: Alignment.topCenter, child: BaraArt(pose: BaraPose.walking, size: 40, still: true)),
                    ),
                    const Spacer(),
                    Text(timer, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFFAFC198), fontFeatures: BaraText.tab)),
                  ]),
                ),
                _label('Dynamic Island, compact', light: true),
              ]),
            ),
          Positioned(
            left: 46,
            bottom: 46,
            child: PressScale(
              onTap: () => setState(() {
                walking = !walking;
                paused = false;
                sec = 0;
                walkSteps = 0;
              }),
              semanticLabel: walking ? 'End walk' : 'Start walk control',
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: walking ? BaraColors.caramel : const Color(0x2EFFFFFF), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const BaraIcon('paw', size: 22, color: white),
              ),
            ),
          ),
          Positioned(
            left: 110,
            right: 30,
            bottom: 58,
            child: Text(walking ? 'Tap the paw to end the walk' : 'Tap the paw: the Start walk control',
                style: BaraText.fn.copyWith(color: const Color(0xD9FFFFFF))),
          ),
        ]),
      ),
    );
  }
}

class _LiveActivity extends StatelessWidget {
  const _LiveActivity({required this.timer, required this.steps, required this.paused, required this.onPause, required this.onEnd});
  final String timer;
  final int steps;
  final bool paused;
  final VoidCallback onPause;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: BoxDecoration(color: const Color(0x9429231F), borderRadius: BorderRadius.circular(24)),
        child: Column(children: [
          Row(children: [
            const BaraArt(pose: BaraPose.walking, size: 64, still: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  LoopBuilder(
                    period: const Duration(milliseconds: 2400),
                    reverse: true,
                    restValue: 1,
                    builder: (c, t, _) => Opacity(opacity: .45 + .55 * t, child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFAFC198), shape: BoxShape.circle))),
                  ),
                  const SizedBox(width: 6),
                  Text(paused ? 'Walk paused' : 'Walking with Bara', style: BaraText.fn.copyWith(fontWeight: FontWeight.w600, color: const Color(0xFFD7E2C8))),
                ]),
                Text(timer, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 34, height: 38 / 34, color: BaraColors.vanilla, fontFeatures: BaraText.tab)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Odometer(fmtInt(steps), fast: true, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 20, color: BaraColors.vanilla)),
              Text('steps, ${(steps * .00074).toStringAsFixed(2)} km', style: BaraText.num(BaraText.cap.copyWith(color: const Color(0xBFFFF5E9)))),
            ]),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _laBtn(paused ? 'play' : 'pause', paused ? 'Resume' : 'Pause', const Color(0x29FFF5E9), BaraColors.vanilla, onPause)),
            const SizedBox(width: 8),
            Expanded(child: _laBtn('stop', 'End walk', BaraColors.vanilla, BaraColors.espresso, onEnd)),
          ]),
        ]),
      );

  /// 36 pt pill inside a 44 pt touch area.
  Widget _laBtn(String icon, String label, Color bg, Color fg, VoidCallback onTap) => PressScale(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          child: Container(
            height: 36,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              BaraIcon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Text(label, style: BaraText.subb.copyWith(fontSize: 14, color: fg)),
            ]),
          ),
        ),
      );
}

// ------------------------------------------------------------------ W03 --

/// StandBy (day and night) and the Android Glance widgets.
class W03StandByAndroid extends StatefulWidget {
  const W03StandByAndroid({super.key});
  @override
  State<W03StandByAndroid> createState() => _W03State();
}

class _W03State extends State<W03StandByAndroid> with _Timeline {
  int sbMode = 0;
  int androidMode = 0;

  @override
  Widget build(BuildContext context) {
    final night = sbMode == 1;
    final aDark = androidMode == 1;
    Widget standby = Container(
      width: 364,
      height: 190,
      decoration: BoxDecoration(color: const Color(0xFF000000), borderRadius: BorderRadius.circular(26)),
      child: Row(children: [
        const SizedBox(width: 14),
        BaraWidgetView(family: WFamily.small, mode: WMode.standby, entry: night ? 3 : entry),
        Expanded(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(night ? '23:48' : kWEntries[entry].time, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 52, height: 1, color: BaraColors.vanilla, fontFeatures: BaraText.tab)),
            const SizedBox(height: 6),
            Text('Thu 27 November', style: BaraText.fn.copyWith(fontWeight: FontWeight.w600, color: const Color(0xB3FFF5E9))),
          ]),
        ),
      ]),
    );
    if (night) standby = ColorFiltered(colorFilter: nightRed, child: standby);

    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: BaraGeo.safeTop, bottom: 40),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          NavBar(title: 'StandBy and Android', onBack: () => Nav.back(context, fallback: 'B11')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('StandBy', style: BaraText.t3),
              const SizedBox(height: 4),
              Text('On a charger, sideways, iOS shows the small widget large. At night StandBy turns everything red; the layout stays the same.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
              const SizedBox(height: 12),
              BaraSeg(options: const ['Day', 'Night'], index: sbMode, onChanged: (i) => setState(() => sbMode = i)),
            ]),
          ),
          const SizedBox(height: 12),
          Center(child: standby),
          const SizedBox(height: 12),
          if (!night) timelineBar(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Android home screen', style: BaraText.t3),
              const SizedBox(height: 4),
              Text('Jetpack Glance widgets with the same layout and art. They refresh every 15 to 30 minutes from Health Connect and do not animate between updates.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
              const SizedBox(height: 12),
              BaraSeg(options: const ['Light', 'Dark'], index: androidMode, onChanged: (i) => setState(() => androidMode = i)),
            ]),
          ),
          const SizedBox(height: 14),
          Center(
            child: AnimatedContainer(
              duration: BaraMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 250),
              curve: BaraMotion.easeOut,
              width: 376,
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: aDark ? const [Color(0xFF1E2A26), Color(0xFF14201C)] : const [Color(0xFFDCE5CF), Color(0xFFB9CBB0)],
                ),
              ),
              child: Column(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  BaraWidgetView(family: WFamily.a2x2, mode: aDark ? WMode.dark : WMode.color, entry: entry),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Wrap(spacing: 16, runSpacing: 16, children: [
                      for (final c in [const Color(0xFF6F855C), const Color(0xFFC87539), const Color(0xFF8B492A), const Color(0xFF5C7A8C)])
                        Container(width: 56, height: 56, decoration: BoxDecoration(color: c.withValues(alpha: .85), borderRadius: BorderRadius.circular(18))),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
                BaraWidgetView(family: WFamily.a4x2, mode: aDark ? WMode.dark : WMode.color, entry: entry),
                const SizedBox(height: 16),
                BaraWidgetView(family: WFamily.a4x3, mode: aDark ? WMode.dark : WMode.color, entry: entry),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
