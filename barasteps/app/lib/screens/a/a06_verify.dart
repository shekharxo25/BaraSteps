import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 06 · Verification. Source: A06-Verify.dc.html on the canvas.
/// Six digit cells over one real one-time-code field. A wrong code turns
/// the cells red and shakes them; the right one turns them sage and moves
/// on to the profile.
class A06Verify extends StatefulWidget {
  const A06Verify({super.key});

  @override
  State<A06Verify> createState() => _A06VerifyState();
}

class _A06VerifyState extends State<A06Verify> {
  static const _code = '482916';

  final _ctrl = TextEditingController(text: '482');
  final _focus = FocusNode();
  Timer? _tick;
  int _resendIn = 24;
  int _errors = 0;
  bool _advanced = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_resendIn > 0) setState(() => _resendIn--);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _value => _ctrl.text;
  bool get _ok => _value == _code;
  bool get _err => _value.length == 6 && !_ok;

  void _onChanged(String raw) {
    var v = raw.replaceAll(RegExp(r'\D'), '');
    if (v.length > 6) v = v.substring(0, 6);
    if (v != raw) {
      _ctrl.value = TextEditingValue(text: v, selection: TextSelection.collapsed(offset: v.length));
    }
    setState(() {
      if (v.length == 6 && v != _code) _errors++;
    });
    if (v == _code) _verified();
  }

  void _fill() {
    _ctrl.value = const TextEditingValue(text: _code, selection: TextSelection.collapsed(offset: 6));
    setState(() {});
    _verified();
  }

  /// Verified: hold the sage state for a beat, then continue.
  void _verified() {
    _focus.unfocus();
    Future.delayed(const Duration(milliseconds: 900), _continue);
  }

  void _continue() {
    if (!mounted || _advanced) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _advanced = true;
    Nav.push(context, 'A07');
    // Coming back here lets the user continue again.
    Future.delayed(const Duration(milliseconds: 600), () => _advanced = false);
  }

  void _resend() {
    setState(() {
      _resendIn = 30;
      _ctrl.clear();
    });
    _focus.requestFocus();
    showBaraToast(context, 'We sent a new code to ${onbEmail(context.appRead)}.', icon: 'mail', top: true);
  }

  @override
  Widget build(BuildContext context) {
    final ok = _ok, err = _err;
    final msg = ok
        ? 'Verified. You’re all set'
        : err
            ? 'That code didn’t match. Check the latest email and try again.'
            : 'The code expires in 10 minutes.';
    final msgColor = ok ? BaraColors.sageInk : (err ? BaraColors.error : BaraColors.text2);

    Widget cells = Row(children: [
      for (var i = 0; i < 6; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        _Cell(
          digit: i < _value.length ? _value[i] : '',
          active: !ok && !err && i == _value.length,
          ok: ok,
          err: err,
        ),
      ],
    ]);
    cells = ok ? Enter(key: const ValueKey('ok'), kind: EnterKind.pop, child: cells) : Shake(trigger: _errors, child: cells);

    return BaraScreen(
      child: OnbPage(
        overlays: [
          Positioned(
            left: 20,
            right: 20,
            bottom: 312,
            child: ok
                ? BaraButton('Continue', onTap: _continue)
                : OnbButton(
                    label: 'Use code 482 916 from Mail',
                    icon: 'mail',
                    iconSize: 18,
                    bg: BaraColors.peach,
                    fg: BaraColors.espresso,
                    height: 46,
                    radius: 14,
                    fontSize: 15,
                    onTap: _fill,
                  ),
          ),
        ],
        children: [
          const OnbNav(step: 3, back: 'A05'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Check your inbox', style: BaraText.t1),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(children: [
                  const TextSpan(text: 'Enter the code we sent to '),
                  TextSpan(text: onbEmail(context.app), style: const TextStyle(color: BaraColors.text, fontWeight: FontWeight.w600)),
                ]),
                style: BaraText.body.copyWith(color: BaraColors.text2),
              ),
              const SizedBox(height: 28),
              Semantics(
                label: 'Verification code, ${_value.length} of 6 digits entered',
                child: Stack(children: [
                  ExcludeSemantics(child: cells),
                  // The one real field, invisible, over the cells.
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        showCursor: false,
                        enableInteractiveSelection: false,
                        // No maxLength: it would cut "482 916" or "Code: 482916"
                        // before the non-digits are stripped.
                        inputFormatters: const [_CodeFormatter()],
                        style: const TextStyle(fontSize: 1, color: Color(0x00000000)),
                        decoration: const InputDecoration.collapsed(hintText: null),
                        onChanged: _onChanged,
                      ),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 20),
                child: Semantics(
                  liveRegion: true,
                  child: Row(children: [
                    if (ok) ...[BaraIcon('check', size: 18, weight: 2.4, color: msgColor), const SizedBox(width: 6)],
                    Expanded(child: Text(msg, style: BaraText.fn.copyWith(fontWeight: FontWeight.w500, color: msgColor))),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Didn’t get it?', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                if (_resendIn > 0)
                  Text('Resend in 0:${_resendIn.toString().padLeft(2, '0')}', style: BaraText.num(BaraText.sub).copyWith(color: BaraColors.text3))
                else
                  PressScale(
                    onTap: _resend,
                    semanticLabel: 'Resend code',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: ExcludeSemantics(child: Text('Resend code', style: BaraText.subb.copyWith(color: BaraColors.caramelInk))),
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

/// Keeps digits only, at most six. When a paste brings six or more digits
/// of its own ("Code: 482916"), those replace what was typed before.
class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter();

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final o = oldValue.text, n = newValue.text;
    var p = 0;
    while (p < o.length && p < n.length && o[p] == n[p]) {
      p++;
    }
    var q = 0;
    while (q < o.length - p && q < n.length - p && o[o.length - 1 - q] == n[n.length - 1 - q]) {
      q++;
    }
    final inserted = _digits(n.substring(p, n.length - q));
    var v = inserted.length >= 6 ? inserted : _digits(n);
    if (v.length > 6) v = v.substring(0, 6);
    return TextEditingValue(text: v, selection: TextSelection.collapsed(offset: v.length));
  }
}

/// One 48 × 60 digit cell; the active one shows a blinking caramel caret.
class _Cell extends StatelessWidget {
  const _Cell({required this.digit, required this.active, required this.ok, required this.err});
  final String digit;
  final bool active;
  final bool ok;
  final bool err;

  @override
  Widget build(BuildContext context) {
    final bg = ok ? BaraColors.sageSoft : (err ? const Color(0xFFFFF8F5) : BaraColors.surface);
    final border = ok ? BaraColors.sageStrong : (err ? BaraColors.error : (active ? BaraColors.espresso : BaraColors.sep));
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 48,
      height: 60,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border, width: 1.5)),
      alignment: Alignment.center,
      child: digit.isNotEmpty
          ? Text(digit,
              style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 26, height: 1, fontFeatures: BaraText.tab, color: err ? BaraColors.error : BaraColors.text))
          : active
              ? LoopBuilder(
                  period: const Duration(seconds: 1),
                  builder: (context, t, child) => Opacity(opacity: t < .5 ? 1 : 0, child: child),
                  child: Container(width: 2, height: 28, decoration: BoxDecoration(color: BaraColors.caramel, borderRadius: BorderRadius.circular(1))),
                )
              : null,
    );
  }
}
