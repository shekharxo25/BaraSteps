import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 41 · Challenges. Source: E41-Challenges.dc.html on the canvas.
class E41Challenges extends StatefulWidget {
  const E41Challenges({super.key});

  @override
  State<E41Challenges> createState() => _E41ChallengesState();
}

class _E41ChallengesState extends State<E41Challenges> {
  int _seg = 1;

  void _pickSeg(int i) {
    if (i == _seg) return;
    setState(() => _seg = i);
    // Let the thumb slide before switching to Journeys (D31).
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) Nav.go(context, 'D31');
    });
  }

  @override
  Widget build(BuildContext context) => BaraScreen(
        tab: 'explore',
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 104),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: BaraGeo.safeTop),
            // Grows with large text instead of clipping the title.
            Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.centerLeft,
              child: Semantics(header: true, child: Text('Explore', style: BaraText.lt)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Semantics(label: 'Explore sections', child: BaraSeg(options: const ['Journeys', 'Challenges'], index: _seg, onChanged: _pickSeg)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SecLabel('In progress', padding: EdgeInsets.only(bottom: 8)),
                BaraCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => Nav.push(context, 'E43'),
                  semanticLabel: 'Hot Spring Week, 48 percent, 4 days left',
                  child: ExcludeSemantics(
                    child: Row(children: [
                      SizedBox(
                        width: 64,
                        height: 64,
                        child: Stack(children: [
                          const ProgressRing(value: .48, size: 64, stroke: 6),
                          Positioned(left: 0, right: 0, top: 22, child: Text('48%', textAlign: TextAlign.center, style: eRound(15, height: 20))),
                        ]),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Hot Spring Week', style: BaraText.hl),
                          Text('24,014 of 50,000 steps, 4 days left', style: BaraText.num(BaraText.fn.copyWith(color: BaraColors.text2))),
                        ]),
                      ),
                      const SizedBox(width: 14),
                      const EChevron(),
                    ]),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SecLabel('Join a challenge', padding: EdgeInsets.only(bottom: 8)),
                Enter.step(
                  2,
                  _ChallengeTile(
                    icon: 'calendar',
                    title: 'Weekend Wander',
                    body: '20,000 steps over the weekend. Starts in 2 days.',
                    tag: const BaraTag('Cosy mittens', icon: 'gift'),
                    onTap: () => Nav.push(context, 'E42'),
                  ),
                ),
                const SizedBox(height: 10),
                Enter.step(
                  3,
                  _ChallengeTile(
                    icon: 'users',
                    title: 'Team trail with friends',
                    body: 'Walk 100 km together this week. 4 friends in.',
                    tag: const BaraTag('Together', icon: 'users', bg: BaraColors.sageSoft, fg: Color(0xFF3F4C33)),
                    onTap: () => Nav.push(context, 'E45'),
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SecLabel('Completed', padding: EdgeInsets.only(bottom: 8)),
                BaraGroup(children: [
                  BaraRow(
                    leading: const IconWell('sun'),
                    title: 'Sunrise Strolls',
                    subtitle: 'Finished today, earned the straw sunhat',
                    trailing: const BaraIcon('check', size: 18, weight: 2.6, color: BaraColors.sageInk),
                    semanticLabel: 'Sunrise Strolls, finished today, earned the straw sunhat',
                    onTap: () => Nav.push(context, 'E44'),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      );
}

class _ChallengeTile extends StatelessWidget {
  const _ChallengeTile({required this.icon, required this.title, required this.body, required this.tag, required this.onTap});
  final String icon;
  final String title;
  final String body;
  final Widget tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BaraTile(
        onTap: onTap,
        semanticLabel: '$title. $body',
        child: ExcludeSemantics(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconWell(icon, size: 52, iconSize: 24, framed: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: BaraText.subb),
                Text(body, style: BaraText.fn.copyWith(color: BaraColors.text2)),
                const SizedBox(height: 6),
                tag,
              ]),
            ),
          ]),
        ),
      );
}
