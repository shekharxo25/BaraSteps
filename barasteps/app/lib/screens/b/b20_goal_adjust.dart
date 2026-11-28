import 'package:flutter/widgets.dart';

import '../../core/core.dart';

/// 20 · Goal adjustment. Source: B20-GoalAdjust.dc.html on the canvas.
/// Drawn as the sheet state over the step-detail screen.
class B20GoalAdjust extends StatefulWidget {
  const B20GoalAdjust({super.key});

  @override
  State<B20GoalAdjust> createState() => _B20GoalAdjustState();
}

class _B20GoalAdjustState extends State<B20GoalAdjust> {
  late int _goal;
  bool _saved = false;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    // The canvas opens one notch above the default 8,000 goal.
    final g = context.appRead.goal;
    _goal = g == 8000 ? 8500 : g;
  }

  void _set(int v) => setState(() {
        _goal = v.clamp(2000, 30000);
        _saved = false;
      });

  void _save() {
    context.appRead.setGoal(_goal);
    setState(() => _saved = true);
  }

  void _close() => Nav.back(context, fallback: 'B14');

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final g = _goal;
    return BaraScreen(
      child: Stack(children: [
        // Step detail behind the sheet
        Column(children: [
          const SizedBox(height: BaraGeo.safeTop),
          const NavBar(title: 'Steps today', showBack: false),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Container(
              width: 228,
              height: 228,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: BaraColors.track, width: 18)),
            ),
          ),
        ]),
        Positioned.fill(
          child: Enter(
            kind: EnterKind.fade,
            child: GestureDetector(
              onTap: _close,
              child: Semantics(label: 'Dismiss', button: true, child: Container(color: const Color(0x5729231F))),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 640,
          child: Enter(
            kind: EnterKind.sheet,
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              label: 'Daily goal',
              explicitChildNodes: true,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 34),
                decoration: const BoxDecoration(
                  color: BaraColors.elevated,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [BoxShadow(color: Color(0x1F29231F), offset: Offset(0, -8), blurRadius: 32)],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 5,
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(color: const Color(0x2E29231F), borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    PressScale(
                      onTap: _close,
                      semanticLabel: 'Cancel',
                      // At least 44 × 44 pt to tap.
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Text('Cancel', style: BaraText.body.copyWith(height: 22 / 17, color: BaraColors.caramelInk)),
                        ),
                      ),
                    ),
                    const Expanded(child: Text('Daily goal', textAlign: TextAlign.center, style: BaraText.hl)),
                    const SizedBox(width: 52),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    BaraArt(pose: g > 9000 ? BaraPose.running : BaraPose.encouraging, tone: app.tone, outfit: app.outfit, size: 84),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(text: 'This month you’ve averaged ', children: [
                          TextSpan(text: '7,957', style: BaraText.num(const TextStyle(fontWeight: FontWeight.w700, color: BaraColors.text))),
                          const TextSpan(text: ' a day and reached your goal 15 times.'),
                        ]),
                        style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _picker(g),
                  Text('About ${(g * 0.74 / 1000).toStringAsFixed(1)} km, or ${(g / 100).round()} minutes of walking', textAlign: TextAlign.center, style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text2)),
                  const SizedBox(height: 16),
                  BaraTile(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    onTap: () => Nav.push(context, 'E46'),
                    semanticLabel: 'Different goal on weekends. Set each day of the week. Premium',
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Different goal on weekends', style: BaraText.sub),
                          Text('Set each day of the week', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      const _PremiumTag(),
                    ]),
                  ),
                  const Spacer(),
                  if (_saved) ...[
                    Enter(
                      kind: EnterKind.toastUp,
                      child: Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(16)),
                          child: Row(children: [
                            const BaraIcon('check', size: 20, weight: 2.6, color: Color(0xFFAFC198)),
                            const SizedBox(width: 10),
                            Expanded(child: Text('Goal set to ${fmtInt(g)} steps a day', style: BaraText.sub.copyWith(fontWeight: FontWeight.w500, color: BaraColors.vanilla))),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    BaraButton('Done', onTap: _close),
                  ] else
                    BaraButton('Save goal', onTap: _save),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _picker(int g) => Semantics(
        label: 'Goal picker',
        value: '${fmtInt(g)} steps',
        increasedValue: '${fmtInt((g + 500).clamp(2000, 30000))} steps',
        decreasedValue: '${fmtInt((g - 500).clamp(2000, 30000))} steps',
        onIncrease: () => _set(g + 500),
        onDecrease: () => _set(g - 500),
        child: GestureDetector(
          onVerticalDragStart: (_) => _drag = 0,
          onVerticalDragUpdate: (d) {
            _drag += d.delta.dy;
            if (_drag.abs() >= 44) {
              _set(g + (_drag < 0 ? 500 : -500));
              _drag = 0;
            }
          },
          child: SizedBox(
            height: 220,
            child: Stack(children: [
              Positioned(
                left: 0,
                right: 0,
                top: 86,
                height: 48,
                child: Container(decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(12))),
              ),
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final d in const [-1000, -500, 0, 500, 1000]) _wheelItem(g + d, d),
              ]),
            ]),
          ),
        ),
      );

  Widget _wheelItem(int v, int d) {
    final on = d == 0;
    final far = d.abs() == 1000;
    final style = on
        ? const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 30, height: 36 / 30, color: BaraColors.text, fontFeatures: BaraText.tab)
        : const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 22, height: 28 / 22, color: BaraColors.text2, fontFeatures: BaraText.tab);
    return Semantics(
      button: true,
      label: '${fmtInt(v)} steps',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _set(v),
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: far ? .45 : on ? 1 : .8,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: style,
                  child: Text(v >= 2000 ? fmtInt(v) : ''),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumTag extends StatelessWidget {
  const _PremiumTag();

  @override
  Widget build(BuildContext context) => Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(6)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const BaraIcon('crown', size: 12, color: BaraColors.vanilla),
          const SizedBox(width: 4),
          Text('Premium', style: BaraText.cap.copyWith(fontWeight: FontWeight.w600, color: BaraColors.vanilla)),
        ]),
      );
}
