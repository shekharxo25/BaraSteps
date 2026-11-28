import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 42 · Challenge detail. Source: E42-ChallengeDetail.dc.html on the canvas.
class E42ChallengeDetail extends StatefulWidget {
  const E42ChallengeDetail({super.key});

  @override
  State<E42ChallengeDetail> createState() => _E42ChallengeDetailState();
}

class _E42ChallengeDetailState extends State<E42ChallengeDetail> {
  bool _joined = false;

  Future<void> _invite() async {
    await Clipboard.setData(ClipboardData(text: inviteUrl('weekend-wander')));
    if (!mounted) return;
    showBaraToast(context, 'Invite link copied. Send it to a friend.', icon: 'share');
  }

  @override
  Widget build(BuildContext context) => BaraScreen(
        child: Stack(children: [
          // Seasonal scene header.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 330,
            child: Container(
              color: const Color(0xFFF6E6D2),
              child: Stack(clipBehavior: Clip.hardEdge, children: [
                const Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.orchard, width: 390, height: 260)),
                Positioned(
                  left: 110,
                  bottom: 24,
                  child: AnimatedSwitcher(
                    duration: BaraMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300),
                    child: BaraArt(key: ValueKey(_joined), pose: _joined ? BaraPose.celebrating : BaraPose.exploring, size: 180),
                  ),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: BaraGeo.safeTop,
            child: NavBar(
              backLabel: 'Back to challenges',
              onBack: () => Nav.back(context, fallback: 'E41'),
              trailing: EIconBtn(icon: 'share', iconSize: 20, label: 'Invite a friend to this challenge', onTap: _invite),
            ),
          ),
          // Sheet: the content scrolls above the docked CTA, never under it.
          Positioned(
            left: 0,
            right: 0,
            top: BaraGeo.safeTop + BaraGeo.navH + 192,
            bottom: 0,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(color: BaraColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Semantics(header: true, child: Text('Weekend Wander', style: BaraText.t1)),
                      const SizedBox(height: 4),
                      Text('Saturday 29 and Sunday 30 November', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                      const SizedBox(height: 14),
                      BaraGroup(children: [
                        _RuleRow(
                          icon: 'steps',
                          child: Text.rich(
                            TextSpan(style: BaraText.sub, children: [
                              const TextSpan(text: 'Walk '),
                              TextSpan(text: '20,000', style: BaraText.num(BaraText.sub.copyWith(fontWeight: FontWeight.w700))),
                              const TextSpan(text: ' steps across the two days'),
                            ]),
                          ),
                        ),
                        _RuleRow(icon: 'check', child: Text('Every step counts, walks and pottering alike', style: BaraText.sub)),
                        _RuleRow(
                          icon: 'gift',
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Reward: Cosy mittens', style: BaraText.sub),
                            Text('A wardrobe item for any friend', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                          ]),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      BaraTile(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        color: BaraColors.sageSoft,
                        borderColor: const Color(0x00000000),
                        child: Row(children: [
                          const BaraIcon('trend', size: 20, color: BaraColors.sageInk),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Last weekend you walked 14,946. About 10,000 a day does it, and you managed that on Sunday.',
                              style: BaraText.fn.copyWith(color: const Color(0xFF3F4C33)),
                            ),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
                BottomCta(children: [
                  if (_joined) ...[
                    Enter(
                      kind: EnterKind.toastUp,
                      child: Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(16)),
                          child: Row(children: [
                            const BaraIcon('check', size: 20, color: Color(0xFFAFC198)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text('You’re in. Bara will nudge you on Saturday morning.', style: BaraText.sub.copyWith(fontWeight: FontWeight.w500, color: BaraColors.vanilla)),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    BaraButton('Back to challenges', kind: BtnKind.outline, onTap: () => Nav.back(context, fallback: 'E41')),
                  ] else
                    BaraButton('Join challenge', onTap: () => setState(() => _joined = true)),
                ]),
              ]),
            ),
          ),
        ]),
      );
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.icon, required this.child});
  final String icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          IconWell(icon),
          const SizedBox(width: 12),
          Expanded(child: child),
        ]),
      );
}
