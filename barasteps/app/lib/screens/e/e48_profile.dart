import 'package:flutter/material.dart' show InputDecoration, TextField, TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 48 · Profile and settings. Source: E48-Profile.dc.html on the canvas.
class E48Profile extends StatefulWidget {
  const E48Profile({super.key});

  @override
  State<E48Profile> createState() => _E48ProfileState();
}

class _E48ProfileState extends State<E48Profile> {
  bool _miles = false;

  Future<void> _editName() async {
    final app = context.appRead;
    final name = await showBaraSheet<String>(context, builder: (c) => _NameSheet(initial: app.name));
    if (name == null || !mounted) return;
    app.setName(name);
    showBaraToast(context, 'Profile updated', icon: 'check', bottom: 40);
  }

  Future<void> _units() async {
    final miles = await showBaraSheet<bool>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Distance units', style: BaraText.t2),
          const SizedBox(height: 14),
          BaraGroup(children: [
            for (final (v, label) in const [(false, 'Kilometres'), (true, 'Miles')])
              BaraRow(
                title: label,
                minHeight: 48,
                semanticLabel: label,
                trailing: v == _miles ? const BaraIcon('check', size: 18, weight: 2.6, color: BaraColors.sageInk) : const SizedBox(width: 18),
                onTap: () => Navigator.of(c).pop(v),
              ),
          ]),
        ]),
      ),
    );
    if (miles != null && mounted) setState(() => _miles = miles);
  }

  Future<void> _signOut() async {
    final ok = await showEConfirm(
      context,
      title: 'Sign out?',
      body: context.appRead.streakOn
          ? 'Your steps, streak and collection stay safe in your account. Sign in again any time to pick up where you left off.'
          : 'Your steps and collection stay safe in your account. Sign in again any time to pick up where you left off.',
      confirm: 'Sign out',
    );
    if (ok && mounted) Nav.go(context, 'A02');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final email = app.email == 'maya@example.com' ? 'maya.walks@example.com' : app.email;
    final initial = app.name.isEmpty ? 'M' : app.name.characters.first.toUpperCase();
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(title: 'Profile', backLabel: 'Back to Today', onBack: () => Nav.back(context, fallback: 'B11')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(children: [
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(clipBehavior: Clip.none, children: [
                  Avatar(initial, size: 68),
                  Positioned(
                    right: -8,
                    bottom: -6,
                    child: BaraThumb(
                      size: 36,
                      radius: 18,
                      baraSize: 48,
                      offset: const Offset(-8, -4),
                      tone: app.tone,
                      outfit: app.outfit,
                      border: Border.all(color: BaraColors.bg, width: 3),
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(app.name, style: BaraText.t2),
                  Text('Walking with Bara since 2 September', style: BaraText.fn.copyWith(color: BaraColors.text2)),
                ]),
              ),
              const SizedBox(width: 14),
              EIconBtn(icon: 'edit', iconSize: 18, label: 'Edit profile', onTap: _editName),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Enter.step(
              2,
              Row(children: [
                const Expanded(child: _StatTile('712,480', 'steps in all')),
                if (app.streakOn) ...[
                  const SizedBox(width: 8),
                  Expanded(child: _StatTile('${app.streak} days', 'streak', color: BaraColors.sageInk)),
                ],
                const SizedBox(width: 8),
                const Expanded(child: _StatTile('5 of 12', 'friends')),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: PressScale(
              onTap: () => Nav.push(context, app.premium ? 'E47' : 'E46'),
              semanticLabel: app.premium ? 'Premium: the Moonlight collection' : 'Try Premium: the Moonlight collection',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const BaraIcon('crown', size: 20, color: BaraColors.peach),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      app.premium ? 'Premium: the Moonlight collection' : 'Try Premium: the Moonlight collection',
                      style: BaraText.sub.copyWith(color: BaraColors.vanilla),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const BaraIcon('next', size: 16, color: BaraColors.vanilla),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Activity'),
              BaraGroup(children: [
                _ValueRow(title: 'Daily goal', value: '${fmtInt(app.goal)} steps', onTap: () => Nav.push(context, 'B20')),
                _ValueRow(title: 'Distance units', value: _miles ? 'Miles' : 'Kilometres', onTap: _units),
              ]),
              const ESec('App', top: 14),
              BaraGroup(children: [
                BaraRow(
                  minHeight: 48,
                  leading: const IconWell('bell'),
                  title: 'Notifications & accessibility',
                  chevron: true,
                  semanticLabel: 'Notifications & accessibility',
                  onTap: () => Nav.push(context, 'E50'),
                ),
                BaraRow(
                  minHeight: 48,
                  leading: const IconWell('shield'),
                  title: 'Health, privacy & permissions',
                  chevron: true,
                  semanticLabel: 'Health, privacy & permissions',
                  onTap: () => Nav.push(context, 'E49'),
                ),
              ]),
              const ESec('Account', top: 14),
              BaraGroup(children: [
                BaraRow(
                  minHeight: 48,
                  title: 'Email',
                  trailing: Flexible(
                    flex: 2,
                    child: Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right, style: BaraText.sub.copyWith(color: BaraColors.text2)),
                  ),
                ),
                _ValueRow(
                  title: 'Subscription',
                  value: app.premium ? 'Premium' : 'Free',
                  onTap: () => Nav.push(context, app.premium ? 'E47' : 'E46'),
                ),
                BaraRow(
                  minHeight: 48,
                  title: 'Sign out',
                  titleStyle: BaraText.sub.copyWith(color: BaraColors.caramelInk),
                  semanticLabel: 'Sign out',
                  onTap: _signOut,
                ),
              ]),
              const ESec('Legal', top: 14),
              BaraGroup(children: [
                for (final doc in const ['Terms of Use', 'Privacy Policy'])
                  BaraRow(
                    minHeight: 48,
                    title: doc,
                    chevron: true,
                    semanticLabel: doc,
                    onTap: () => showLegalDoc(context, doc, bottom: 40),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(children: [
                  const BaraMark(size: 40),
                  const SizedBox(height: 6),
                  Text('BaraSteps 0.1.0', textAlign: TextAlign.center, style: BaraText.num(BaraText.cap.copyWith(color: BaraColors.text2))),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.value, this.label, {this.color = BaraColors.text});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => BaraTile(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: BaraText.num(BaraText.hl.copyWith(color: color))),
          Text(label, style: BaraText.cap.copyWith(color: BaraColors.text2)),
        ]),
      );
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.title, required this.value, required this.onTap});
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BaraRow(
        minHeight: 48,
        title: title,
        semanticLabel: '$title, $value',
        trailing: Text(value, style: BaraText.num(BaraText.sub.copyWith(color: BaraColors.text2))),
        chevron: true,
        onTap: onTap,
      );
}

/// Edit-name sheet with a real text field styled like `.field`.
class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});
  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  final _focus = FocusNode();
  int _shake = 0;
  bool _err = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _save() {
    if (_c.text.trim().isEmpty) {
      setState(() {
        _err = true;
        _shake++;
      });
      return;
    }
    Navigator.of(context).pop(_c.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final border = _err ? BaraColors.error : (_focus.hasFocus ? BaraColors.espresso : BaraColors.sep);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 34 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Edit profile', style: BaraText.t2),
        const SizedBox(height: 14),
        Shake(
          trigger: _shake,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _err ? const Color(0xFFFFF8F5) : BaraColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.5),
            ),
            alignment: Alignment.centerLeft,
            child: TextField(
              controller: _c,
              focusNode: _focus,
              autofocus: true,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              cursorColor: BaraColors.caramel,
              style: eText(17, height: 22),
              decoration: const InputDecoration.collapsed(hintText: 'Your first name').copyWith(counterText: ''),
              onChanged: (_) {
                if (_err) setState(() => _err = false);
              },
              onSubmitted: (_) => _save(),
            ),
          ),
        ),
        if (_err) ...[
          const SizedBox(height: 6),
          Text('Add a name so Bara knows what to call you.', style: BaraText.fn.copyWith(color: BaraColors.error)),
        ],
        const SizedBox(height: 16),
        BaraButton('Save', onTap: _save),
      ]),
    );
  }
}
