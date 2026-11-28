import 'package:flutter/widgets.dart';

import '../../core/core.dart';
import '_shared.dart';

/// 38 · Customization. Source: D38-Customize.dc.html on the canvas.
class D38Customize extends StatefulWidget {
  const D38Customize({super.key});

  @override
  State<D38Customize> createState() => _D38CustomizeState();
}

class _D38CustomizeState extends State<D38Customize> {
  static const _skies = {
    SceneEnv.meadow: Color(0xFFFBEBDA),
    SceneEnv.hotspring: Color(0xFFF1E9DE),
    SceneEnv.bamboo: Color(0xFFEEF0E4),
    SceneEnv.lake: Color(0xFF3A322D),
    SceneEnv.orchard: Color(0xFFF6E6D2),
  };

  static const _placeWords = {
    SceneEnv.meadow: 'in the meadow',
    SceneEnv.hotspring: 'at the hot spring',
    SceneEnv.bamboo: 'in the bamboo grove',
    SceneEnv.lake: 'by the moonlit lake',
    SceneEnv.orchard: 'in the orchard',
  };

  static const _outfitWords = {
    BaraOutfit.none: 'with a sprout',
    BaraOutfit.scarf: 'in a sage scarf',
    BaraOutfit.beanie: 'in a beanie',
    BaraOutfit.sunhat: 'in a sunhat',
    BaraOutfit.backpack: 'with a backpack',
  };

  int _tab = 1; // friend, outfit, place
  BaraTone _tone = BaraTone.caramel;
  BaraOutfit _outfit = BaraOutfit.none;
  SceneEnv _env = DLocal.place;

  /// Unsaved changes: Save is active only after something changes.
  bool _dirty = false;
  bool _changed = false;

