import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 37 · Outfit collection. Source: D37-Wardrobe.dc.html on the canvas.
class D37Wardrobe extends StatefulWidget {
  const D37Wardrobe({super.key});

  @override
  State<D37Wardrobe> createState() => _D37WardrobeState();
}

class _D37WardrobeState extends State<D37Wardrobe> {
  static const _all = [
    _Outfit(BaraOutfit.none, 'Sprout'),
    _Outfit(BaraOutfit.scarf, 'Sage scarf'),
    _Outfit(BaraOutfit.beanie, 'Caramel beanie'),
    _Outfit(BaraOutfit.sunhat, 'Straw sunhat'),
    _Outfit(BaraOutfit.backpack, 'Trail backpack'),
    _Outfit.locked('Rain poncho', 'Bamboo Grove'),
    _Outfit.locked('Paper lantern', 'Hot Spring Trail'),
    _Outfit.locked('Flower crown', 'the Spring challenge'),
    _Outfit.locked('Star cape', 'Premium', premium: true),
  ];

  static String _name(BaraOutfit o) => _all.firstWhere((x) => x.outfit == o).name;

  late BaraOutfit _eq;
  late BaraOutfit _prev;
  bool _toast = false;
  int _n = 0;
  Timer? _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_n == 0 && !_toast) {
      // What Bara is really wearing (the same look every other screen shows).
      _eq = context.appRead.outfit;
      _prev = _eq;
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _wear(BaraOutfit o) => context.appRead.setOutfit(o);

  void _pick(_Outfit o) {
    if (o.locked) {
      if (o.premium) {
        showLockedSheet(context, title: o.name, body: 'The Star cape comes with Premium.', premium: true);
      } else {
        showLockedSheet(context, title: o.name, body: '${o.name} comes from ${o.source}.');
      }
      return;
    }
    if (o.outfit == _eq) return;
    _t?.cancel();
    _t = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _toast = false);
    });
    setState(() {
      _prev = _eq;
      _eq = o.outfit!;
      _toast = true;
      _n++;
    });
    _wear(_eq);
  }

  void _undo() {
    _t?.cancel();
    setState(() {
      _eq = _prev;
      _toast = false;
      _n++;
    });
    _wear(_eq);
  }

  @override
  Widget build(BuildContext context) {
    final tone = context.app.tone;
    final eqName = _name(_eq);
    final owned = _all.where((o) => !o.locked).length;
    return BaraScreen(
      tab: 'bara',
      child: Stack(children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 110),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const CollectionHeader(index: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Container(
                height: 156,
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
                decoration: BoxDecoration(color: BaraColors.bg2, borderRadius: BorderRadius.circular(32)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  SizedBox(
                    width: 160,
                    height: 156,
                    child: OverflowBox(
                      alignment: Alignment.bottomCenter,
                      maxHeight: 160,
                      child: Enter(
                        key: ValueKey(_n),
                        kind: EnterKind.pop,
                        duration: const Duration(milliseconds: 480),
                        child: BaraArt(pose: BaraPose.idle, tone: tone, outfit: _eq, size: 160, semanticLabel: 'Bara wearing $eqName'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 28),
                      child: Semantics(
                        liveRegion: true,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          Text('Wearing', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                          Text(eqName, style: BaraText.t3),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(children: [
                              TextSpan(text: '$owned', style: BaraText.num(BaraText.fn)),
                              TextSpan(text: ' of ${_all.length} outfits'),
                            ]),
                            style: BaraText.fn.copyWith(color: BaraColors.text2),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(children: [
                for (var r = 0; r < 3; r++) ...[
                  if (r > 0) const SizedBox(height: 8),
                  Row(children: [
                    for (var c = 0; c < 3; c++) ...[
                      if (c > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _OutfitTile(
                          _all[r * 3 + c],
                          on: _all[r * 3 + c].outfit == _eq,
                          tone: tone,
                          onTap: () => _pick(_all[r * 3 + c]),
                        ),
                      ),
                    ],
                  ]),
                ],
              ]),
            ),
          ]),
        ),
        if (_toast)
          Positioned(
            left: 16,
            right: 16,
            bottom: 100,
            child: Enter(
              key: ValueKey('toast$_n'),
              kind: EnterKind.pop,
              duration: const Duration(milliseconds: 480),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                  decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(16), boxShadow: BaraShadows.sh2),
                  child: Row(children: [
                    Expanded(child: Text('Wearing $eqName', style: BaraText.sub.copyWith(fontWeight: FontWeight.w500, color: BaraColors.vanilla))),
                    const SizedBox(width: 10),
                    PressScale(
                      onTap: _undo,
                      semanticLabel: 'Undo',
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: const Color(0x1FFFF5E9), borderRadius: BorderRadius.circular(12)),
                        child: Text('Undo', style: BaraText.subb.copyWith(color: BaraColors.peach)),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _Outfit {
  const _Outfit(BaraOutfit this.outfit, this.name)
      : source = null,
        premium = false;
  const _Outfit.locked(this.name, this.source, {this.premium = false}) : outfit = null;
  final BaraOutfit? outfit;
  final String name;
  final String? source;
  final bool premium;
  bool get locked => outfit == null;
}

class _OutfitTile extends StatelessWidget {
  const _OutfitTile(this.o, {required this.on, required this.tone, required this.onTap});
  final _Outfit o;
  final bool on;
  final BaraTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = o.locked ? 'Locked: ${o.name}, from ${o.source}' : '${o.name}${on ? ', wearing' : ', tap to wear'}';
    return Semantics(
      toggled: o.locked ? null : on,
      child: PressScale(
        onTap: onTap,
        semanticLabel: label,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 118,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: o.locked ? const Color(0xFFF4EBE0) : BaraColors.peachSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: on ? BaraColors.espresso : const Color(0x00000000), width: 2),
            ),
            child: Stack(children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (!o.locked)
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          maxWidth: 116,
                          maxHeight: 116,
                          child: BaraArt(pose: BaraPose.idle, tone: tone, outfit: o.outfit!, size: 116),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 96, child: Center(child: BaraIcon('hanger', size: 34, color: BaraColors.disabledText))),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
                    child: Text(
                      o.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 12, height: 15 / 12, color: o.locked ? BaraColors.text3 : BaraColors.text),
                    ),
                  ),
                ]),
              ),
              if (on)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: BaraColors.espresso, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: const BaraIcon('check', size: 13, weight: 3, color: BaraColors.vanilla),
                  ),
                ),
              if (o.locked)
                Positioned(right: 8, top: 8, child: BaraIcon(o.premium ? 'crown' : 'lock', size: 14, weight: 2.2, color: BaraColors.text3)),
            ]),
          ),
        ),
      ),
    );
  }
}
