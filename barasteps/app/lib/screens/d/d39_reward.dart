
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 39 · Reward reveal. Source: D39-Reward.dc.html on the canvas.
class D39Reward extends StatefulWidget {
  const D39Reward({super.key});

  @override
  State<D39Reward> createState() => _D39RewardState();
}

class _D39RewardState extends State<D39Reward> {
  static const _blush = Color(0xFFE9C9A8);
  bool _open = false;

  /// Pebble walks with you (Bara takes Pebble's colour); the toast on the
  /// collection says so and offers Undo.
  void _walkWithPebble() {
    DLocal.walkWith(context, DFriend.byName('Pebble'));
    Nav.go(context, 'D35');
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    return BaraScreen(
      background: BaraColors.espresso,
      lightStatus: true,
      child: Stack(children: [
        // Scrolls at large text sizes; the bottom padding clears the buttons.
        SingleChildScrollView(
          padding: EdgeInsets.only(bottom: open ? 170 : 34),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          DNav(
            trailing: DRoundBtn(
              icon: 'close',
              iconSize: 20,
              label: 'Close',
              bg: const Color(0x24FFF5E9),
              fg: BaraColors.vanilla,
              border: false,
              onTap: () => Nav.back(context, fallback: 'D35'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Semantics(
              liveRegion: true,
              child: Column(children: [
                Text(open ? 'Meet Pebble' : 'Someone is waiting…', textAlign: TextAlign.center, style: BaraText.t1.copyWith(color: BaraColors.vanilla)),
                const SizedBox(height: 4),
                Text(open ? 'A new friend joined you' : 'You reached Steam Valley', textAlign: TextAlign.center, style: BaraText.sub.copyWith(color: _blush)),
              ]),
            ),
          ),
          const SizedBox(height: 26),
          Center(child: _Disc(open: open, onTap: () => setState(() => _open = true))),
          if (!open)
            Padding(
              padding: const EdgeInsets.only(top: 28),
              child: Text('Tap to say hello', textAlign: TextAlign.center, style: BaraText.call.copyWith(color: _blush)),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Enter.step(
                5,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0x14FFF5E9), borderRadius: BorderRadius.circular(20)),
                  child: Column(children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        const BaraIcon('pin', size: 20, color: _blush),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Found at Steam Valley', style: BaraText.sub.copyWith(color: BaraColors.vanilla))),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text('Onsen friends, 1 of 4', textAlign: TextAlign.right, style: BaraText.num(BaraText.fn).copyWith(color: _blush)),
                        ),
                      ]),
                    ),
                    Container(height: 1, color: const Color(0x1FFFF5E9)),
                    Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        const BaraIcon('hanger', size: 20, color: _blush),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Trail backpack added to your wardrobe', style: BaraText.sub.copyWith(color: BaraColors.vanilla))),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
        ]),
        ),
        if (open)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomCta(children: [
              DBtn(label: 'Walk with Pebble', bg: BaraColors.vanilla, fg: BaraColors.espresso, onTap: _walkWithPebble),
              DBtn(label: 'Maybe later', height: 44, bg: const Color(0x00000000), fg: BaraColors.peach, onTap: () => Nav.go(context, 'D35')),
            ]),
          ),
      ]),
    );
  }
}

/// The 300 pt reveal disc: a spinning dashed ring around a silhouette that
/// pops into Pebble with a burst.
class _Disc extends StatelessWidget {
  const _Disc({required this.open, required this.onTap});
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ring = CustomPaint(
      painter: DashedCirclePainter(color: open ? const Color(0x598B492A) : const Color(0x40FFF5E9)),
    );
    final bara = BaraArt(
      key: ValueKey(open),
      pose: open ? BaraPose.celebrating : BaraPose.idle,
      tone: open ? BaraTone.mocha : BaraTone.locked,
      outfit: open ? BaraOutfit.backpack : BaraOutfit.none,
      size: 250,
      semanticLabel: open ? 'Pebble, celebrating' : 'A friend, still hidden',
    );
    return PressScale(
      onTap: open ? null : onTap,
      semanticLabel: open ? 'Pebble, celebrating' : 'Reveal your new friend',
      enabled: !open,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 300,
        height: 300,
        decoration: BoxDecoration(color: open ? BaraColors.peach : const Color(0x14FFF5E9), shape: BoxShape.circle),
        child: ExcludeSemantics(
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 24,
              top: 24,
              right: 24,
              bottom: 24,
              child: ring,
            ),
            if (open) const Positioned(left: 150, top: 150, width: 0, height: 0, child: Burst()),
            Positioned(
              left: 25,
              bottom: 22,
              child: open ? Enter(key: const ValueKey('pop'), kind: EnterKind.pop, child: bara) : bara,
            ),
          ]),
        ),
      ),
    );
  }
}
