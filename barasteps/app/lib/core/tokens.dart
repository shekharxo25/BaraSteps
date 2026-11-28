import 'package:flutter/widgets.dart';

/// BaraSteps colour tokens. Mirrors `barasteps.css` on the design canvas.
abstract final class BaraColors {
  // Brand
  static const vanilla = Color(0xFFFFF5E9);
  static const peach = Color(0xFFF5DCC4);
  static const caramel = Color(0xFFC87539); // fills only, never small text
  static const cocoa = Color(0xFF8B492A);
  static const sage = Color(0xFF879B73);
  static const espresso = Color(0xFF29231F);

  // Semantic
  static const bg = Color(0xFFFFF5E9);
  static const bg2 = Color(0xFFFBEBDA);
  static const surface = Color(0xFFFFFCF7);
  static const elevated = Color(0xFFFFFFFF);
  static const text = Color(0xFF29231F);
  static const text2 = Color(0xFF6E5D51);
  static const text3 = Color(0xFF7D6A5C);
  static const caramelInk = Color(0xFFA85D27);
  static const sageInk = Color(0xFF5C6E4B);
  static const sageStrong = Color(0xFF6F855C);
  static const sageSoft = Color(0xFFE3E8D7);
  static const peachSoft = Color(0xFFFBEBDA);
  static const success = Color(0xFF5C6E4B);
  static const warning = Color(0xFF9A6A12);
  static const warningSoft = Color(0xFFF8E7C2);
  static const error = Color(0xFFB3402E);
  static const errorSoft = Color(0xFFF8DFD8);
  static const disabledBg = Color(0xFFEDE2D5);
  static const disabledText = Color(0xFFA39385);
  static const sep = Color(0x1A29231F); // rgba(41,35,31,.10)
  static const track = Color(0x1429231F); // rgba(41,35,31,.08)
  static const heart = Color(0xFFE5484D);
}

abstract final class BaraShadows {
  static const sh1 = [
    BoxShadow(color: Color(0x0D29231F), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0F29231F), offset: Offset(0, 6), blurRadius: 20),
  ];
  static const sh2 = [
    BoxShadow(color: Color(0x0F29231F), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x1A29231F), offset: Offset(0, 16), blurRadius: 40),
  ];
}

/// Type scale. `display` roles use Nunito (stand-in for SF Pro Rounded),
/// text roles use Inter (stand-in for SF Pro Text).
abstract final class BaraText {
  static const _fr = 'Nunito';
  static const _ft = 'Inter';
  static const tab = [FontFeature.tabularFigures()];

  static const lt = TextStyle(fontFamily: _fr, fontWeight: FontWeight.w700, fontSize: 34, height: 41 / 34, color: BaraColors.text);
  static const heroNum = TextStyle(fontFamily: _fr, fontWeight: FontWeight.w800, fontSize: 56, height: 60 / 56, letterSpacing: -.5, fontFeatures: tab, color: BaraColors.text);
  static const bigNum = TextStyle(fontFamily: _fr, fontWeight: FontWeight.w800, fontSize: 40, height: 44 / 40, fontFeatures: tab, color: BaraColors.text);
  static const t1 = TextStyle(fontFamily: _fr, fontWeight: FontWeight.w700, fontSize: 28, height: 34 / 28, color: BaraColors.text);
  static const t2 = TextStyle(fontFamily: _fr, fontWeight: FontWeight.w700, fontSize: 22, height: 28 / 22, color: BaraColors.text);
  static const t3 = TextStyle(fontFamily: _fr, fontWeight: FontWeight.w700, fontSize: 20, height: 25 / 20, color: BaraColors.text);
  static const hl = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w600, fontSize: 17, height: 22 / 17, color: BaraColors.text);
  static const body = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w400, fontSize: 17, height: 24 / 17, color: BaraColors.text);
  static const call = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w400, fontSize: 16, height: 22 / 16, color: BaraColors.text);
  static const sub = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w400, fontSize: 15, height: 20 / 15, color: BaraColors.text);
  static const subb = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w600, fontSize: 15, height: 20 / 15, color: BaraColors.text);
  static const fn = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w400, fontSize: 13, height: 18 / 13, color: BaraColors.text);
  static const cap = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w500, fontSize: 12, height: 16 / 12, color: BaraColors.text);
  static const sec = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w600, fontSize: 13, height: 18 / 13, color: BaraColors.text2);
  static const navTitle = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w600, fontSize: 17, height: 22 / 17, color: BaraColors.text);
  static const button = TextStyle(fontFamily: _ft, fontWeight: FontWeight.w600, fontSize: 17, height: 22 / 17);

  /// Rounded display face for numbers inside text roles (`.r` class).
  static TextStyle rounded(TextStyle s) => s.copyWith(fontFamily: _fr);
  static TextStyle num(TextStyle s) => s.copyWith(fontFeatures: tab);
}

/// Screen geometry from the canvas: every screen is 390 × 844 pt.
abstract final class BaraGeo {
  static const screenW = 390.0;
  static const screenH = 844.0;
  static const safeTop = 59.0;
  static const navH = 52.0;
  static const pad = 20.0;
}
