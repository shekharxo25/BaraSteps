import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 17 · Walk completed. Source: B17-WalkDone.dc.html on the canvas.
class B17WalkDone extends StatefulWidget {
  const B17WalkDone({super.key});

  @override
  State<B17WalkDone> createState() => _B17WalkDoneState();
}

class _B17WalkDoneState extends State<B17WalkDone> {
  String _feel = 'right';

  /// True once the user has picked a feeling; shows Bara's short thanks.
  bool _noted = false;

  static const _feels = [('easy', 'Easy'), ('right', 'Just right'), ('tough', 'Tough')];
  static const _thanks = {
    'easy': 'Thanks, noted. Nice and breezy.',
    'right': 'Thanks, noted. Bara’s favourite pace too.',
    'tough': 'Thanks, noted. Bara will keep the next one gentle.',
  };

  void _pick(String id) => setState(() {
        _feel = id;
        _noted = true;
      });

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return BaraScreen(
      child: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(
            title: 'Walk saved',
            showBack: false,
            trailing: IconBtn(icon: 'share', size: 20, label: 'Share walk', onTap: () => shareToast(context, 'Your walk card')),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                PrintReveal(
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: BaraShadows.sh1),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Container(
                        height: 200,
                        color: BaraColors.bg2,
                        child: Stack(children: [
                          const Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.meadow, width: 350, height: 170)),
                          Positioned(left: 100, bottom: 6, child: BaraArt(pose: BaraPose.celebrating, tone: app.tone, outfit: app.outfit, size: 164)),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Text('This morning, 7:12 to 7:58', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                          const SizedBox(height: 2),
                          Semantics(header: true, child: Text('Lovely walk, ${app.name}', style: BaraText.t2)),
                          const SizedBox(height: 16),
                          const Row(children: [
                            Expanded(child: _Metric('Time', '46:10', a11y: 'Time, 46 minutes 10 seconds')),
                            SizedBox(width: 12),
                            Expanded(child: _Metric('Steps', '4,820')),
                          ]),
                          const SizedBox(height: 14),
                          const Row(children: [
                            Expanded(child: _Metric('Distance', '3.6 km', a11y: 'Distance, 3.6 kilometres')),
                            SizedBox(width: 12),
                            Expanded(child: _Metric('Average pace', '12:50 /km', a11y: 'Average pace, 12 minutes 50 seconds per kilometre')),
                          ]),
                        ]),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                Enter.step(
                  8,
                  BaraGroup(children: [
                    BaraRow(
                      leading: const IconWell('map'),
                      title: '+4,820 steps on Hot Spring Trail',
                      subtitle: 'Lantern Bath is next',
                      chevron: true,
                      semanticLabel: 'Plus 4,820 steps on Hot Spring Trail. Lantern Bath is next',
                      onTap: () => Nav.push(context, 'D33'),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(children: [
                        const IconWell('flag'),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            const Text('60% of today’s goal before 8 am', style: BaraText.sub),
                            const SizedBox(height: 6),
                            ExcludeSemantics(child: Track(value: .6, height: 6)),
                          ]),
                        ),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                const Text('How did it feel?', style: BaraText.subb),
                // 6 pt: the chips' 44 pt touch boxes add 4 pt above the 36 pt chip.
                const SizedBox(height: 6),
                Semantics(
                  label: 'How did the walk feel',
                  explicitChildNodes: true,
                  child: Row(children: [
                    for (var i = 0; i < _feels.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChipBox(
                          label: _feels[i].$2,
                          on: _feel == _feels[i].$1,
                          onTap: () => _pick(_feels[i].$1),
                        ),
                      ),
                    ],
                  ]),
                ),
                // Light acknowledgement under the chips; the pick stays visible.
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 28),
                  child: Semantics(
                    liveRegion: true,
                    child: _noted
                        ? Enter(
                            key: ValueKey(_feel),
                            kind: EnterKind.fade,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(children: [
                                const BaraIcon('check', size: 16, weight: 2.4, color: BaraColors.sageInk),
                                const SizedBox(width: 6),
                                Expanded(child: Text(_thanks[_feel]!, style: BaraText.fn.copyWith(fontWeight: FontWeight.w500, color: BaraColors.sageInk))),
                              ]),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ]),
            ),
          ),
        ]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomCta(children: [BaraButton('Done', onTap: () => Nav.go(context, 'B11'))]),
        ),
      ]),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, {this.a11y});
  final String label;
  final String value;
  final String? a11y;

  @override
  Widget build(BuildContext context) => Semantics(
        label: a11y ?? '$label, $value',
        excludeSemantics: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: BaraText.cap.copyWith(color: BaraColors.text2)),
          Text(value, style: BaraText.num(BaraText.t3)),
        ]),
      );
}
