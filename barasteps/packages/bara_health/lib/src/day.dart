/// Calendar-day helpers. A day is `yyyy-MM-dd` in the device's current zone,
/// the same string the native side uses.
abstract final class BaraDay {
  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Formats the local calendar date of [time].
  static String format(DateTime time) {
    final local = time.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a day string into local midnight. Throws [FormatException].
  static DateTime parse(String day) {
    final match = _pattern.firstMatch(day);
    if (match == null) throw FormatException('Not a yyyy-MM-dd day', day);
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    final parsed = DateTime(y, m, d);
    if (parsed.year != y || parsed.month != m || parsed.day != d) {
      throw FormatException('Invalid calendar date', day);
    }
    return parsed;
  }

  /// The day [days] calendar days after [day] (negative goes back).
  /// Uses calendar arithmetic, so DST days are still one day.
  static String add(String day, int days) {
    final d = parse(day);
    return format(DateTime(d.year, d.month, d.day + days));
  }

  /// Inclusive list of days from [from] to [to]; empty when [from] > [to].
  static List<String> range(String from, String to) {
    final out = <String>[];
    var cursor = from;
    while (cursor.compareTo(to) <= 0) {
      out.add(cursor);
      cursor = add(cursor, 1);
    }
    return out;
  }
}
