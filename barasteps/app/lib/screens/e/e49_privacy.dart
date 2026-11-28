import 'package:flutter/material.dart' show InputDecoration, TextField, TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

/// 49 · Health, privacy and permissions. Source: E49-Privacy.dc.html on the canvas.
class E49Privacy extends StatefulWidget {
  const E49Privacy({super.key});

  @override
  State<E49Privacy> createState() => _E49PrivacyState();
}

class _E49PrivacyState extends State<E49Privacy> {
  /// A scheduled deletion can be cancelled for 30 days (screen-local in the preview).
  bool _deletionScheduled = false;

  String get _deletionDay {
    final d = context.appRead.today.addDays(30);
    return '${d.day} ${_months[d.month - 1]}';
  }

  void _export() => showBaraToast(context, 'We’ll email it to ${context.appRead.email} within a few minutes', icon: 'mail', bottom: 40);

  Future<void> _delete() async {
    final ok = await showBaraSheet<bool>(context, builder: (c) => const _DeleteSheet());
    if (ok != true || !mounted) return;
    setState(() => _deletionScheduled = true);
    showBaraToast(context, 'Deletion scheduled for $_deletionDay', icon: 'trash', action: 'Undo', onAction: _cancelDeletion, bottom: 40);
  }

  void _cancelDeletion() {
    if (!mounted || !_deletionScheduled) return;
    setState(() => _deletionScheduled = false);
    showBaraToast(context, 'Deletion cancelled. Everything stays as it was.', icon: 'check', bottom: 40);
  }

  void _connectHealth() {
    context.appRead.update((s) => s.healthConnected = true);
    showBaraToast(context, 'Apple Health connected', icon: 'heart', bottom: 40);
  }