  /// Saved this visit with nothing changed since: Saved / Done.
  bool _saved = false;
  int _n = 0;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final app = context.appRead;
    _tone = app.tone;
    _outfit = app.outfit;
  }

  void _set(VoidCallback change) => setState(() {
        change();
        _dirty = true;
        _changed = true;
        _saved = false;
        _n++;
      });

  void _save() {
    context.appRead.update((s) {
      s.tone = _tone;
      s.outfit = _outfit;
    });
    DLocal.place = _env;
    DLocal.companion.value = DLocal.toneNames[_tone] ?? 'Bara';
    setState(() {
      _dirty = false;
      _changed = false;
      _saved = true;
    });
  }

  Future<void> _cancel() async {
    if (!_changed) {
      Nav.back(context, fallback: 'D35');
      return;
    }
    final discard = await showBaraSheet<bool>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Discard your changes?', style: BaraText.t3),
          const SizedBox(height: 8),
          Text('Bara will keep the look you saved last.', style: BaraText.call.copyWith(color: BaraColors.text2)),
          const SizedBox(height: 20),
          // Keeping the work is the easy, primary choice.
          BaraButton('Keep editing', onTap: () => Navigator.of(c).pop(false)),
          const SizedBox(height: 8),
          BaraButton('Discard', kind: BtnKind.text, onTap: () => Navigator.of(c).pop(true)),
        ]),
      ),
    );
    if (discard == true && mounted) Nav.back(context, fallback: 'D35');
  }

  List<_Opt> get _opts {
    switch (_tab) {
      case 0:
        return [
          for (final (i, (tone, name)) in const [
            (BaraTone.caramel, 'Bara'),
            (BaraTone.oat, 'Mochi'),
            (BaraTone.mocha, 'Cocoa'),
            (BaraTone.honey, 'Yuzu'),
            (BaraTone.locked, 'Locked'),
            (BaraTone.locked, 'Locked'),
          ].indexed)
            _Opt(
              name: name,
              tone: tone,
              outfit: _outfit,
              locked: tone == BaraTone.locked,
              lockIcon: 'lock',
              on: tone != BaraTone.locked && _tone == tone && i < 4,
              label: tone == BaraTone.locked ? 'Locked friend' : name,
              onPick: tone == BaraTone.locked
                  ? () => showLockedSheet(context, title: 'A friend to find', body: 'Walk the hot springs to find them')
                  : () => _set(() => _tone = tone),
            ),
        ];
      case 1:
        return [
          for (final (outfit, name) in const [
            (BaraOutfit.none, 'Sprout'),
            (BaraOutfit.scarf, 'Sage scarf'),
            (BaraOutfit.beanie, 'Beanie'),
            (BaraOutfit.sunhat, 'Sunhat'),
            (BaraOutfit.backpack, 'Backpack'),
          ])
            _Opt(
              name: name,
              tone: _tone,
              outfit: outfit,
              on: _outfit == outfit,
              label: name,
              onPick: () => _set(() => _outfit = outfit),
            ),
          _Opt(
            name: 'Star cape',
            locked: true,
            lockIcon: 'crown',
            label: 'Star cape, Premium',
            showChar: false,
            onPick: () => showLockedSheet(context, title: 'Star cape', body: 'The Star cape comes with Premium.', premium: true),
          ),
        ];
      default:
        return [
          for (final (env, name, lk) in const [
            (SceneEnv.meadow, 'Meadow', 0),
            (SceneEnv.hotspring, 'Hot spring', 0),
            (SceneEnv.bamboo, 'Bamboo', 1),
            (SceneEnv.orchard, 'Orchard', 2),
            (SceneEnv.lake, 'Moonlit lake', 2),
          ])
            _Opt(
              name: name,
              env: env,
              bg: _skies[env]!,
              fg: env == SceneEnv.lake ? BaraColors.vanilla : BaraColors.text,
              locked: lk > 0,
              lockIcon: lk == 2 ? 'crown' : 'lock',
              on: _env == env,
              label: '$name${lk > 0 ? ', locked' : ''}',
              onPick: lk == 0
                  ? () => _set(() => _env = env)
                  : lk == 1
                      ? () => showLockedSheet(context, title: 'Bamboo Grove', body: 'Opens after Hot Spring Trail')
                      : () => showLockedSheet(context, title: name, body: '$name is part of Premium.', premium: true),
            ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final who = DLocal.toneNames[_tone] ?? 'Bara';
    final opts = _opts;
    // Per-tap preview changes stay quick.
    final quick = BaraMotion.reduced(context) ? Duration.zero : const Duration(milliseconds: 200);
    return BaraScreen(
      child: Stack(children: [
        // Live preview, 470 pt.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 470,
          child: Semantics(
            liveRegion: true,
            label: '$who ${_outfitWords[_outfit]} ${_placeWords[_env]}',
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: quick,
                color: _skies[_env],
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: AnimatedSwitcher(
                      duration: quick,
                      child: DScene(key: ValueKey(_env), env: _env, width: 390, height: 330),
                    ),
                  ),
                  Positioned(
                    left: 75,
                    bottom: 26,
                    child: Enter(
                      key: ValueKey(_n),
                      kind: EnterKind.enter,
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.bottomCenter,
                      child: BaraArt(pose: BaraPose.idle, tone: _tone, outfit: _outfit, size: 240),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: BaraGeo.safeTop),
          DNav(
            leading: DBtn(
              label: _saved ? 'Done' : 'Cancel',
              height: 36,
              radius: 12,
              fontSize: 15,
              hPad: 16,
              expand: false,
              hitPad: 4,
              bg: const Color(0xEBFFFCF7),
              fg: BaraColors.espresso,
              onTap: _cancel,
            ),
            trailing: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _dirty
                  ? DBtn(key: const ValueKey('save'), label: 'Save', height: 36, radius: 12, fontSize: 15, hPad: 16, expand: false, hitPad: 4, onTap: _save)
                  : !_saved
                  // Nothing to save yet.
                  ? const DBtn(
                      key: ValueKey('save-off'),
                      label: 'Save',
                      height: 36,
                      radius: 12,
                      fontSize: 15,
                      hPad: 16,
                      expand: false,
                      hitPad: 4,
                      bg: BaraColors.disabledBg,
                      fg: BaraColors.disabledText,
                    )
                  : const DBtn(
                      key: ValueKey('saved'),
                      label: 'Saved',
                      height: 36,
                      radius: 12,
                      fontSize: 15,
                      hPad: 16,
                      expand: false,
                      bg: Color(0xEBFFFCF7),
                      fg: BaraColors.sageInk,
                      status: true,
                    ),
            ),
          ),
        ]),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 390,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            decoration: const BoxDecoration(
              color: BaraColors.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [BoxShadow(color: Color(0x1A29231F), offset: Offset(0, -8), blurRadius: 32)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(
                label: 'Customize',
                child: BaraSeg(options: const ['Friend', 'Outfit', 'Place'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
              ),
              const SizedBox(height: 16),
              Semantics(
                label: ['Choose a friend', 'Choose an outfit', 'Choose a place'][_tab],
                child: Column(children: [
                  for (var r = 0; r * 3 < opts.length; r++) ...[
                    if (r > 0) const SizedBox(height: 10),
                    Row(children: [
                      for (var c = 0; c < 3; c++) ...[
                        if (c > 0) const SizedBox(width: 10),
                        Expanded(child: r * 3 + c < opts.length ? _OptTile(opts[r * 3 + c]) : const SizedBox()),
                      ],
                    ]),
                  ],
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Opt {
  const _Opt({
    required this.name,
    required this.label,
    required this.onPick,
    this.tone = BaraTone.caramel,
    this.outfit = BaraOutfit.none,
    this.env,
    this.locked = false,
    this.lockIcon = 'lock',
    this.on = false,
    this.showChar = true,
    this.bg,
    this.fg,
  });
  final String name;
  final String label;
  final VoidCallback onPick;
  final BaraTone tone;
  final BaraOutfit outfit;
  final SceneEnv? env;
  final bool locked;
  final String lockIcon;
  final bool on;
  final bool showChar;
  final Color? bg;
  final Color? fg;
}

class _OptTile extends StatelessWidget {
  const _OptTile(this.o);
  final _Opt o;

  @override
  Widget build(BuildContext context) {
    final bg = o.bg ?? (o.locked ? const Color(0xFFF4EBE0) : BaraColors.peachSoft);
    final fg = o.fg ?? (o.locked ? BaraColors.text3 : BaraColors.text);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: o.on,
      child: PressScale(
        onTap: o.onPick,
        semanticLabel: o.label,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 116,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: o.on ? BaraColors.espresso : const Color(0x00000000), width: 2),
            ),
            child: Stack(children: [
              if (o.env != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: 30,
                  child: ClipRect(
                    child: Stack(children: [Positioned(left: 0, top: 0, child: DScene(env: o.env!, width: 110, height: 86))]),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (o.env == null && o.showChar)
                    SizedBox(
                      height: 84,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          maxWidth: 100,
                          maxHeight: 100,
                          child: BaraArt(pose: BaraPose.idle, tone: o.tone, outfit: o.outfit, size: 100),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                    child: Text(
                      o.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 12, height: 15 / 12, color: fg),
                    ),
                  ),
                ]),
              ),
              if (o.locked)
                Positioned(
                  right: 7,
                  top: 7,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(color: Color(0xEBFFFCF7), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: BaraIcon(o.lockIcon, size: 13, weight: 2.2, color: BaraColors.text2),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
