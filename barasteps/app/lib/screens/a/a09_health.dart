import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 09 · Apple Health. Source: A09-Health.dc.html on the canvas.
/// Ask → connected (30-day average) or denied (motion-only fallback and
/// how to turn Health on later).
class A09Health extends StatefulWidget {
  const A09Health({super.key});

  @override
  State<A09Health> createState() => _A09HealthState();
}

enum _S { ask, connected, denied }

class _A09HealthState extends State<A09Health> {
  _S _s = _S.ask;

  void _allow() {
    setState(() => _s = _S.connected);
    context.appRead.update((s) => s.healthConnected = true);
  }

  void _deny() {
    setState(() => _s = _S.denied);
    context.appRead.update((s) => s.healthConnected = false);
  }

  /// Our screen has one button, Continue; the choice belongs to the system
  /// sheet it opens (Apple: a screen before a protected-data alert gets a
  /// single Continue, never Allow, and no cancel).
  Future<void> _continue() async {
    final ok = await showSystemAlert(
      context,
      title: '“BaraSteps” would like to access your Health data',
      message: 'Steps and Walking + Running Distance, read only. Bara uses them to count your walks.',
    );
    if (!mounted) return;
    ok ? _allow() : _deny();
  }

  @override
  Widget build(BuildContext context) {
    final (title, body, pose) = switch (_s) {
      _S.ask => (
          'Let Bara count your steps',
          'Bara reads your steps from Apple Health, so your walks count even when the app is closed or your iPhone is in your pocket.',
          BaraPose.thinking,
        ),
      _S.connected => (
          'All connected',
          'Your steps from the past 30 days are in. From now on Bara moves whenever you do.',
          BaraPose.celebrating,
        ),
      _S.denied => (
          'No problem',
          'Bara can still count steps with your iPhone’s motion sensor, with 7 days of history. Apple Health gives the full picture, including your Apple Watch.',
          BaraPose.idle,
        ),
    };
    final connected = _s == _S.connected;
    final goal = context.app.goal;

    final List<Widget> cta = switch (_s) {
      _S.ask => [BaraButton('Continue', onTap: _continue)],
      _S.connected => [BaraButton('Continue', onTap: () => Nav.push(context, 'A10'))],
      _S.denied => [
          // The store build opens the Settings app and re-checks on return.
          // HealthKit never says whether reading was denied, so the preview
          // doesn't pretend the connection worked.
          BaraButton(
            'Open Settings',
            onTap: () => showBaraToast(context, 'In Settings: Health › Data Access & Devices › BaraSteps', icon: 'gear', top: true),
          ),
          BaraButton('Continue with iPhone motion only', kind: BtnKind.text, onTap: () => Nav.push(context, 'A10')),
        ],
    };

    return BaraScreen(
      child: OnbPage(
        bottom: BottomCta(children: cta),
        children: [
          const OnbNav(step: 6, back: 'A08'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Container(
              height: 236,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(32)),
              child: Stack(children: [
                Positioned(left: 28, bottom: 14, child: BaraArt(pose: pose, size: 180)),
                Positioned(
                  right: 34,
                  top: 60,
                  child: Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      color: BaraColors.elevated,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(color: Color(0x0D29231F), offset: Offset(0, 1), blurRadius: 2),
                        BoxShadow(color: Color(0x1429231F), offset: Offset(0, 6), blurRadius: 20),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const BaraIcon('heartf', size: 48, color: BaraColors.heart, semanticLabel: 'Apple Health'),
                  ),
                ),
                Positioned(
                  right: 136,
                  top: 102,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: connected ? BaraColors.sageStrong : const Color(0x4029231F)),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, c, _) => CustomPaint(size: const Size(46, 3), painter: _DotLine(c!)),
                  ),
                ),
                if (connected)
                  Positioned(
                    right: 24,
                    top: 50,
                    child: Enter(
                      kind: EnterKind.pop,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: BaraColors.sageStrong,
                          shape: BoxShape.circle,
                          border: Border.all(color: BaraColors.bg2, width: 3),
                        ),
                        alignment: Alignment.center,
                        child: const BaraIcon('check', size: 16, weight: 3, color: Color(0xFFFFFFFF)),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Semantics(
              liveRegion: true,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: BaraText.t1),
                const SizedBox(height: 8),
                Text(body, style: BaraText.body.copyWith(color: BaraColors.text2)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: switch (_s) {
              _S.ask => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const BaraGroup(children: [
                    _ReadRow(icon: 'steps', label: 'Steps'),
                    _ReadRow(icon: 'route', label: 'Walking + running distance'),
                  ]),
                  const SizedBox(height: 10),
                  Text('We never write to Health or read anything else, like weight or heart data.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                ]),
              _S.connected => Enter.step(
                  2,
                  key: const ValueKey('connected'),
                  BaraTile(
                    padding: const EdgeInsets.all(16),
                    color: BaraColors.sageSoft,
                    borderColor: const Color(0x00000000),
                    child: Row(children: [
                      Flexible(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Odometer('7,410', style: BaraText.bigNum.copyWith(fontSize: 32, height: 36 / 32)),
                          Text('your 30-day daily average', style: BaraText.fn.copyWith(color: BaraColors.sageInk, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text('That’s close to your ${fmtInt(goal)} goal. A very good start.', style: BaraText.fn.copyWith(color: const Color(0xFF3F4C33))),
                      ),
                    ]),
                  ),
                ),
              _S.denied => Enter.step(
                  2,
                  key: const ValueKey('denied'),
                  BaraTile(
                    padding: const EdgeInsets.all(16),
                    color: BaraColors.warningSoft,
                    borderColor: const Color(0x00000000),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('To turn it on later', style: BaraText.subb.copyWith(color: const Color(0xFF5E4108))),
                        const SizedBox(height: 4),
                        Text(
                          'Settings › Health › Data Access & Devices › BaraSteps, then switch on Steps and Walking + Running Distance.',
                          style: BaraText.fn.copyWith(color: const Color(0xFF5E4108)),
                        ),
                      ]),
                    ),
                  ),
                ),
            },
          ),
        ],
      ),
    );
  }
}

/// A data type Bara reads, marked "Read only".
class _ReadRow extends StatelessWidget {
  const _ReadRow({required this.icon, required this.label});
  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => BaraRow(
        leading: IconWell(icon),
        title: label,
        trailing: Text('Read only', style: BaraText.fn.copyWith(color: BaraColors.sageInk, fontWeight: FontWeight.w600)),
      );
}

/// 3 pt round dots, like a thick CSS dotted border.
class _DotLine extends CustomPainter {
  _DotLine(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final r = size.height / 2;
    for (var x = r; x <= size.width - r + .01; x += size.height * 2) {
      canvas.drawCircle(Offset(x, r), r, p);
    }
  }

  @override
  bool shouldRepaint(_DotLine old) => old.color != color;
}
