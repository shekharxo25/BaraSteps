"""Builds the BaraSteps logo kit (Side-eye direction) into ../kit.
Run: python build_kit.py   (from brand/logo/tools)"""
import math
import os

import wordmark

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "kit")
os.makedirs(OUT, exist_ok=True)

CARAMEL, COCOA, VANILLA, PEACH, ESPRESSO, SAGE = "#C87539", "#8B492A", "#FFF5E9", "#F5DCC4", "#29231F", "#879B73"
CARAMEL_DARK = "#E39557"  # brighter caramel for dark backgrounds (3:1 on Espresso)


def capsule(cx, cy, length, th, deg):
    a = math.radians(deg); ux, uy = math.cos(a), math.sin(a); r = th / 2; h = length / 2 - r; nx, ny = -uy * r, ux * r
    p1 = (cx - ux * h, cy - uy * h); p2 = (cx + ux * h, cy + uy * h); f = lambda p: f"{p[0]:.2f} {p[1]:.2f}"
    return (f"M{f((p1[0]-nx, p1[1]-ny))}L{f((p2[0]-nx, p2[1]-ny))}A{r} {r} 0 0 1 {f((p2[0]+nx, p2[1]+ny))}"
            f"L{f((p1[0]+nx, p1[1]+ny))}A{r} {r} 0 0 1 {f((p1[0]-nx, p1[1]-ny))}Z")


def circ(cx, cy, r):
    return f"M{cx-r:.2f} {cy:.2f}A{r} {r} 0 1 0 {cx+r:.2f} {cy:.2f}A{r} {r} 0 1 0 {cx-r:.2f} {cy:.2f}Z"


def lidded_eye(cx, cy, r, lid_y):
    dx = math.sqrt(r * r - (lid_y - cy) ** 2)
    return f"M{cx-dx:.2f} {lid_y}H{cx+dx:.2f}A{r} {r} 0 1 1 {cx-dx:.2f} {lid_y}Z"


# Head in profile, facing right. Ear nub sits on the top line. Grid: 256, head 192 x 132.
HEAD = "M84 84H88A16 16 0 0 1 120 84H194A30 30 0 0 1 224 114V170A30 30 0 0 1 194 200H96A64 64 0 0 1 32 136A52 52 0 0 1 84 84Z"

# Full mark: lid lifted 3 units from round 2 so the look is cheeky, not judgy.
FULL_HOLES = " ".join([lidded_eye(160, 126, 17, 115), capsule(160, 96, 28, 8, -15), circ(209, 124, 6), capsule(200, 180, 22, 8, 15)])
FULL_PUPIL = (153, 129, 9)
# Small-size cut (48 px and below): bigger eye and nostril, no brow, no smirk.
SMALL_HOLES = " ".join([lidded_eye(160, 128, 22, 118), circ(208, 126, 8)])
SMALL_PUPIL = (151, 132, 12)

SHIFT = -6  # optical centring


FULL_EYE = lidded_eye(160, 126, 17, 115)
SMALL_EYE = lidded_eye(160, 128, 22, 118)


# Sleeping (small cut only): the eye closes to a soft bar, no pupil. Used by the night widget entry.
SLEEP_HOLES = " ".join([capsule(160, 130, 40, 10, 0), circ(208, 126, 8)])


def symbol_inner(body, pupil_colour=None, small=False, eye_white=None, sleeping=False):
    """eye_white: fill the eye socket (dark backgrounds), so the eye never reads inverted."""
    if sleeping:
        return f'<g transform="translate(0 {SHIFT})"><path fill="{body}" fill-rule="evenodd" d="{HEAD} {SLEEP_HOLES}"/></g>'
    holes, (px, py, pr) = (SMALL_HOLES, SMALL_PUPIL) if small else (FULL_HOLES, FULL_PUPIL)
    white = f'<path fill="{eye_white}" d="{SMALL_EYE if small else FULL_EYE}"/>' if eye_white else ""
    return (f'<g transform="translate(0 {SHIFT})">{white}<path fill="{body}" fill-rule="evenodd" d="{HEAD} {holes}"/>'
            f'<circle fill="{pupil_colour or body}" cx="{px}" cy="{py}" r="{pr}"/></g>')


def svg(vb, inner, title, w=None, h=None):
    x, y, vw, vh = vb
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{x} {y} {vw} {vh}" width="{w or vw}" height="{h or vh}">'
            f'<title>{title}</title>{inner}</svg>\n')


def write(name, text):
    with open(os.path.join(OUT, name), "w", encoding="utf-8") as fh:
        fh.write(text)


# ---- symbol
write("symbol.svg", svg((0, 0, 256, 256), symbol_inner("#000"), "BaraSteps"))
write("symbol-small.svg", svg((0, 0, 256, 256), symbol_inner("#000", small=True), "BaraSteps"))
write("symbol-colour.svg", svg((0, 0, 256, 256), symbol_inner(CARAMEL, ESPRESSO), "BaraSteps"))
write("symbol-colour-small.svg", svg((0, 0, 256, 256), symbol_inner(CARAMEL, ESPRESSO, small=True), "BaraSteps"))
write("symbol-espresso.svg", svg((0, 0, 256, 256), symbol_inner(ESPRESSO), "BaraSteps"))
write("symbol-on-dark.svg", svg((0, 0, 256, 256), symbol_inner(CARAMEL_DARK, ESPRESSO, eye_white=VANILLA), "BaraSteps"))
write("symbol-small-sleeping.svg", svg((0, 0, 256, 256), symbol_inner("#000", sleeping=True), "BaraSteps, sleeping"))
write("symbol-white.svg", svg((0, 0, 256, 256), symbol_inner("#FFFFFF"), "BaraSteps"))

