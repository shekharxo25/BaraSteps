// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

void main() {
  test('every Bara and scene SVG parses', () {
    final files = [...Directory('assets/bara').listSync(), ...Directory('assets/scenes').listSync()].whereType<File>().where((f) => f.path.endsWith('.svg'));
    final failures = <String>[];
    for (final f in files) {
      try {
        encodeSvg(xml: f.readAsStringSync(), debugName: f.path, enableClippingOptimizer: false, enableMaskingOptimizer: false, enableOverdrawOptimizer: false);
      } catch (e) {
        failures.add('${f.path}: $e');
      }
    }
    expect(failures, isEmpty, reason: failures.take(5).join('\n'));
  });
}
