import 'package:bara_health/bara_health.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('format pads and uses the local date', () {
    expect(BaraDay.format(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
  });

  test('parse rejects malformed and impossible dates', () {
    expect(BaraDay.parse('2026-02-28'), DateTime(2026, 2, 28));
    expect(() => BaraDay.parse('2026-2-28'), throwsFormatException);
    expect(() => BaraDay.parse('2026-02-30'), throwsFormatException);
    expect(() => BaraDay.parse('yesterday'), throwsFormatException);
  });

  test('add crosses months, years and leap days', () {
    expect(BaraDay.add('2026-12-31', 1), '2027-01-01');
    expect(BaraDay.add('2028-03-01', -1), '2028-02-29');
    expect(BaraDay.add('2026-11-26', -29), '2026-10-28');
  });

  test('range is inclusive and empty when reversed', () {
    expect(BaraDay.range('2026-10-30', '2026-11-02'), [
      '2026-10-30',
      '2026-10-31',
      '2026-11-01',
      '2026-11-02',
    ]);
    expect(BaraDay.range('2026-11-02', '2026-11-01'), isEmpty);
    expect(BaraDay.range('2026-10-28', '2026-11-26'), hasLength(30));
  });
}