# ---- wordmark
wm_black, WMW = wordmark.build("#000")
wm_espresso, _ = wordmark.build(ESPRESSO)
wm_vanilla, _ = wordmark.build(VANILLA)
PAD = 14  # stroke half-width + a hair, so round caps aren't clipped
write("wordmark.svg", svg((-PAD, 64 - PAD, WMW + 2 * PAD, 182 + 2 * PAD), wm_black, "BaraSteps"))
write("wordmark-espresso.svg", svg((-PAD, 64 - PAD, WMW + 2 * PAD, 182 + 2 * PAD), wm_espresso, "BaraSteps"))

# ---- horizontal lockup: symbol height ~1.07x cap height, sits on the baseline; gap = 1 head-height x 0.3
S_H = 1.45           # symbol scale
SYM_W = 192 * S_H   # head width 32..224
GAP = 44


def horizontal(body, pupil, word, eye_white=None):
    tx = -32 * S_H
    ty = 200 - (200 + SHIFT) * S_H   # head bottom on the baseline
    sym = f'<g transform="translate({tx:.2f} {ty:.2f}) scale({S_H})">{symbol_inner(body, pupil, eye_white=eye_white)}</g>'
    wm = f'<g transform="translate({SYM_W + GAP:.2f} 0)">{word}</g>'
    return sym + wm


HW = SYM_W + GAP + WMW
VB_H = (-PAD, 0, HW + 2 * PAD, 270)
write("lockup-horizontal.svg", svg(VB_H, horizontal("#000", None, wm_black), "BaraSteps"))
write("lockup-horizontal-colour.svg", svg(VB_H, horizontal(CARAMEL, ESPRESSO, wm_espresso), "BaraSteps"))
write("lockup-horizontal-on-dark.svg", svg(VB_H, horizontal(CARAMEL_DARK, ESPRESSO, wm_vanilla, eye_white=VANILLA), "BaraSteps"))

# ---- stacked lockup: symbol centred over the wordmark
S_S = 2.4; W_S = 0.62


def stacked(body, pupil, word):
    total_w = WMW * W_S
    sym_w = 192 * S_S
    sx = (total_w - sym_w) / 2 - 32 * S_S
    sym = f'<g transform="translate({sx:.2f} {-62 * S_S:.2f}) scale({S_S})">{symbol_inner(body, pupil)}</g>'
    sym_bottom = (194 - 62) * S_S
    wm = f'<g transform="translate(0 {sym_bottom + 40 - 64 * W_S:.2f}) scale({W_S})">{word}</g>'
    return sym, wm, sym_bottom + 40 + 182 * W_S


s1, w1, SH = stacked("#000", None, wm_black)
VB_S = (-PAD, -PAD, WMW * W_S + 2 * PAD, SH + 2 * PAD)
write("lockup-stacked.svg", svg(VB_S, s1 + w1, "BaraSteps"))
s2, w2, _ = stacked(CARAMEL, ESPRESSO, wm_espresso)
write("lockup-stacked-colour.svg", svg(VB_S, s2 + w2, "BaraSteps"))

# ---- app icons (full-bleed squares; iOS and Android apply their own corner masks)


def icon(bg, body, pupil, scale, small=True, dy=0, eye_white=None):
    # head is 192 wide; centre it optically (slightly above the geometric centre)
    k = 1024 / 256 * scale
    tx = 512 - 128 * k
    ty = 512 - 128 * k + dy
    return (f'<rect width="1024" height="1024" fill="{bg}"/>'
            f'<g transform="translate({tx:.2f} {ty:.2f}) scale({k:.4f})">{symbol_inner(body, pupil, small=small, eye_white=eye_white)}</g>')


write("app-icon-ios-1024.svg", svg((0, 0, 1024, 1024), icon(VANILLA, CARAMEL, ESPRESSO, 0.84, small=False, dy=-16), "BaraSteps app icon"))
write("app-icon-ios-dark-1024.svg", svg((0, 0, 1024, 1024), icon(ESPRESSO, CARAMEL_DARK, ESPRESSO, 0.84, small=False, dy=-16, eye_white=VANILLA), "BaraSteps app icon (dark)"))
write("app-icon-ios-tinted-1024.svg", svg((0, 0, 1024, 1024),
      '<rect width="1024" height="1024" fill="#000"/>' + icon("none", "#FFFFFF", None, 0.84, small=False, dy=-16)[len('<rect width="1024" height="1024" fill="none"/>'):],
      "BaraSteps app icon (tinted, greyscale source)"))
# Android adaptive icon: 108dp canvas, content inside the 66dp safe circle -> scale 0.58 of the full canvas
write("android-adaptive-foreground.svg", svg((0, 0, 1024, 1024),
      icon("none", CARAMEL, ESPRESSO, 0.58, small=True)[len('<rect width="1024" height="1024" fill="none"/>'):], "BaraSteps adaptive foreground"))
write("android-adaptive-background.svg", svg((0, 0, 1024, 1024), f'<rect width="1024" height="1024" fill="{VANILLA}"/>', "BaraSteps adaptive background"))
write("android-adaptive-monochrome.svg", svg((0, 0, 1024, 1024),
      icon("none", "#000", None, 0.58, small=True)[len('<rect width="1024" height="1024" fill="none"/>'):], "BaraSteps themed icon"))
print("kit written to", os.path.abspath(OUT))
