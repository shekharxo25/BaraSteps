import 'package:bara_domain/bara_domain.dart' show zoneOffsetMs;
import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 50 · Notifications and preferences. Source: E50-Preferences.dc.html on the canvas.
class E50Preferences extends StatefulWidget {
  const E50Preferences({super.key});

  @override
  State<E50Preferences> createState() => _E50PreferencesState();
}

class _E50PreferencesState extends State<E50Preferences> {
  // Canvas keys → AppState notification ids.
  static const _notes = [
    ('morning', 'Morning hello', 'Around 8:30 am, with today’s plan'),
    ('nudge', 'Walk nudges', 'Around 12:30 when you’re under halfway'),
    ('recap', 'Weekly recap', 'Sundays at 7 pm'),
    ('friends', 'Cheers from friends', 'Bundled, at most once a day'),
    ('challenges', 'Challenge updates', 'Start, halfway and last day'),
  ];
  static const _motions = [('full', 'Lively'), ('gentle', 'Gentle'), ('still', 'Still')];
  static const _streakNote = ('streak', 'Streak check-in', 'Only on evenings today’s walk is still open and your streak needs it');
  // Quiet-hour options, minutes after midnight (8 pm–11 pm, 6 am–9 am).
  static const _fromTimes = [20 * 60, 21 * 60, 22 * 60, 23 * 60];
  static const _toTimes = [6 * 60, 7 * 60, 8 * 60, 9 * 60];

  // Haptics, confetti and Lively/Gentle live in AppState in the store build.
  // The preview keeps them for the session in [_Kept] so they survive
  // leaving the screen.
  bool get _hap => _Kept.haptics;
  bool get _conf => _Kept.confetti;
  late String _motion = context.appRead.reduceMotionPref ? 'still' : (_Kept.motion == 'still' ? 'gentle' : _Kept.motion);
  int _n = 0;

  void _pickMotion(int i) {
    final id = _motions[i].$1;
    if (id == _motion) return;
    setState(() {
      _motion = id;
      _Kept.motion = id;
      _n++;
    });
    context.appRead.update((s) => s.reduceMotionPref = id == 'still');
  }

  /// Switching a notification on before the system prompt was ever shown
  /// asks first (the moment it obviously helps). It only switches on once
  /// notifications are allowed.
  Future<void> _setNote(String id, bool v) async {
    final app = context.appRead;
    if (v && app.notifyPermission == NotifyPermission.notAsked) {
      final allowed = await showNotifyPrimer(context);
      if (!allowed || !mounted) return;
    }
    app.setNotification(id, v);
  }

  void _openSettings() => showBaraToast(context, 'Open Settings › BaraSteps › Notifications to turn them on', icon: 'gear', top: true);

