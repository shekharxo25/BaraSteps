import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 45 · Friends and shared challenge. Source: E45-Together.dc.html on the canvas.
class E45Together extends StatefulWidget {
  const E45Together({super.key});

  @override
  State<E45Together> createState() => _E45TogetherState();
}

class _E45TogetherState extends State<E45Together> {
  static const _friends = [
    ('Ana', BaraTone.honey, BaraOutfit.sunhat, '12,050 steps today'),
    ('Leo', BaraTone.mocha, BaraOutfit.beanie, '9,320 steps today'),
    ('Priya', BaraTone.oat, BaraOutfit.scarf, '7,815 steps today'),
    ('Sam', BaraTone.caramel, BaraOutfit.none, 'Taking a cozy day'),
  ];

  // Everyone on the team, in name order (never by distance), you last.
  static const _parts = [
    ('Ana', 17.9, BaraColors.sage),
    ('Leo', 15.2, BaraColors.cocoa),
    ('Priya', 7.6, Color(0xFFE9C9A8)),
    ('Sam', 3.1, BaraColors.sageInk),
    ('You', 18.6, BaraColors.caramel),
  ];

  String _last = '';
  int _burst = 0;

  @override
  void initState() {
    super.initState();
    // The canvas opens with Leo already cheered today. Seed once per session.
    final app = context.appRead;
    if (!app.cheered.contains('_seeded')) app.cheered.addAll(const ['_seeded', 'Leo']);
  }

  /// One cheer per friend per day. A sent cheer can be taken back from the
  /// toast; tapping "Cheered" again only says it's already on its way.
  void _cheer(String name) {
    final app = context.appRead;
    if (app.cheered.contains(name)) {
      showBaraToast(context, 'You cheered $name today. One cheer a day keeps it special.', icon: 'heart', bottom: 40);
      return;
    }
    app.update((s) => s.cheered.add(name));
    setState(() {
      _last = name;
      _burst++;
    });
    showBaraToast(context, 'Cheer sent to $name', icon: 'heart', bottom: 40, action: 'Undo', onAction: () {
      app.update((s) => s.cheered.remove(name));
      if (mounted) setState(() => _last = '');
    });
  }

  Future<void> _invite() async {
    await Clipboard.setData(ClipboardData(text: inviteUrl('team-trail')));
    if (!mounted) return;
    showBaraToast(context, 'Invite link copied. Send it to a friend.', icon: 'share', bottom: 40);
  }

  @override
  Widget build(BuildContext context) {
    final cheered = context.app.cheered;
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(
            title: 'Walking together',
            backLabel: 'Back to challenges',
            onBack: () => Nav.back(context, fallback: 'E41'),
            trailing: EIconBtn(icon: 'plus', label: 'Invite a friend', onTap: _invite),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: BaraCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Expanded(child: Text('Team trail', style: BaraText.hl)),
                  Text('Ends Sun 30 Nov', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                ]),
                const SizedBox(height: 6),
                Text.rich(TextSpan(children: [
                  TextSpan(text: '62.4 ', style: BaraText.num(BaraText.t1)),
                  TextSpan(text: 'of 100 km together', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                ])),
                const SizedBox(height: 12),
                Semantics(
                  label: 'Contributions by name: Ana 17.9 km, Leo 15.2, Priya 7.6, Sam 3.1, you 18.6. 37.6 km to go.',
                  image: true,
                  child: ExcludeSemantics(
                    child: GrowTo(
                      value: 1,
                      delay: const Duration(milliseconds: 200),
                      builder: (t) => Transform(
                        alignment: Alignment.centerLeft,
                        transform: Matrix4.diagonal3Values(t, 1, 1),
                        child: Container(
                          height: 14,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(color: const Color(0x0F29231F), borderRadius: BorderRadius.circular(7)),
                          child: LayoutBuilder(
                            builder: (context, c) => Row(children: [
                              for (var i = 0; i < _parts.length; i++) ...[
                                if (i > 0) const SizedBox(width: 2),
                                Container(width: c.maxWidth * _parts[i].$2 / 100, color: _parts[i].$3),
                              ],
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ExcludeSemantics(
                  child: Wrap(spacing: 12, runSpacing: 6, children: [
                    for (final p in _parts)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(color: p.$3, borderRadius: BorderRadius.circular(3))),
                        const SizedBox(width: 6),
                        Text('${p.$1} ${p.$2}', style: BaraText.num(BaraText.cap)),
                      ]),
                  ]),
                ),
                const SizedBox(height: 10),
                Text('Finish together and every Bara gets a picnic scene for Today.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Expanded(child: Semantics(header: true, child: Text('Friends', style: BaraText.sec))),
                  Text('Sorted by name, never ranked', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                ]),
              ),
              BaraGroup(children: [
                for (final f in _friends)
                  Container(
                    constraints: const BoxConstraints(minHeight: 64),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(children: [
                      BaraThumb(size: 44, radius: 22, baraSize: 56, offset: const Offset(-6, -2), tone: f.$2, outfit: f.$3),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(f.$1, style: BaraText.subb),
                          Text(f.$4, style: BaraText.num(BaraText.cap.copyWith(color: BaraColors.text2))),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      _CheerButton(
                        name: f.$1,
                        on: cheered.contains(f.$1),
                        burstKey: _last == f.$1 ? _burst : null,
                        onTap: () => _cheer(f.$1),
                      ),
                    ]),
                  ),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: BaraButton('Invite a friend with a link', kind: BtnKind.outline, icon: 'share', onTap: _invite),
          ),
        ]),
      ),
    );
  }
}

class _CheerButton extends StatelessWidget {
  const _CheerButton({required this.name, required this.on, required this.burstKey, required this.onTap});
  final String name;
  final bool on;
  final int? burstKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? const Color(0xFF3F4C33) : BaraColors.espresso;
    return Semantics(
      label: on ? 'You cheered $name today' : 'Send a cheer to $name',
      child: PressScale(
        onTap: onTap,
        // 36 pt pill, 44 pt touch area.
        child: ExcludeSemantics(
          child: Container(
            height: 44,
            alignment: Alignment.center,
            child: Stack(clipBehavior: Clip.none, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: on ? BaraColors.sageSoft : BaraColors.peach, borderRadius: BorderRadius.circular(12)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: Stack(children: [
                      _SwapIcon(show: !on, child: BaraIcon('heart', size: 16, weight: 2.2, color: fg)),
                      _SwapIcon(show: on, child: BaraIcon('check', size: 16, weight: 2.6, color: fg)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Text(on ? 'Cheered' : 'Cheer', style: BaraText.button.copyWith(fontSize: 15, color: fg)),
                ]),
              ),
              if (on && burstKey != null) Positioned.fill(child: CheerBurst(key: ValueKey(burstKey), center: const Offset(22, 18))),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Icon swap (`.swap`): out-going icon fades and shrinks to .25, the new one scales in.
class _SwapIcon extends StatelessWidget {
  const _SwapIcon({required this.show, required this.child});
  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = BaraMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 220);
    const c = Cubic(.2, 0, 0, 1);
    return AnimatedOpacity(
      opacity: show ? 1 : 0,
      duration: d,
      curve: c,
      child: AnimatedScale(scale: show ? 1 : .25, duration: d, curve: c, child: child),
    );
  }
}
