import 'package:flutter/material.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 07 · Personal profile. Source: A07-Profile.dc.html on the canvas.
/// Bara greets the name as it is typed; motivations are optional toggles.
class A07Profile extends StatefulWidget {
  const A07Profile({super.key});

  @override
  State<A07Profile> createState() => _A07ProfileState();
}

class _A07ProfileState extends State<A07Profile> {
  static const _reasons = [
    ('head', 'Clear my head'),
    ('energy', 'Feel more energetic'),
    ('explore', 'Explore nearby'),
    ('habit', 'Build a habit'),
    ('friends', 'Time with friends'),
    ('dog', 'Walk the dog'),
  ];

  final _ctrl = TextEditingController();
  final Set<String> _picked = {'head', 'explore'};
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      _seeded = true;
      _ctrl.text = context.appRead.name;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _continue() {
    context.appRead.setName(_ctrl.text);
    FocusScope.of(context).unfocus();
    Nav.push(context, 'A08');
  }

  @override
  Widget build(BuildContext context) {
    final name = _ctrl.text.trim();
    final greet = name.isNotEmpty ? 'Nice to meet you, $name!' : 'Hello there! What’s your name?';

    return BaraScreen(
      child: OnbPage(
        bottom: BottomCta(children: [BaraButton('Continue', onTap: _continue)]),
        children: [
          const OnbNav(step: 4, back: 'A06'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              // Bara sits 10 pt into the left margin.
              SizedBox(
                width: 110,
                height: 120,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: -10, top: 0, child: BaraArt(pose: name.isNotEmpty ? BaraPose.encouraging : BaraPose.thinking, size: 120)),
                ]),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 62),
                  child: Enter(
                    kind: EnterKind.pop,
                    delay: const Duration(milliseconds: 250),
                    duration: const Duration(milliseconds: 460),
                    alignment: const Alignment(-.8, 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: const BoxDecoration(
                        color: BaraColors.elevated,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomRight: Radius.circular(18),
                          bottomLeft: Radius.circular(6),
                        ),
                        boxShadow: BaraShadows.sh1,
                      ),
                      child: Semantics(liveRegion: true, child: Text(greet, style: BaraText.sub.copyWith(fontWeight: FontWeight.w500))),
                    ),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('What should\nBara call you?', style: BaraText.t1),
              const SizedBox(height: 20),
              const ExcludeSemantics(child: Text('Name or nickname', style: BaraText.sec)),
              const SizedBox(height: 8),
              FieldBox(children: [
                Expanded(
                  child: Semantics(
                    label: 'Name or nickname',
                    child: TextField(
                      controller: _ctrl,
                      maxLength: 20,
                      buildCounter: onbNoCounter,
                      autofillHints: const [AutofillHints.givenName],
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      style: onbFieldStyle,
                      cursorColor: BaraColors.espresso,
                      decoration: onbDecoration('Your name'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Text('Only you and friends you add will see it.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'What gets you walking? '),
                  TextSpan(text: 'Optional', style: BaraText.hl.copyWith(color: BaraColors.text2, fontWeight: FontWeight.w400)),
                ]),
                style: BaraText.hl,
              ),
              const SizedBox(height: 4),
              Text('Bara picks encouragement that suits you. Choose any.', style: BaraText.fn.copyWith(color: BaraColors.text2)),
              const SizedBox(height: 14),
              // Chips draw at 36 pt but sit in 44 pt rows so the whole row
              // height is tappable; runSpacing 0 keeps the visual 8 pt gap.
              Wrap(spacing: 8, runSpacing: 0, children: [
                for (final (id, label) in _reasons)
                  _ChipHit(
                    onTap: () => setState(() => _picked.contains(id) ? _picked.remove(id) : _picked.add(id)),
                    child: Semantics(
                      toggled: _picked.contains(id),
                      child: BaraChip(
                        label,
                        on: _picked.contains(id),
                        onTap: () => setState(() => _picked.contains(id) ? _picked.remove(id) : _picked.add(id)),
                      ),
                    ),
                  ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Pads a 36 pt chip to a 44 pt tall touch target without changing how it
/// looks. Taps on the chip itself still get its own press feedback.
class _ChipHit extends StatelessWidget {
  const _ChipHit({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: SizedBox(height: 44, child: Center(widthFactor: 1, child: child)),
      );
}
