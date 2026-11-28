import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import 'core/core.dart';
import 'screens/registry.dart';

final appState = AppState();

final router = GoRouter(
  initialLocation: '/A01',
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/A01'),
    GoRoute(
      path: '/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        final entry = screenById(id) ?? kScreens.first;
        final child = entry.builder(key: ValueKey(id));
        return CustomTransitionPage(
          key: state.pageKey,
          child: child,
          transitionDuration: Duration(milliseconds: tabRoots.contains(id) ? 220 : 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, a, b, child) {
            if (BaraMotion.reduced(context) || tabRoots.contains(id)) {
              return FadeTransition(opacity: a, child: child);
            }
            final t = CurvedAnimation(parent: a, curve: BaraMotion.drawer, reverseCurve: Curves.easeInCubic);
            final under = CurvedAnimation(parent: b, curve: BaraMotion.drawer);
            return SlideTransition(
              position: Tween(begin: const Offset(-.25, 0), end: Offset.zero).animate(ReverseAnimation(under)),
              child: SlideTransition(position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(t), child: child),
            );
          },
        );
      },
    ),
  ],
);

/// Build with `--dart-define=EMBED=true` for hosts that must not see URL
/// changes (the shared preview link); local builds keep `#/B11` deep links.
const _embedded = bool.fromEnvironment('EMBED');

void main() {
  if (_embedded) setUrlStrategy(null);
  WidgetsFlutterBinding.ensureInitialized();
  precacheBaraArt();
  runApp(const BaraStepsApp());
}

class BaraStepsApp extends StatelessWidget {
  const BaraStepsApp({super.key});

  @override
  Widget build(BuildContext context) => AppScope(
        state: appState,
        child: MaterialApp.router(
          title: 'BaraSteps',
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          theme: ThemeData(
            fontFamily: 'Inter',
            scaffoldBackgroundColor: BaraColors.bg,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            textSelectionTheme: const TextSelectionThemeData(cursorColor: BaraColors.espresso, selectionColor: BaraColors.peach),
            colorScheme: ColorScheme.fromSeed(seedColor: BaraColors.caramel, surface: BaraColors.bg),
          ),
          builder: (context, child) => PreviewShell(child: child ?? const SizedBox()),
        ),
      );
}

/// Presents the app inside an iPhone-sized frame with an index of all 50
/// screens. On narrow viewports the app fills the screen and the index
/// opens from a small button.
class PreviewShell extends StatefulWidget {
  const PreviewShell({super.key, required this.child});
  final Widget child;

