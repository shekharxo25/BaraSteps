import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 18 · Activity detail. Source: B18-ActivityDetail.dc.html on the canvas.
class B18ActivityDetail extends StatelessWidget {
  const B18ActivityDetail({super.key});

  static const _walks = Color(0xFFC87539);
  static const _other = Color(0xFF8B492A);
  static const _everyday = Color(0xFFE9C9A8);

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return BaraScreen(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: BaraGeo.safeTop),
        NavBar(
          title: 'Thursday 20 November',
          backLabel: 'Back to history',
          onBack: () => Nav.back(context, fallback: 'C24'),
          trailing: IconBtn(icon: 'share', size: 20, label: 'Share day', onTap: () => shareToast(context, 'Your day card')),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const BaraTag('Goal reached, 141%', icon: 'check', bg: BaraColors.sageSoft, fg: Color(0xFF3F4C33)),
                    const SizedBox(height: 8),
                    Text('11,240', style: BaraText.heroNum),
                    Text('steps', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                  ]),
                ),
                Transform.translate(
                  offset: const Offset(8, 0),
                  child: BaraArt(pose: BaraPose.goal, tone: app.tone, outfit: app.outfit, size: 112),
                ),
              ]),
              const SizedBox(height: 18),
              Semantics(
                label: 'Breakdown: morning walk 4,820, lunch loop 2,310, everyday steps 4,110',
                image: true,
                child: GrowTo(
                  value: 1,
                  delay: const Duration(milliseconds: 200),
                  builder: (t) => Transform(
                    alignment: Alignment.centerLeft,
                    transform: Matrix4.diagonal3Values(t, 1, 1),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: const SizedBox(
                        height: 14,
                        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Expanded(flex: 4820, child: ColoredBox(color: _walks)),
                          SizedBox(width: 2),
                          Expanded(flex: 2310, child: ColoredBox(color: _other)),
                          SizedBox(width: 2),
                          Expanded(flex: 4110, child: ColoredBox(color: _everyday)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Wraps onto a second line at large text sizes.
              const Wrap(spacing: 16, runSpacing: 6, children: [
                _Legend(_walks, 'Walks with Bara'),
                _Legend(_other, 'Other walks'),
                _Legend(_everyday, 'Everyday steps'),
              ]),
              const SizedBox(height: 20),
              const SecLabel('Timeline', padding: EdgeInsets.only(bottom: 8)),
              BaraGroup(children: [
                _TimelineRow(
                  time: '7:12',
                  color: _walks,
                  title: 'Morning walk with Bara',
                  sub: '46 min, 3.6 km',
                  steps: '4,820',
                  onTap: () => Nav.push(context, 'B17'),
                ),
                const _TimelineRow(time: '12:30', color: _other, title: 'Lunch loop', sub: '22 min, from Apple Watch', steps: '2,310'),
                const _TimelineRow(time: 'All day', color: _everyday, title: 'Everyday steps', sub: 'Errands, stairs, pottering', steps: '4,110'),
              ]),
              const SizedBox(height: 16),
              const Row(children: [
                Expanded(child: _Tile('Distance', '8.3 km')),
                SizedBox(width: 8),
                Expanded(child: _Tile('Walking time', '1 h 52')),
                SizedBox(width: 8),
                Expanded(child: _Tile('Active hours', '11 / 16')),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: BaraText.cap),
      ]);
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.time, required this.color, required this.title, required this.sub, required this.steps, this.onTap});
  final String time;
  final Color color;
  final String title;
  final String sub;
  final String steps;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => BaraRow(
        leading: Row(mainAxisSize: MainAxisSize.min, children: [
          // 56 pt fits "All day" on one line; scales down at large text.
          SizedBox(
            width: 56,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(time, maxLines: 1, style: BaraText.num(BaraText.fn.copyWith(color: BaraColors.text2))),
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 4, height: 36, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        ]),
        title: title,
        titleStyle: BaraText.subb,
        subtitle: sub,
        trailing: Text(steps, style: BaraText.num(BaraText.sub)),
        onTap: onTap,
        semanticLabel: '$time, $title, $sub, $steps steps',
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => BaraTile(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: BaraText.cap.copyWith(color: BaraColors.text2), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: BaraText.num(BaraText.t3), maxLines: 1)),
        ]),
      );
}