  Future<void> _pickTime(bool from) async {
    final app = context.appRead;
    final options = from ? _fromTimes : _toTimes;
    final current = from ? app.quietFrom : app.quietTo;
    final v = await showBaraSheet<int>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(from ? 'Quiet from' : 'Quiet until', style: BaraText.t2),
          const SizedBox(height: 14),
          BaraGroup(children: [
            for (final t in options)
              BaraRow(
                minHeight: 48,
                title: _clock(t),
                semanticLabel: _clock(t),
                trailing: t == current ? const BaraIcon('check', size: 18, weight: 2.6, color: BaraColors.sageInk) : const SizedBox(width: 18),
                onTap: () => Navigator.of(c).pop(t),
              ),
          ]),
        ]),
      ),
    );
    if (v == null || !mounted) return;
    app.update((s) => from ? s.quietFrom = v : s.quietTo = v);
  }

  /// When tonight's check-in is planned, in the preview's zone ("6:00 pm").
  String _checkInTime(AppState app, DateTime sendAt) {
    final ms = sendAt.millisecondsSinceEpoch;
    final local = DateTime.fromMillisecondsSinceEpoch(ms + zoneOffsetMs(app.zone, ms), isUtc: true);
    return _clock(local.hour * 60 + local.minute);
  }

  Widget _noteRow((String, String, String) n, AppState app) => EToggleRow(
        title: n.$2,
        subtitle: n.$3,
        value: app.notifications[n.$1] ?? false,
        onChanged: (v) => _setNote(n.$1, v),
      );

  Widget _permissionBanner(NotifyPermission p) {
    final denied = p == NotifyPermission.denied;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(color: BaraColors.peachSoft, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        const BaraIcon('bell', size: 18, color: BaraColors.cocoa),
        const SizedBox(width: 10),
        Expanded(child: Text(denied ? 'Notifications are off in iOS Settings' : 'Notifications are off', style: BaraText.sub.copyWith(fontWeight: FontWeight.w500))),
        const SizedBox(width: 8),
        SizedBox(
          height: 44,
          child: Center(
            child: BaraButton(
              denied ? 'Open Settings' : 'Turn on',
              small: true,
              kind: BtnKind.secondary,
              onTap: denied ? _openSettings : () => showNotifyPrimer(context),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pose = switch (_motion) { 'still' => BaraPose.idle, 'full' => BaraPose.celebrating, _ => BaraPose.encouraging };
    final note = switch (_motion) {
      'still' => 'Still poses only. Matches iOS Reduce Motion.',
      'full' => 'Every reaction and celebration plays.',
      _ => 'Soft reactions, short celebrations. Recommended.',
    };
    final segIndex = _motions.indexWhere((m) => m.$1 == _motion);
    final checkIn = app.streakOn ? app.plannedCheckIn : null;
    final from = _clock(app.quietFrom);
    final to = _clock(app.quietTo);
    return BaraScreen(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          NavBar(title: 'Notifications & access', backLabel: 'Back to profile', onBack: () => Nav.back(context, fallback: 'E48')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Notifications'),
              if (app.notifyPermission != NotifyPermission.allowed) _permissionBanner(app.notifyPermission),
              BaraGroup(children: [
                for (final n in _notes) ...[
                  _noteRow(n, app),
                  // The check-in sits with the other walk nudge; control arm never sees it.
                  if (n.$1 == 'nudge' && app.streakOn)
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      _noteRow(_streakNote, app),
                      if (checkIn != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Row(children: [
                            const BaraIcon('moon', size: 14, weight: 1.8, color: BaraColors.sageInk),
                            const SizedBox(width: 6),
                            Expanded(child: Text('Tonight around ${_checkInTime(app, checkIn.sendAt)}', style: BaraText.num(BaraText.cap.copyWith(color: BaraColors.sageInk)))),
                          ]),
                        ),
                    ]),
                ],
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: Text('BaraSteps sends at most 2 notifications a day.', style: BaraText.cap.copyWith(color: BaraColors.text2)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Quiet hours'),
              BaraGroup(children: [
                EToggleRow(title: 'Quiet hours', subtitle: 'No nudges while you rest', value: app.quietOn, onChanged: (v) => context.appRead.update((s) => s.quietOn = v)),
                if (app.quietOn)
                  Enter(
                    kind: EnterKind.fade,
                    duration: const Duration(milliseconds: 220),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      child: Row(children: [
                        Expanded(child: Text('From', style: BaraText.sub.copyWith(color: BaraColors.text2))),
                        _TimeChip(from, label: 'Quiet hours start, $from', onTap: () => _pickTime(true)),
                        const SizedBox(width: 8),
                        Text('to', style: BaraText.sub.copyWith(color: BaraColors.text2)),
                        const SizedBox(width: 8),
                        _TimeChip(to, label: 'Quiet hours end, $to', onTap: () => _pickTime(false)),
                      ]),
                    ),
                  ),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const ESec('Accessibility & motion'),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                decoration: BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.circular(16), boxShadow: BaraShadows.sh1),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Container(
                      width: 52,
                      height: 52,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(color: BaraColors.peachSoft, borderRadius: BorderRadius.circular(14)),
                      child: Stack(children: [
                        Positioned(
                          left: -6,
                          top: -2,
                          child: Enter(
                            key: ValueKey(_n),
                            kind: EnterKind.pop,
                            duration: const Duration(milliseconds: 480),
                            child: BaraArt(pose: pose, size: 64, still: true),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Bara’s movement', style: BaraText.sub),
                          Text(note, style: BaraText.cap.copyWith(color: BaraColors.text2)),
                        ]),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Semantics(
                    label: 'Bara’s movement',
                    container: true,
                    child: BaraSeg(options: [for (final m in _motions) m.$2], index: segIndex, onChanged: _pickMotion),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
              BaraGroup(children: [
                EToggleRow(title: 'Haptics', minHeight: 50, value: _hap, onChanged: (v) => setState(() => _Kept.haptics = v)),
                EToggleRow(title: 'Celebration confetti', minHeight: 50, value: _conf, onChanged: (v) => setState(() => _Kept.confetti = v)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Preview-session values for settings that have no AppState field yet.
abstract final class _Kept {
  static bool haptics = true;
  static bool confetti = true;
  static String motion = 'gentle';
}

/// Minutes after midnight → "9:00 pm".
String _clock(int minutes) {
  final m = minutes % (24 * 60);
  final h = m ~/ 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${(m % 60).toString().padLeft(2, '0')} ${h < 12 ? 'am' : 'pm'}';
}

class _TimeChip extends StatelessWidget {
  const _TimeChip(this.text, {required this.label, required this.onTap});
  final String text;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: label,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: BaraColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BaraColors.sep, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(text, style: BaraText.num(BaraText.subb.copyWith(height: 18 / 15))),
            ),
          ),
        ),
      );
}
