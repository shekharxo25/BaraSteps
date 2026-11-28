import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// How a purchase ends. The store build gets this from StoreKit; the preview
/// lets designers pick it (long-press the buy button).
enum _Outcome {
  success('Goes through'),
  cancelled('Cancelled by the user'),
  failed('Fails (App Store unreachable)');

  const _Outcome(this.label);
  final String label;
}

/// 46 · BaraSteps Premium. Source: E46-Premium.dc.html on the canvas.
class E46Premium extends StatefulWidget {
  const E46Premium({super.key});

  @override
  State<E46Premium> createState() => _E46PremiumState();
}

class _E46PremiumState extends State<E46Premium> {
  String _plan = 'year';
  bool _pending = false;
  bool _restoring = false;

  /// Preview only: what the next purchase does. Resets to success after one try.
  _Outcome _next = _Outcome.success;

  static const _rows = [
    ('Steps, goals, recaps', 'Yes', 'Yes'),
    ('Journeys', '2', 'All'),
    ('Friends to collect', '8', '12'),
    ('Per-day goals and deeper insights', '–', 'Yes'),
  ];

  static const _plans = [
    ('year', 'Yearly', r'$29.99', r'$2.50 a month', true),
    ('month', 'Monthly', r'$4.99', 'per month', false),
  ];

  static const _renews = 'Renews automatically unless cancelled at least 24 hours before the period ends. Cancel any time in Settings.';

