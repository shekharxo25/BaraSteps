import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 35 · Character collection. Source: D35-Friends.dc.html on the canvas.
class D35Friends extends StatelessWidget {
  const D35Friends({super.key});

  static const _sets = [
    _Set('Meadow friends', 'Complete', BaraColors.sageSoft, Color(0xFF3F4C33), [
      _Friend('Bara', BaraTone.caramel, BaraOutfit.none),
      _Friend('Mochi', BaraTone.oat, BaraOutfit.scarf),
      _Friend('Cocoa', BaraTone.mocha, BaraOutfit.beanie),
      _Friend('Yuzu', BaraTone.honey, BaraOutfit.sunhat),
    ]),
    _Set('Onsen friends', '1 of 4', BaraColors.peachSoft, BaraColors.cocoa, [
      _Friend('Pebble', BaraTone.mocha, BaraOutfit.backpack),
      _Friend.locked(),
      _Friend.locked(),
      _Friend.locked(),
    ]),
    _Set('Moonlight friends', 'Premium', BaraColors.espresso, BaraColors.vanilla, [
      _Friend.locked(premium: true),
      _Friend.locked(premium: true),
      _Friend.locked(premium: true),
      _Friend.locked(premium: true),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return BaraScreen(
      tab: 'bara',
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 110),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const CollectionHeader(index: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '5', style: BaraText.num(BaraText.subb)),
                  const TextSpan(text: ' of 12 friends'),
                ]),
                style: BaraText.subb,
                softWrap: false,
              ),
              const SizedBox(width: 12),
              const Expanded(child: Track(value: .42, height: 8)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: ValueListenableBuilder<String>(
              valueListenable: DLocal.companion,
              // One quick fade for the whole collection; no per-tile pop on
              // every visit.
              builder: (context, companion, _) => Enter(
                kind: EnterKind.fade,
                duration: const Duration(milliseconds: 200),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final s in _sets) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 10, 2, 8),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Semantics(header: true, child: Text(s.title, style: BaraText.hl)),
                      BaraTag(s.tag, bg: s.tagBg, fg: s.tagFg),
                    ]),
                  ),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (var i = 0; i < s.items.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _FriendTile(s.items[i], selected: s.items[i].name == companion)),
                    ],
                  ]),
                ],
              ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Set {
  const _Set(this.title, this.tag, this.tagBg, this.tagFg, this.items);
  final String title;
  final String tag;
  final Color tagBg;
  final Color tagFg;
  final List<_Friend> items;
}

class _Friend {
  const _Friend(this.name, this.tone, this.outfit) : premium = false;
  const _Friend.locked({this.premium = false})
      : name = '?',
        tone = BaraTone.locked,
        outfit = BaraOutfit.none;
  final String name;
  final BaraTone tone;
  final BaraOutfit outfit;
  final bool premium;
  bool get locked => tone == BaraTone.locked;
}

class _FriendTile extends StatelessWidget {
  const _FriendTile(this.f, {required this.selected});
  final _Friend f;
  final bool selected;

  void _open(BuildContext context) {
    if (!f.locked) {
      // D36 shows the friend that was tapped.
      DLocal.viewingFriend = f.name;
      Nav.push(context, 'D36');
    } else if (f.premium) {
      Nav.push(context, 'E46');
    } else {
      showBaraToast(context, 'Walk the hot springs to find them', icon: 'map');
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = f.locked ? 'Locked friend${f.premium ? ', Premium' : ''}' : '${f.name}${selected ? ', walking with you now' : ''}';
    return PressScale(
      onTap: () => _open(context),
      semanticLabel: label,
      child: ExcludeSemantics(
        child: Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 82,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: f.locked ? const Color(0xFFF4EBE0) : BaraColors.peachSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? BaraColors.espresso : const Color(0x00000000), width: 2),
            ),
            child: Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned.fill(
                child: OverflowBox(
                  alignment: Alignment.bottomCenter,
                  maxWidth: 84,
                  maxHeight: 84,
                  child: BaraArt(pose: BaraPose.idle, tone: f.tone, outfit: f.outfit, size: 84),
                ),
              ),
              if (f.locked)
                Positioned(right: 6, top: 6, child: BaraIcon(f.premium ? 'crown' : 'lock', size: 14, weight: 2.2, color: BaraColors.text3)),
            ]),
          ),
          const SizedBox(height: 4),
          Text(
            f.name,
            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13, height: 16 / 13, color: f.locked ? BaraColors.text3 : BaraColors.text),
          ),
        ]),
      ),
    );
  }
}
