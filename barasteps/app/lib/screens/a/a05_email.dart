import 'package:flutter/material.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 05 · Email entry. Source: A05-Email.dc.html on the canvas.
/// Live validation: neutral while typing, a check and "Looks good." when
/// valid, an error border, message and shake when sent incomplete.
class A05Email extends StatefulWidget {
  const A05Email({super.key});

  @override
  State<A05Email> createState() => _A05EmailState();
}

class _A05EmailState extends State<A05Email> {
  static final _valid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  final _ctrl = TextEditingController(text: 'maya.walks@example.com');
  final _focus = FocusNode();
  bool _tried = false;
  int _tries = 0;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      _seeded = true;
      _ctrl.text = onbEmail(context.appRead);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  // Autofill and paste often add a trailing space; validate what we send.
  bool get _isValid => _valid.hasMatch(_ctrl.text.trim());

  void _submit() {
    if (_isValid) {
      final email = _ctrl.text.trim();
      context.appRead.update((s) => s.email = email);
      _focus.unfocus();
      Nav.push(context, 'A06');
      return;
    }
    setState(() {
      _tried = true;
      _tries++;
    });
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final email = _ctrl.text.trim();
    final valid = _isValid;
    final showErr = _tried && !valid && email.isNotEmpty;
    // Tapping Send code on an empty field explains what is missing.
    final showEmpty = _tried && email.isEmpty;
    final tone = showErr ? FieldTone.error : (valid ? FieldTone.ok : FieldTone.focus);
    final msg = showErr
        ? 'That doesn’t look complete yet. Is the ending, like .com, missing?'
        : showEmpty
            ? 'Enter your email to get a code'
            : valid
                ? 'Looks good.'
                : 'We only use this to sign you in.';
    final msgColor = showErr ? BaraColors.error : (valid ? BaraColors.sageInk : (showEmpty ? BaraColors.text : BaraColors.text2));

    return BaraScreen(
      child: OnbPage(
        overlays: [
          // The CTA sits 12 pt above the keyboard area, as on the canvas.
          Positioned(
            left: 20,
            right: 20,
            bottom: 312,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: email.isEmpty ? .35 : 1,
              child: BaraButton('Send code', onTap: _submit),
            ),
          ),
        ],
        children: [
          const OnbNav(step: 2, back: 'A04'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('What’s your email?', style: BaraText.t1),
              const SizedBox(height: 8),
              Text('We’ll send you a 6-digit code. No password to remember.', style: BaraText.body.copyWith(color: BaraColors.text2)),
              const SizedBox(height: 24),
              const ExcludeSemantics(child: Text('Email', style: BaraText.sec)),
              const SizedBox(height: 8),
              Shake(
                trigger: showErr ? _tries : 0,
                child: FieldBox(tone: tone, children: [
                  const BaraIcon('mail', size: 20, color: BaraColors.text),
                  Expanded(
                    child: Semantics(
                      label: 'Email',
                      hint: msg,
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.send,
                        style: onbFieldStyle,
                        cursorColor: BaraColors.espresso,
                        decoration: onbDecoration('name@example.com'),
                        onChanged: (_) => setState(() => _tried = false),
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                  ),
                  if (valid)
                    const Enter(
                      kind: EnterKind.pop,
                      child: BaraIcon('check', size: 20, weight: 2.4, color: BaraColors.sageInk),
                    ),
                ]),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 18),
                child: Semantics(
                  liveRegion: true,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: BaraText.fn.copyWith(color: msgColor),
                    child: Text(msg),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
