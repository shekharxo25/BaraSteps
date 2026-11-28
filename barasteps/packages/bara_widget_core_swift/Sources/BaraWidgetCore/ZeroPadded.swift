/// `n` as decimal digits, left-padded with zeros to `width` (no C formatting,
/// so it behaves the same on every platform).
func zeroPadded(_ n: Int, _ width: Int) -> String {
  let s = String(n)
  return s.count >= width ? s : String(repeating: "0", count: width - s.count) + s
}
