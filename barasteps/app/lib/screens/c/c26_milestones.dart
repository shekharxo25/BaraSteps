import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 26 · Milestones. Source: C26-Milestones.dc.html on the canvas.
class C26Milestones extends StatelessWidget {
  const C26Milestones({super.key});

  @override
  Widget build(BuildContext context) {
    final earned = kMilestonesEarned;
    final all = kMilestones.length;
    return BaraScreen(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 34),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: BaraGeo.safeTop),
            const CNav(title: 'Milestones'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Semantics(
                  label: '$earned of $all earned',
                  excludeSemantics: true,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '$earned ', style: BaraText.bigNum),
                    TextSpan(text: 'of $all earned', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                  ])),
                ),
                SizedBox(width: 120, child: Track(value: earned / all, height: 8)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SecLabel('Almost there', padding: EdgeInsets.only(bottom: 8)),
                BaraGroup(children: [
                  const _Almost(icon: 'steps', title: 'One million steps', note: '712,480 of 1,000,000 (71%)', value: 1 - 34.4 / 119.4, delay: Duration(milliseconds: 200)),
                  const _Almost(icon: 'sun', title: 'Early bird', note: '7 of 10 walks before 8 am', value: 1 - 35.8 / 119.4, delay: Duration(milliseconds: 550)),
                ]),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SecLabel('Collection', padding: EdgeInsets.only(bottom: 10)),
                // One quick fade for the grid; no per-medal pop on every visit.
                Enter(
                  kind: EnterKind.fade,
                  duration: const Duration(milliseconds: 200),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var r = 0; r * 3 < all; r++) ...[
                      if (r > 0) const SizedBox(height: 16),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (var c = 0; c < 3; c++) ...[
                          if (c > 0) const SizedBox(width: 8),
                          Expanded(child: r * 3 + c < all ? _badge(context, kMilestones[r * 3 + c]) : const SizedBox()),
                        ],
                      ]),
                    ],
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      );
  }

  Widget _badge(BuildContext context, Milestone m) {
    final (icon, label, got) = (m.icon, m.label, m.earned);
    return CTap(
      tint: false,
      label: '$label, ${got ? 'earned' : 'not yet earned. ${m.howTo}'}',
      onTap: () => _open(context, m),
      child: Column(children: [
        _Medal(icon: icon, got: got),
        const SizedBox(height: 8),
        Text(label, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13, height: 16 / 13, color: got ? BaraColors.text : BaraColors.text3)),
      ]),
    );
  }

  void _open(BuildContext context, Milestone m) {
    final (icon, label, got) = (m.icon, m.label, m.earned);
    showBaraSheet<void>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Enter(kind: EnterKind.pop, delay: const Duration(milliseconds: 200), child: _Medal(icon: icon, got: got, size: 112)),
          const SizedBox(height: 16),
          Text(label, style: BaraText.t2, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            got ? 'Earned' : m.howTo,
            textAlign: TextAlign.center,
            style: BaraText.num(BaraText.sub).copyWith(color: got ? BaraColors.sageInk : BaraColors.text2),
          ),
          const SizedBox(height: 24),
          if (got) ...[
            BaraButton('Share', icon: 'share', onTap: () {
              Navigator.of(c).pop();
              cShare(context, '$label is ready to share');
            }),
            const SizedBox(height: 8),
          ],
          BaraButton('Done', kind: got ? BtnKind.text : BtnKind.primary, onTap: () => Navigator.of(c).pop()),
        ]),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal({required this.icon, required this.got, this.size = 76});
  final String icon;
  final bool got;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: got ? BaraColors.peach : null,
          border: Border.all(color: got ? BaraColors.caramel : const Color(0x2E29231F), width: (got ? 3 : 2) * size / 76),
        ),
        child: BaraIcon(icon, size: 30 * size / 76, color: got ? BaraColors.cocoa : BaraColors.disabledText),
      );
}

class _Almost extends StatelessWidget {
  const _Almost({required this.icon, required this.title, required this.note, required this.value, required this.delay});
  final String icon;
  final String title;
  final String note;
  final double value;
  final Duration delay;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$title, $note',
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(alignment: Alignment.center, children: [
                ProgressRing(value: value, size: 42, stroke: 4, delay: delay),
                BaraIcon(icon, size: 20, color: BaraColors.caramelInk),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: BaraText.subb),
                Text(note, style: BaraText.num(capC2)),
              ]),
            ),
          ]),
        ),
      );
}