  void _openSettings() => showBaraToast(context, 'On iPhone this opens Settings › BaraSteps', icon: 'gear', bottom: 40);

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final health = app.healthConnected;
    final notify = switch (app.notifyPermission) {
      NotifyPermission.allowed => ('On', true),
      NotifyPermission.denied => ('Off', false),
      NotifyPermission.notAsked => ('Not asked yet', false),
    };
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(title: 'Health & privacy', backLabel: 'Back to profile', onBack: () => Nav.back(context, fallback: 'E48')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: BaraCard(
              child: Row(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: BaraColors.elevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BaraColors.track),
                  ),
                  alignment: Alignment.center,
                  child: BaraIcon(health ? 'heartf' : 'heart', size: 28, color: health ? BaraColors.heart : BaraColors.text3),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Apple Health', style: BaraText.hl),
                    if (health) ...[
                      Row(children: [
                        const BaraIcon('check', size: 14, weight: 2.6, color: BaraColors.sageInk),
                        const SizedBox(width: 4),
                        Expanded(child: Text('Connected, synced 2 minutes ago', style: BaraText.fn.copyWith(color: BaraColors.sageInk, fontWeight: FontWeight.w600))),
                      ]),
                      const SizedBox(height: 2),
                      Text('Reading steps and walking distance', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                    ] else ...[
                      Text('Not connected', style: BaraText.fn.copyWith(color: BaraColors.text2, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('Connect to count your steps and walks', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                    ],
                  ]),
                ),
                if (!health) ...[
                  const SizedBox(width: 8),
                  // 40 pt button inside a 44 pt touch box.
                  SizedBox(
                    height: 44,
                    child: Center(child: BaraButton('Connect', small: true, kind: BtnKind.secondary, semanticLabel: 'Connect Apple Health', onTap: _connectHealth)),
                  ),
                ],
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Permissions'),
              BaraGroup(children: [
                _PermRow('Apple Health', value: health ? 'On' : 'Not connected', on: health),
                const _PermRow('Motion & Fitness', sub: 'Live step counting on walks'),
                _PermRow('Notifications', value: notify.$1, on: notify.$2),
                const _PermRow('Location', sub: 'BaraSteps never asks for it', value: 'Not used', on: false),
                BaraRow(
                  minHeight: 50,
                  leading: const BaraIcon('gear', size: 18, color: BaraColors.text2),
                  title: 'Change these in iOS Settings',
                  subtitle: 'Settings › BaraSteps',
                  titleStyle: BaraText.sub.copyWith(color: BaraColors.caramelInk, fontWeight: FontWeight.w600),
                  semanticLabel: 'Open iOS Settings for BaraSteps',
                  chevron: true,
                  onTap: _openSettings,
                ),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Sharing'),
              BaraGroup(children: [
                EToggleRow(
                  title: 'Show today’s steps to friends',
                  subtitle: 'Friends never see history or location',
                  minHeight: 56,
                  value: app.shareToday,
                  onChanged: (v) => context.appRead.setShare(v),
                ),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Your data'),
              BaraGroup(children: [
                BaraRow(
                  minHeight: 50,
                  leading: const BaraIcon('download', size: 18, color: BaraColors.text2),
                  title: 'Export my data',
                  trailing: Text('JSON + CSV', style: BaraText.cap.copyWith(color: BaraColors.text2)),
                  semanticLabel: 'Export my data as JSON and CSV',
                  onTap: _export,
                ),
                if (_deletionScheduled)
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: BaraRow(
                      minHeight: 56,
                      leading: const BaraIcon('clock', size: 18, color: BaraColors.error),
                      title: 'Deletion scheduled for $_deletionDay',
                      subtitle: 'Everything stays until then',
                      trailing: PressScale(
                        onTap: _cancelDeletion,
                        semanticLabel: 'Cancel deletion',
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ExcludeSemantics(child: Text('Cancel', style: BaraText.subb.copyWith(color: BaraColors.caramelInk))),
                        ),
                      ),
                    ),
                  )
                else
                  BaraRow(
                    minHeight: 50,
                    leading: const BaraIcon('trash', size: 18, color: BaraColors.error),
                    title: 'Delete account and data',
                    titleStyle: BaraText.sub.copyWith(color: BaraColors.error),
                    semanticLabel: 'Delete account and data',
                    onTap: _delete,
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                  'Step samples stay in Apple Health. We keep daily totals, walks and your collection so your ${app.streakOn ? 'streak and friends survive' : 'friends survive'} a new phone. We never sell data or use it for ads.',
                  style: BaraText.cap.copyWith(color: BaraColors.text2),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PermRow extends StatelessWidget {
  const _PermRow(this.title, {this.sub, this.value = 'On', this.on = true});
  final String title;
  final String? sub;
  final String value;
  final bool on;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$title, $value',
        container: true,
        child: ExcludeSemantics(
          child: BaraRow(
            minHeight: 50,
            title: title,
            subtitle: sub,
            trailing: Text(value, style: on ? BaraText.sub.copyWith(color: BaraColors.sageInk, fontWeight: FontWeight.w600) : BaraText.sub.copyWith(color: BaraColors.text2)),
          ),
        ),
      );
}

/// Two-step delete: type DELETE to enable the destructive button.
class _DeleteSheet extends StatefulWidget {
  const _DeleteSheet();

  @override
  State<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends State<_DeleteSheet> {
  final _c = TextEditingController();

  bool get _ready => _c.text.trim().toUpperCase() == 'DELETE';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 34 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Delete account and data?', style: BaraText.t2),
          const SizedBox(height: 6),
          Text(
            'This removes your walks, ${context.app.streakOn ? 'streak, ' : ''}friends and collection. Step samples stay in Apple Health. You can restore everything within 30 days.',
            style: BaraText.sub.copyWith(color: BaraColors.text2),
          ),
          const SizedBox(height: 14),
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: BaraColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _ready ? BaraColors.error : BaraColors.sep, width: 1.5),
            ),
            alignment: Alignment.centerLeft,
            child: TextField(
              controller: _c,
              textCapitalization: TextCapitalization.characters,
              cursorColor: BaraColors.caramel,
              style: eText(17, height: 22),
              decoration: const InputDecoration.collapsed(hintText: 'DELETE'),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text('Type DELETE to confirm', style: BaraText.cap.copyWith(color: BaraColors.text2)),
          ),
          const SizedBox(height: 14),
          // Disabled until DELETE is typed: muted and not pressable.
          PressScale(
            onTap: _ready ? () => Navigator.of(context).pop(true) : null,
            semanticLabel: 'Delete account and data',
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 54,
              decoration: BoxDecoration(color: _ready ? BaraColors.error : BaraColors.disabledBg, borderRadius: BorderRadius.circular(16)),
              alignment: Alignment.center,
              child: Text('Delete account and data', style: BaraText.button.copyWith(color: _ready ? BaraColors.vanilla : BaraColors.disabledText)),
            ),
          ),
          const SizedBox(height: 8),
          BaraButton('Cancel', kind: BtnKind.outline, onTap: () => Navigator.of(context).pop(false)),
        ]),
      );
}
