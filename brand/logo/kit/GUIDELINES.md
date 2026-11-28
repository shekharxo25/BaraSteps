# BaraSteps logo guidelines

## 1. The logo
**Idea:** Bara glances back at you, one brow up: *oh, you're walking today?* Cheeky, never sad, glad you came.

| Version | File | Use it for |
|---|---|---|
| Horizontal lockup (primary) | `lockup-horizontal-colour.svg` | Website header, App Store promo art, anywhere wide |
| Stacked lockup | `lockup-stacked-colour.svg` | Splash screen, square social posts, merch |
| Symbol | `symbol-colour.svg` | Widgets (medium and up), in-app, avatars |
| Small-size symbol | `symbol-colour-small.svg` | 48 px and below: small widgets, notifications, favicons |
| Wordmark | `wordmark-espresso.svg` | When Bara already appears nearby on the same screen |
| On dark backgrounds | `symbol-on-dark.svg`, `lockup-horizontal-on-dark.svg` | Dark mode, Espresso surfaces |
| One colour | `symbol.svg`, `symbol-small.svg`, `export/symbol/*-mono-*`, `*-white*` | Lock Screen widgets, tinted icons, embossing, single-ink print |

The **wordmark** is custom-drawn, not typed: monoline, round-ended letters on one radius family, and its **e** has a
crossbar tilted 15° like Bara's raised brow. Never retype "BaraSteps" in a font to stand in for it.

## 2. Two drawings: full and small
- **Full** (49 px and up): lidded eye with a pupil glancing back, raised brow, nostril and a small smile.
- **Small cut** (48 px and below): bigger eye and nostril, no brow, no smile. Brow and smile would fill in at that size.
- The app icon uses the full drawing because iOS shows it at 60 pt and up. Android adaptive icons, the favicon and the
  Lock Screen widgets use the small cut.

## 3. Clear space
Keep clear space equal to **the width of Bara's ear** (1/6 of the head's width) on every side. It scales with the logo.

## 4. Minimum size
| Version | Screen | Print |
|---|---|---|
| Horizontal lockup | 120 px wide | 30 mm wide |
| Stacked lockup | 64 px wide | 18 mm wide |
| Symbol (full) | 49 px | 12 mm |
| Symbol (small cut) | 16 px | 5 mm |

## 5. Colour
| Name | HEX | RGB | CMYK (naive; proof on press) | Role |
|---|---|---|---|---|
| Caramel | #C87539 | 200 117 57 | 0 41 71 22 | Bara on light backgrounds |
| Espresso | #29231F | 41 35 31 | 0 15 24 84 (ask the printer for a rich black) | Pupil, wordmark, dark surfaces |
| Vanilla | #FFF5E9 | 255 245 233 | 0 4 9 0 | Background, app icon, eye white |
| Dark Caramel | #E39557 | 227 149 87 | 0 34 62 11 | Bara on dark backgrounds |
| Peach | #F5DCC4 | 245 220 196 | 0 10 20 4 | Supporting surfaces only, never behind the logo |

Pantone matches have not been chosen. Pick them against a printed swatch book, not from a screen.

**Approved pairs** (WCAG contrast):
- Caramel Bara + Espresso type on Vanilla: 3.2:1 for the mark, 14.4:1 for the type.
- Dark Caramel Bara with a Vanilla eye on Espresso: 6.4:1.
- One colour: Espresso on Vanilla, Vanilla on Espresso, black on white, white on black.

**On dark backgrounds, always use the `on-dark` files.** They fill the eye with Vanilla so the pupil never turns light.
The one-colour files leave the eye as a cut-out, which is correct where the system tints them (iOS tinted mode, Lock
Screen, Android themed icons).

## 6. App icons
| Platform | File | Notes |
|---|---|---|
| iOS light | `export/app-icons/ios-1024.png` | Full-bleed square, no corners: iOS masks it |
| iOS dark | `export/app-icons/ios-dark-1024.png` | Espresso background, Vanilla eye |
| iOS tinted | `export/app-icons/ios-tinted-1024.png` | Greyscale source, iOS applies the tint |
| Android adaptive | `export/app-icons/android-adaptive-{foreground,background,monochrome}-432.png` (+ SVGs) | Bara sits inside the 66 dp safe zone; monochrome is for themed icons |
| Web / PWA | `export/symbol/favicon.ico`, `favicon.svg`, `apple-touch-icon.png`, `icon-192/512.png`, `maskable-512.png`, `site.webmanifest`, `head-snippet.html` | Small cut |

## 7. Typography around the logo
The app uses **Nunito** (SIL Open Font License) for numbers and headings, and the platform system font for text. The
wordmark is not Nunito; it's custom artwork.

## 8. Don'ts
- Don't flip Bara to face left. Bara looks back at you from the right-facing profile.
- Don't make Bara look cross, sad or tired: don't lower the brow, close the eye or remove the smile on the full drawing.
- Don't stretch, rotate, outline, add shadows or gradients, or put the logo on busy photos without a Vanilla container.
- Don't rearrange or resize the parts of a lockup. Use the supplied files.
- Don't recolour outside the palette. Bara is never green, blue or red.

## 9. In the app
The logo appears only where the brand itself speaks. Everywhere else Bara is the illustrated character (`BaraArt`).

| Place | What shows |
|---|---|
| iOS and Android home screen | App icon (iOS light, dark and tinted; Android adaptive with themed monochrome) |
| Native splash (iOS launch screen, Android 11 and below, Android 12+ splash API) | Full mark on Vanilla; filled-eye mark on Espresso in dark mode |
| A01 Launch | App icon over the wordmark |
| A02 Welcome | Wordmark in Cocoa (Bara the character is right below) |
| E48 Profile | Small mark over the version line |
| Lock Screen rectangular widget (iOS native and the Flutter preview) | One-colour small cut; the eye closes at night |
| Web preview | Favicon, PWA icons, manifest and theme colour |

Flutter code uses `lib/core/brand.dart`: `BaraAppIcon`, `BaraMark` (picks the small cut at 48 px and below),
`BaraGlyph` (one colour) and `BaraWordmark`. Artwork lives in `assets/brand/`.

To regenerate after a logo change, from `brand/logo/tools`:
1. `python build_kit.py`: the kit SVGs.
2. Re-export the PNGs (section 6 files) with the logo-design skill's `export_variants.py` and `render_png.py`.
3. `python wire_app_icons.py`: iOS AppIcon and Android adaptive icon.
4. `python integrate_app.py`: Flutter assets, native splash, widget glyphs, web icons.

## 10. Masters and open items
- Masters: SVG in this folder, regenerated by `../tools/build_kit.py` (run `python build_kit.py` from `brand/logo/tools`).
- The wordmark is built from round-capped **strokes**. Screens render it exactly. For print, outline the strokes once in
  Figma or Illustrator (*Outline stroke*) and save PDF/EPS masters.
- **Trademark:** design alone can't clear a mark. Run a professional search on the symbol and the name "BaraSteps"
  before launch.