  @override
  State<PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<PreviewShell> {
  bool _indexOpen = false;
  String _current = 'A01';

  @override
  void initState() {
    super.initState();
    router.routerDelegate.addListener(_onRoute);
  }

  @override
  void dispose() {
    router.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  void _onRoute() {
    final loc = router.routerDelegate.currentConfiguration.uri.path;
    final id = loc.replaceAll('/', '');
    if (id.isNotEmpty && id != _current) setState(() => _current = id);
  }

  void _open(String id) {
    setState(() => _indexOpen = false);
    router.go('/$id');
  }

  /// The app itself at the design's 390 × 844 logical size.
  Widget _phone() => MediaQuery(
        data: MediaQuery.of(context).copyWith(size: const Size(BaraGeo.screenW, BaraGeo.screenH), padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero, viewInsets: EdgeInsets.zero),
        child: SizedBox(width: BaraGeo.screenW, height: BaraGeo.screenH, child: ClipRect(child: widget.child)),
      );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 880 && size.height >= 560;
    if (!wide) {
      final scale = math.min(size.width / BaraGeo.screenW, size.height / BaraGeo.screenH);
      return ColoredBox(
        color: BaraColors.bg2,
        child: Stack(children: [
          Center(child: SizedBox(width: BaraGeo.screenW * scale, height: BaraGeo.screenH * scale, child: FittedBox(child: _phone()))),
          // Sits in the empty middle of the simulated status bar.
          Positioned(
            left: 0,
            right: 0,
            top: (size.height - BaraGeo.screenH * scale) / 2 + 10 * scale,
            child: Center(child: _IndexButton(onTap: () => setState(() => _indexOpen = true))),
          ),
          if (_indexOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _indexOpen = false),
                child: ColoredBox(
                  color: const Color(0x6629231F),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: size.height * .78,
                        decoration: const BoxDecoration(color: BaraColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                        child: _ScreenIndex(current: _current, onOpen: _open, onClose: () => setState(() => _indexOpen = false)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );
    }
    final frameH = size.height - 48;
    final scale = math.min(1.0, frameH / (BaraGeo.screenH + 28));
    return ColoredBox(
      color: const Color(0xFFF3E6D6),
      child: Row(children: [
        SizedBox(
          width: 340,
          child: Container(
            decoration: const BoxDecoration(color: BaraColors.surface, border: Border(right: BorderSide(color: BaraColors.sep))),
            child: _ScreenIndex(current: _current, onOpen: _open),
          ),
        ),
        Expanded(
          child: Center(
            child: SizedBox(
              width: (BaraGeo.screenW + 28) * scale,
              height: (BaraGeo.screenH + 28) * scale,
              child: FittedBox(
                child: Container(
                  width: BaraGeo.screenW + 28,
                  height: BaraGeo.screenH + 28,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: BaraColors.espresso,
                    borderRadius: BorderRadius.circular(68),
                    boxShadow: const [BoxShadow(color: Color(0x3329231F), blurRadius: 60, offset: Offset(0, 30))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(55),
                    child: Stack(children: [
                      _phone(),
                      // Dynamic Island
                      Positioned(
                        top: 11,
                        left: (BaraGeo.screenW - 124) / 2,
                        child: IgnorePointer(child: Container(width: 124, height: 36, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(18)))),
                      ),
                      // Home indicator
                      Positioned(
                        bottom: 8,
                        left: (BaraGeo.screenW - 134) / 2,
                        child: IgnorePointer(child: Container(width: 134, height: 5, decoration: BoxDecoration(color: BaraColors.espresso, borderRadius: BorderRadius.circular(3)))),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _IndexButton extends StatelessWidget {
  const _IndexButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressScale(
        onTap: onTap,
        semanticLabel: 'All screens',
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: BaraColors.espresso.withValues(alpha: .88), borderRadius: BorderRadius.circular(17)),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            BaraIcon('more', size: 16, color: BaraColors.vanilla),
            SizedBox(width: 6),
            Text('Screens', style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13, color: BaraColors.vanilla, decoration: TextDecoration.none)),
          ]),
        ),
      );
}

class _ScreenIndex extends StatelessWidget {
  const _ScreenIndex({required this.current, required this.onOpen, this.onClose});
  final String current;
  final ValueChanged<String> onOpen;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<ScreenEntry>>{};
    for (final s in kScreens) {
      groups.putIfAbsent(s.group, () => []).add(s);
    }
    return Material(
      type: MaterialType.transparency,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 16, 4),
          child: Row(children: [
            const BaraAppIcon(size: 44),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('BaraSteps', style: BaraText.t2),
                Text('Preview build, 50 screens and widgets', style: BaraText.cap.copyWith(color: BaraColors.text2)),
              ]),
            ),
            if (onClose != null) IconBtnPlain(icon: 'close', label: 'Close', onTap: onClose),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: Text('Tap through the app in the phone, or jump to any screen here. Steps are simulated in this preview; the iPhone and Android builds read Apple Health and Health Connect.',
              style: BaraText.fn.copyWith(color: BaraColors.text2)),
        ),
        const _PreviewControls(),
        const Hair(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            children: [
              for (final g in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
                  child: Text('${g.key} · ${groupTitles[g.key]}', style: BaraText.sec),
                ),
                for (final s in g.value)
                  _IndexRow(entry: s, selected: s.id == current, onTap: () => onOpen(s.id)),
              ],
            ],
          ),
        ),
      ]),
    );
  }
}

/// Preview-only switches: the streak holdout arm and an at-risk evening.
class _PreviewControls extends StatelessWidget {
  const _PreviewControls();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text('Streak holdout', style: BaraText.sec)),
          SizedBox(
            width: 190,
            child: Semantics(
              label: 'Streak holdout',
              container: true,
              child: BaraSeg(
                options: const ['Experiment', 'Control'],
                index: app.streakOverride == false ? 1 : 0,
                onChanged: (i) => context.appRead.setStreakOverride(i == 1 ? false : null),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          BaraButton(
            'Preview: evening at risk',
            icon: 'moon',
            kind: BtnKind.outline,
            small: true,
            onTap: () => context.appRead.previewAtRiskEvening(),
          ),
          // A new account hasn't been asked about notifications: finishing a
          // goal day (13) then offers the ask before the system prompt.
          BaraButton(
            'Preview: new user',
            icon: 'bell',
            kind: BtnKind.outline,
            small: true,
            onTap: () {
              context.appRead.resetNotifyPermission();
              router.go('/B13');
            },
          ),
        ]),
      ]),
    );
  }
}

class _IndexRow extends StatelessWidget {
  const _IndexRow({required this.entry, required this.selected, required this.onTap});
  final ScreenEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: selected ? BaraColors.peach : null, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              SizedBox(width: 28, child: Text(entry.number, style: BaraText.num(BaraText.fn).copyWith(color: BaraColors.text3, fontWeight: FontWeight.w600))),
              Expanded(child: Text(entry.title, style: BaraText.sub.copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w400), overflow: TextOverflow.ellipsis)),
            ]),
          ),
        ),
      );
}
