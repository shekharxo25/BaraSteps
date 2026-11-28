import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 36 · Character detail. Source: D36-CharacterDetail.dc.html on the canvas.
///
/// Shows the friend tapped on D35 ([DLocal.viewingFriend]); Mochi on the
/// canvas.
class D36CharacterDetail extends StatefulWidget {
  const D36CharacterDetail({super.key});

  @override
  State<D36CharacterDetail> createState() => _D36CharacterDetailState();
}

class _D36CharacterDetailState extends State<D36CharacterDetail> {
  static const _moods = [(BaraPose.idle, 'Calm'), (BaraPose.walking, 'Walking'), (BaraPose.celebrating, 'Happy')];

  final DFriend _f = DFriend.byName(DLocal.viewingFriend);
  BaraPose _mood = BaraPose.idle;
  late bool _chosen = DLocal.companion.value == _f.name;
  int _n = 0;

  /// Walks with this friend (Bara takes their colour) and says so, with
  /// Undo to go back to the previous look.
  void _choose() {
    setState(() {
      _chosen = true;
      _n++;
    });
    DLocal.walkWith(context, _f, onUndo: () {
      if (mounted) {
        setState(() {
          _chosen = false;
          _n++;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pose = _chosen ? BaraPose.celebrating : _mood;
    final f = _f;
    // Per-tap feedback stays quick.
    const quick = Duration(milliseconds: 200);
    return BaraScreen(
      child: Stack(children: [
        // Stage, 400 pt.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 400,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(color: Color(0xFFF7EDE1), borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
            child: Stack(children: [
              Positioned(left: 0, right: 0, bottom: 0, child: Opacity(opacity: .9, child: DScene(env: f.scene, width: 390, height: 220))),
              Positioned(
                left: 65,
                bottom: 16,
                child: Enter(
                  key: ValueKey(_n),
                  kind: EnterKind.enter,
                  duration: quick,
                  alignment: Alignment.bottomCenter,
                  child: BaraArt(
                    pose: pose,
                    tone: f.tone,
                    outfit: f.outfit,
                    size: 260,
                    semanticLabel: '${f.name}, ${switch (pose) { BaraPose.walking => 'walking', BaraPose.celebrating => 'happy', _ => 'calm' }}',
                  ),
                ),
              ),
            ]),
          ),
        ),
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: BaraGeo.safeTop),
            DNav(
              leading: DRoundBtn(icon: 'back', label: 'Back to friends', onTap: () => Nav.back(context, fallback: 'D35')),
              trailing: DRoundBtn(
                icon: 'share',
                iconSize: 20,
                label: 'Share ${f.name}',
                onTap: () => showBaraToast(context, '${f.name}’s card is ready to share', icon: 'share'),
              ),
            ),
            const SizedBox(height: 296),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: Semantics(header: true, child: Text(f.name, style: BaraText.t1))),
                    const SizedBox(width: 8),
                    Text(f.set, style: BaraText.num(BaraText.cap).copyWith(color: BaraColors.text2)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(f.bio, style: BaraText.call.copyWith(color: BaraColors.text2)),
                const SizedBox(height: 12),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final t in f.tags) BaraTag(t)]),
                const SizedBox(height: 16),
                BaraGroup(children: [
                  BaraRow(
                    leading: const _Ico('check', BaraColors.sageSoft, BaraColors.sageInk, weight: 2.4),
                    title: f.unlock,
                    subtitle: f.joined,
                  ),
                  BaraRow(
                    leading: const _Ico('sparkle', BaraColors.peachSoft, BaraColors.caramelInk),
                    title: f.cheer,
                    subtitle: 'How ${f.name} cheers you on',
                  ),
                ]),
                const SizedBox(height: 8),
                Semantics(
                  label: 'Preview mood',
                  child: Row(children: [
                    for (var i = 0; i < _moods.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      DChip(
                        _moods[i].$2,
                        on: _mood == _moods[i].$1,
                        onTap: () => setState(() {
                          _mood = _moods[i].$1;
                          _n++;
                        }),
                      ),
                    ],
                  ]),
                ),
              ]),
            ),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomCta(children: [
            AnimatedSwitcher(
              duration: BaraMotion.reduced(context) ? Duration.zero : quick,
              child: _chosen
                  ? DBtn(
                      key: const ValueKey('chosen'),
                      label: '${f.name} is walking with you',
                      icon: 'check',
                      iconSize: 18,
                      iconWeight: 2.6,
                      bg: BaraColors.peach,
                      fg: BaraColors.espresso,
                      status: true,
                    )
                  : DBtn(key: const ValueKey('choose'), label: 'Walk with ${f.name}', onTap: _choose),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Ico extends StatelessWidget {
  const _Ico(this.icon, this.bg, this.fg, {this.weight = 1.8});
  final String icon;
  final Color bg;
  final Color fg;
  final double weight;

  @override
  Widget build(BuildContext context) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
        alignment: Alignment.center,
        child: BaraIcon(icon, size: 18, color: fg, weight: weight),
      );
}