  /// Asks the App Store for the selected plan. Success is the normal path; a
  /// cancelled App Store sheet returns quietly; a failure says nothing was
  /// charged and offers Retry.
  Future<void> _buy() async {
    if (_pending) return;
    final outcome = _next;
    _next = _Outcome.success;
    setState(() => _pending = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _pending = false);
    switch (outcome) {
      case _Outcome.cancelled:
        return;
      case _Outcome.failed:
        showBaraToast(context, 'Couldn’t reach the App Store. Nothing was charged.', icon: 'info', action: 'Retry', onAction: _buy, bottom: 200);
        return;
      case _Outcome.success:
        break;
    }
    context.appRead.setPremium(true);
    await showBaraSheet<void>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const BaraArt(pose: BaraPose.celebrating, tone: BaraTone.oat, outfit: BaraOutfit.scarf, size: 140),
          Text('Welcome to Premium', style: BaraText.t2, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('The Moonlight collection is open. Bara packed a scarf.', style: BaraText.sub.copyWith(color: BaraColors.text2), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          BaraButton('See the Moonlight collection', onTap: () => Navigator.of(c).pop()),
        ]),
      ),
    );
    if (mounted) Nav.replace(context, 'E47');
  }

  /// Preview only: choose how the next purchase ends.
  Future<void> _pickOutcome() async {
    final v = await showBaraSheet<_Outcome>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Preview: next purchase', style: BaraText.t2),
          const SizedBox(height: 14),
          BaraGroup(children: [
            for (final o in _Outcome.values)
              BaraRow(
                minHeight: 48,
                title: o.label,
                semanticLabel: o.label,
                trailing: o == _next ? const BaraIcon('check', size: 18, weight: 2.6, color: BaraColors.sageInk) : const SizedBox(width: 18),
                onTap: () => Navigator.of(c).pop(o),
              ),
          ]),
        ]),
      ),
    );
    if (v != null && mounted) setState(() => _next = v);
  }

  Future<void> _restore() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _restoring = false);
    showBaraToast(context, context.appRead.premium ? 'Purchases restored' : 'Nothing to restore on this Apple ID', icon: 'refresh', bottom: 200);
  }

  @override
  Widget build(BuildContext context) {
    final year = _plan == 'year';
    return BaraScreen(
      lightStatus: true,
      child: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 250,
          child: Container(
            color: const Color(0xFF3A322D),
            child: const Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned(left: 0, right: 0, bottom: 0, child: SceneArt(env: SceneEnv.lake, width: 390, height: 250)),
              Positioned(left: 24, bottom: -6, child: BaraArt(pose: BaraPose.resting, tone: BaraTone.oat, outfit: BaraOutfit.scarf, size: 150)),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: BaraGeo.safeTop,
          child: NavBar(
            showBack: false,
            trailing: GhostIconBtn(icon: 'close', iconSize: 20, label: 'Close', onTap: () => Nav.back(context, fallback: 'D31')),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: BaraGeo.safeTop + BaraGeo.navH + 110,
          bottom: 0,
          child: Enter.step(
            2,
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(color: BaraColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              // The CTA block sits below the scrolling content rather than over
              // it, so large text scrolls instead of sliding under the button.
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Semantics(header: true, child: Text('BaraSteps Premium', style: BaraText.t1)),
                      const SizedBox(height: 4),
                      Text('More places to wander and friends to meet. Step tracking is always free.', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                      const SizedBox(height: 12),
                      _table(),
                      const SizedBox(height: 16),
                      Semantics(
                        label: 'Choose a plan',
                        container: true,
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          for (var i = 0; i < _plans.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(child: _planCard(_plans[i])),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 34),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _pending
                        ? Semantics(
                            label: 'Purchase pending',
                            child: Container(
                              height: 54,
                              decoration: BoxDecoration(color: BaraColors.disabledBg, borderRadius: BorderRadius.circular(16)),
                              alignment: Alignment.center,
                              child: const _Spinner(),
                            ),
                          )
                        // Long-press is a preview-only way to try the
                        // cancelled and failed paths.
                        : GestureDetector(
                            onLongPress: _pickOutcome,
                            child: BaraButton(year ? 'Start 7-day free trial' : 'Subscribe monthly', onTap: _buy),
                          ),
                    const SizedBox(height: 6),
                    Text(
                      year ? 'Free for 7 days, then \$29.99 a year. $_renews' : '\$4.99 a month. $_renews',
                      textAlign: TextAlign.center,
                      style: BaraText.cap.copyWith(color: BaraColors.text2),
                    ),
                    Wrap(alignment: WrapAlignment.center, children: [
                      _SmallLink(
                        _restoring ? 'Restoring…' : 'Restore',
                        semanticLabel: _restoring ? 'Restoring purchases' : 'Restore purchases',
                        onTap: _restoring ? null : _restore,
                      ),
                      _SmallLink('Terms of Use', onTap: () => showLegalDoc(context, 'Terms of Use', bottom: 200)),
                      _SmallLink('Privacy Policy', onTap: () => showLegalDoc(context, 'Privacy Policy', bottom: 200)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _table() {
    final head = eText(12, weight: FontWeight.w600, height: 16, color: BaraColors.text2);
    return Table(
      columnWidths: const {0: FlexColumnWidth(), 1: FixedColumnWidth(56), 2: FixedColumnWidth(64)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Semantics(header: true, child: Text('What you get', style: head))),
          Semantics(header: true, child: Text('Free', textAlign: TextAlign.center, style: head)),
          Semantics(header: true, child: Text('Premium', textAlign: TextAlign.center, style: head.copyWith(fontWeight: FontWeight.w700, color: BaraColors.text))),
        ]),
        for (final r in _rows)
          TableRow(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: BaraColors.track))),
            children: [
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(r == _rows.first && context.app.streakOn ? 'Steps, goals, streaks, recaps' : r.$1, style: eText(14, height: 18))),
              Text(r.$2, textAlign: TextAlign.center, style: eText(13, height: 18, color: BaraColors.text2)),
              Text(r.$3, textAlign: TextAlign.center, style: eText(13, weight: FontWeight.w600, height: 18, color: BaraColors.sageInk)),
            ],
          ),
      ],
    );
  }

  Widget _planCard((String, String, String, String, bool) p) {
    final on = _plan == p.$1;
    final best = p.$5;
    // The recommended plan keeps a warm fill and its tag whether or not it is
    // selected; the selection itself is the espresso border.
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      label: '${p.$2}, ${p.$3}, ${p.$4}${best ? ', best value, save 50%' : ''}',
      child: PressScale(
        onTap: () => setState(() => _plan = p.$1),
        child: ExcludeSemantics(
          child: Stack(clipBehavior: Clip.none, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 84),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: best ? BaraColors.peachSoft : BaraColors.elevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: on ? BaraColors.espresso : (best ? const Color(0x66C87539) : BaraColors.sep), width: 2),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(best ? '${p.$2} · save 50%' : p.$2, style: eText(13, weight: FontWeight.w600, height: 16, color: best ? BaraColors.cocoa : BaraColors.text2)),
                Text(p.$3, style: eRound(19, height: 24)),
                Text(p.$4, style: eText(12, weight: FontWeight.w500, height: 15, color: BaraColors.text2)),
              ]),
            ),
            if (best) const Positioned(right: 8, top: -10, child: BaraTag('Best value', bg: BaraColors.espresso, fg: BaraColors.vanilla)),
          ]),
        ),
      ),
    );
  }
}

/// Footer link: 44 pt tall, 12 pt side padding so neighbours never share a
/// touch target.
class _SmallLink extends StatelessWidget {
  const _SmallLink(this.label, {required this.onTap, this.semanticLabel});
  final String label;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: semanticLabel ?? label,
        // 44 pt tall, only as wide as its label (plus 12 pt each side), so
        // the three links share one line.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              widthFactor: 1,
              child: ExcludeSemantics(
                child: Text(label, style: eText(13, weight: FontWeight.w600, height: 18, color: onTap == null ? BaraColors.text2 : BaraColors.caramelInk)),
              ),
            ),
          ),
        ),
      );
}

/// Small rotating arc shown while a purchase is pending.
class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => LoopBuilder(
        period: const Duration(milliseconds: 900),
        builder: (context, t, _) => Transform.rotate(
          angle: t * 6.283185,
          child: const SizedBox(width: 22, height: 22, child: CustomPaint(painter: _ArcPainter())),
        ),
      );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = BaraColors.disabledText;
    canvas.drawArc(Offset.zero & size, 0, 4.4, false, p);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => false;
}
