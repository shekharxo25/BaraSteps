"""Custom BaraSteps wordmark: monoline rounded geometric letters, built from arcs and lines.
Baseline y=200, x-height 96 (top 104), cap 136 (top 64), stroke 26, round caps/joins.
Returns (svg_inner, width). Centerline geometry; outer edges sit on the metric lines."""
W = 26; h = W/2
def B(x):
    s = x + h
    return (f"M{s} 187V77H{s+34}A25.5 25.5 0 0 1 {s+34} 128H{s}M{s} 128H{s+38}A29.5 29.5 0 0 1 {s+38} 187H{s}"
            ), 38+29.5+W
def a(x):
    c = x + h + 35
    return (f"M{c-35} 152A35 35 0 1 0 {c+35} 152A35 35 0 1 0 {c-35} 152M{c+35} 117V187"), 70+W
def r(x):
    s = x + h
    return (f"M{s} 187V117M{s} 147A30 30 0 0 1 {s+30} 117H{s+34}"), 34+W
def S(x):
    c = x + h + 27.5
    return (f"M{c+23.8} 90.75A27.5 27.5 0 1 0 {c} 132A27.5 27.5 0 1 1 {c-23.8} 173.25"), 55+W
def t(x):
    s = x + h + 18
    return (f"M{s} 80V166A21 21 0 0 0 {s+21} 187H{s+26}M{s-18} 117H{s+28}"), 18+28+W
def e(x):
    c = x + h + 35
    # crossbar tilted 15 degrees, like Bara's raised brow
    return (f"M{c-33.81} 161.06L{c+33.81} 142.94A35 35 0 1 0 {c+17.5} 182.31"), 70+W
def p(x):
    s = x + h
    return (f"M{s} 117V246M{s} 152A35 35 0 1 0 {s+70} 152A35 35 0 1 0 {s} 152"), 70+W
def s_(x):
    c = x + h + 17.5
    return (f"M{c+16.44} 128.01A17.5 17.5 0 1 0 {c} 152A17.5 17.5 0 1 1 {c-16.44} 175.99"), 35+W
# optical spacing (gap between outer edges), tuned by eye
SEQ = [(B, 0), (a, 18), (r, 18), (a, 14), (S, 34), (t, 10), (e, 12), (p, 18), (s_, 18)]
def build(colour="#000"):
    x = 0; ds = []
    for f, gap in SEQ:
        x += gap; d, w = f(x); ds.append(d); x += w
    path = " ".join(ds)
    return (f'<path fill="none" stroke="{colour}" stroke-width="{W}" stroke-linecap="round" stroke-linejoin="round" d="{path}"/>', x)
if __name__ == "__main__":
    inner, w = build()
    open("wordmark-test.svg", "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 40 {w+40} 230" width="{w+40}" height="230">{inner}</svg>')
    print("width", w)
