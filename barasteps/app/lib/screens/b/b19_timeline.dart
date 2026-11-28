import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 19 · Daily timeline. Source: B19-Timeline.dc.html on the canvas.
class B19Timeline extends StatefulWidget {
  const B19Timeline({super.key});

  @override
  State<B19Timeline> createState() => _B19TimelineState();
}

class _B19TimelineState extends State<B19Timeline> {
  static const List<int?> _vals = [0, 420, 1180, 260, 120, 340, 1050, 1320, 780, 392, null, null, null, null, null, null, null, null];
  static const _now = 9;
  static const _notes = {7: 'Your busiest hour today', 9: 'This hour so far', 2: 'Your morning walk window'};
  int _sel = 7;

  /// Selects the hour under [dx] in the chart. Taps on later hours are
  /// ignored; a drag past now stays on the latest hour with steps.
  void _pickAt(double dx, double width, {required bool drag}) {
    final n = _vals.length;
    var i = (dx / ((width + 4) / n)).floor().clamp(0, n - 1);
    if (_vals[i] == null) {
      if (!drag) return;
      while (i > 0 && _vals[i] == null) {
        i--;
      }
    }
    if (i != _sel) setState(() => _sel = i);
  }

  static String _hour(int i) {
    final h = 6 + i;
    return h == 12 ? 'noon' : h > 12 ? '${h - 12} pm' : '$h am';
  }

  @override
  Widget build(BuildContext context) {
    final empty = context.app.stepsToday == 0;
    return BaraScreen(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: BaraGeo.safeTop),
        NavBar(title: 'Today, hour by hour', backLabel: 'Back to steps', onBack: () => Nav.back(context, fallback: 'B14')),
        Expanded(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 34),
            child: empty ? _empty(context) : _filled(),
          ),
        ),
      ]),
    );
  }

  Widget _filled() {
    final v = _vals[_sel] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(text: '5,862 ', children: [TextSpan(text: 'steps so far', style: BaraText.sub.copyWith(color: BaraColors.text2))]),
          style: BaraText.num(BaraText.t1),
        ),
        const SizedBox(height: 16),
        BaraCard(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Semantics(
              label: 'Hourly steps from 6 am to 11 pm. Busiest hour 1 pm with 1,320 steps. Current hour 3 pm with 392 steps so far.',
              explicitChildNodes: true,
              // The whole chart is the touch target: tap any column (gaps
              // included, full 160 pt height) or drag across to scrub hours.
              child: LayoutBuilder(
                builder: (context, c) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => _pickAt(d.localPosition.dx, c.maxWidth, drag: false),
                  onHorizontalDragStart: (d) => _pickAt(d.localPosition.dx, c.maxWidth, drag: true),
                  onHorizontalDragUpdate: (d) => _pickAt(d.localPosition.dx, c.maxWidth, drag: true),
                  child: SizedBox(
                    height: 160,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var i = 0; i < _vals.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(child: _bar(i)),
                      ],
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (final l in const ['6 am', 'noon', '6 pm', '11 pm']) Text(l, style: BaraText.cap.copyWith(color: BaraColors.text2)),
            ]),
          ]),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: BaraTile(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${_hour(_sel)} to ${_hour(_sel + 1)}', style: BaraText.num(BaraText.subb)),
                  Text(_notes[_sel] ?? 'Steps in this hour', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                ]),
              ),
              const SizedBox(width: 12),
              Odometer(fmtInt(v), style: BaraText.num(BaraText.t2), fast: true),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        const SecLabel('Moments', padding: EdgeInsets.only(bottom: 8)),
        BaraGroup(children: [
          BaraRow(leading: const IconWell('sun'), title: 'Before 9 am', trailing: Text('1,600', style: BaraText.num(BaraText.subb))),
          BaraRow(leading: const IconWell('trophy'), title: 'Busiest hour', trailing: Text('1,320 at 1 pm', style: BaraText.num(BaraText.subb))),
          BaraRow(
            leading: const IconWell('leaf'),
            title: 'Calm stretch',
            trailing: Text('9:40 to 11:50', style: BaraText.num(BaraText.sub.copyWith(color: BaraColors.text2))),
          ),
        ]),
      ]),
    );
  }

  Widget _bar(int i) {
    final v = _vals[i];
    final future = v == null;
    final now = i == _now;
    final label = _hour(i) + (future ? ', later today' : ', ${fmtInt(v)} steps${now ? ' so far' : ''}');
    final Widget shape;
    if (future) {
      shape = const SizedBox(height: 6, width: double.infinity, child: DashedBox());
    } else {
      final h = ((v / 1320) * 150).round().clamp(4, 150).toDouble();
      final color = i == _sel ? BaraColors.cocoa : now ? const Color(0xFFE9C9A8) : BaraColors.caramel;
      shape = _BarGrow(
        delay: Duration(milliseconds: i * 15),
        builder: (t) => Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1, t, 1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: BaraMotion.easeOut,
            height: h,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
        ),
      );
    }
    // Touch is handled for the whole chart above; assistive tech still
    // gets one button per hour.
    return Semantics(
      button: !future,
      selected: i == _sel,
      label: label,
      excludeSemantics: true,
      onTap: future ? null : () => setState(() => _sel = i),
      child: MouseRegion(
        cursor: future ? MouseCursor.defer : SystemMouseCursors.click,
        child: Align(alignment: Alignment.bottomCenter, child: shape),
      ),
    );
  }

  Widget _empty(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
        child: Column(children: [
          Container(
            width: 240,
            height: 200,
            decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(32)),
            alignment: Alignment.bottomCenter,
            child: BaraArt(pose: BaraPose.sleeping, tone: context.app.tone, outfit: context.app.outfit, size: 200),
          ),
          const SizedBox(height: 24),
          const Text('No steps yet today', style: BaraText.t2, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text('Bara is still snoozing. Your first steps will appear here hour by hour.', textAlign: TextAlign.center, style: BaraText.body.copyWith(color: BaraColors.text2)),
          ),
          const SizedBox(height: 20),
          BaraButton('Start a morning walk', kind: BtnKind.secondary, small: true, onTap: () => Nav.push(context, 'B15')),
        ]),
      );
}

/// One-shot bar reveal: 0 to 1 over 300 ms after [delay], ease-out.
/// Rests on the final frame under Reduce Motion.
class _BarGrow extends StatefulWidget {
  const _BarGrow({required this.builder, this.delay = Duration.zero});
  final Duration delay;
  final Widget Function(double t) builder;

  @override
  State<_BarGrow> createState() => _BarGrowState();
}

class _BarGrowState extends State<_BarGrow> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (BaraMotion.reduced(context)) {
        _c.value = 1;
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
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => widget.builder(BaraMotion.easeOut.transform(_c.value)),
      );
}
