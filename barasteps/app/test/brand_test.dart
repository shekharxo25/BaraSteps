// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:barasteps/core/core.dart';
import 'package:barasteps/screens/a/a01_launch.dart';
import 'package:barasteps/screens/e/e48_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

/// Asset paths of every SvgPicture in the tree.
Iterable<String> svgAssets(WidgetTester t) => t
    .widgetList<SvgPicture>(find.byType(SvgPicture))
    .map((p) => p.bytesLoader)
    .whereType<SvgAssetLoader>()
    .map((l) => l.assetName);

Widget host(Widget child) => AppScope(
      state: AppState(),
      child: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Directionality(textDirection: TextDirection.ltr, child: WidgetsApp(color: BaraColors.bg, builder: (_, _) => child)),
      ),
    );

void main() {
  test('every brand SVG parses (logo kit copies in assets/brand)', () {
    final files = Directory('assets/brand').listSync().whereType<File>().where((f) => f.path.endsWith('.svg')).toList();
    expect(files.length, 7);
    for (final f in files) {
      encodeSvg(xml: f.readAsStringSync(), debugName: f.path, enableClippingOptimizer: false, enableMaskingOptimizer: false, enableOverdrawOptimizer: false);
    }
  });

  testWidgets('BaraMark picks the small cut at 48 px and below, and the filled eye on dark', (t) async {
    await t.pumpWidget(host(const Column(children: [BaraMark(size: 48), BaraMark(size: 96), BaraMark(size: 96, onDark: true)])));
    expect(svgAssets(t), [BaraBrand.markSmall, BaraBrand.mark, BaraBrand.markOnDark]);
  });

  testWidgets('the wordmark is read as one word and can be a heading', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(const Center(child: BaraWordmark(header: true))));
    expect(find.bySemanticsLabel('BaraSteps'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('launch shows the app icon over the wordmark', (t) async {
    await t.pumpWidget(host(const A01Launch()));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(BaraAppIcon), findsOneWidget);
    expect(find.byType(BaraWordmark), findsOneWidget);
    expect(svgAssets(t), containsAll([BaraBrand.appIcon, BaraBrand.wordmark]));
    // Unmount, then let the auto-advance timer fire (it does nothing once unmounted).
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('profile ends with the small mark over the version', (t) async {
    await t.pumpWidget(host(const E48Profile()));
    await t.pump(const Duration(milliseconds: 600));
    await t.scrollUntilVisible(find.text('BaraSteps 0.1.0'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byType(BaraMark), findsOneWidget);
    expect(svgAssets(t), contains(BaraBrand.markSmall));
  });
}
