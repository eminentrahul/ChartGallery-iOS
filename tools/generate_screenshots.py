#!/usr/bin/env python3
"""Render README screenshots of ChartGallery as SVG (390x844, iPhone size).

These are faithful rendered previews of the SwiftUI screens (same layout,
colours and sample data) so the README can show the app without a simulator.
Regenerate with:  python3 tools/generate_screenshots.py
"""
import math
import pathlib
import random

OUT = pathlib.Path(__file__).resolve().parent.parent / "Screenshots"
OUT.mkdir(exist_ok=True)

W, H = 390, 844
BG = "#F2F2F7"
CARD = "#FFFFFF"
INK = "#111118"
SUB = "#6B6B76"
ACCENT = "#5957FA"
TEAL = "#0DBFB8"
GREEN = "#21C45E"
RED = "#F04545"
ORANGE = "#FA913D"
PINK = "#ED4799"
YELLOW = "#EBB308"
PALETTE = [ACCENT, TEAL, ORANGE, PINK, GREEN, YELLOW, RED, "#73BFFA"]
FONT = "-apple-system, 'SF Pro Text', 'Segoe UI', Roboto, Helvetica, Arial, sans-serif"


def esc(text):
    return str(text).replace("&", "&amp;").replace("<", "&lt;")


def text(x, y, s, size=14, fill=INK, weight=400, anchor="start"):
    return (f'<text x="{x}" y="{y}" font-family="{FONT}" font-size="{size}" '
            f'font-weight="{weight}" fill="{fill}" text-anchor="{anchor}">{esc(s)}</text>')


def rrect(x, y, w, h, r, fill, opacity=1):
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" '
            f'fill="{fill}" opacity="{opacity}"/>')


def line(points, color, width=3, opacity=1, dash=""):
    pts = " ".join(f"{x:.1f},{y:.1f}" for x, y in points)
    dash_attr = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<polyline points="{pts}" fill="none" stroke="{color}" stroke-width="{width}" '
            f'stroke-linecap="round" stroke-linejoin="round" opacity="{opacity}"{dash_attr}/>')


def smooth_path(points):
    """Catmull-Rom -> cubic bezier path through points."""
    if len(points) < 3:
        return "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in points)
    d = f"M{points[0][0]:.1f} {points[0][1]:.1f}"
    for i in range(len(points) - 1):
        p0 = points[max(0, i - 1)]
        p1, p2 = points[i], points[i + 1]
        p3 = points[min(len(points) - 1, i + 2)]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f" C{c1[0]:.1f} {c1[1]:.1f}, {c2[0]:.1f} {c2[1]:.1f}, {p2[0]:.1f} {p2[1]:.1f}"
    return d


def phone(title, active_tab, body):
    tabs = ["Gallery", "Trading", "Data", "Playground", "Guide"]
    tab_svg = [rrect(0, H - 84, W, 84, 0, "#FFFFFF", 0.96),
               f'<rect x="0" y="{H-84}" width="{W}" height="1" fill="#DDDDE3"/>']
    for i, name in enumerate(tabs):
        cx = W * (i + 0.5) / len(tabs)
        color = ACCENT if i == active_tab else "#9A9AA5"
        iy = H - 66
        if i == 0:      # grid
            tab_svg.append("".join(rrect(cx - 11 + (j % 2) * 13, iy + (j // 2) * 13, 10, 10, 2.5, color) for j in range(4)))
        elif i == 1:    # trend line
            tab_svg.append(line([(cx - 13, iy + 18), (cx - 4, iy + 9), (cx + 3, iy + 13), (cx + 13, iy + 2)], color, 3))
        elif i == 2:    # scatter dots
            tab_svg.append("".join(f'<circle cx="{cx+dx}" cy="{iy+dy}" r="3.2" fill="{color}"/>'
                                   for dx, dy in [(-10, 16), (-4, 10), (2, 13), (8, 5), (12, 8)]))
        elif i == 3:    # sliders
            for j, knob in enumerate([-6, 5, -2]):
                ly = iy + 3 + j * 8
                tab_svg.append(f'<line x1="{cx-12}" y1="{ly}" x2="{cx+12}" y2="{ly}" stroke="{color}" stroke-width="2.5" stroke-linecap="round"/>')
                tab_svg.append(f'<circle cx="{cx+knob}" cy="{ly}" r="3.6" fill="{color}"/>')
        else:
            tab_svg.append(text(cx, iy + 19, "?", 21, color, 700, "middle"))
        tab_svg.append(text(cx, H - 28, name, 10, color, 600 if i == active_tab else 400, "middle"))
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
<rect width="{W}" height="{H}" fill="{BG}"/>
{text(28, 34, "9:41", 15, INK, 700)}
{rrect(316, 22, 22, 11, 3, INK)}<rect x="340" y="25" width="3" height="5" rx="1.5" fill="{INK}"/>
{text(24, 84, title, 32, INK, 800)}
{body}
{''.join(tab_svg)}
<rrect x="135" y="{H-14}" width="120" height="5" rx="2.5" fill="{INK}"/>
</svg>'''


def card(x, y, w, h):
    return rrect(x, y, w, h, 18, CARD)


# ---------------------------------------------------------------- gallery
def mini_glyph(kind, x, y, color):
    """Tiny chart pictogram inside a gallery card."""
    if kind == "line":
        pts = [(x, y + 26), (x + 16, y + 16), (x + 32, y + 20), (x + 48, y + 6), (x + 64, y + 10)]
        return line(pts, color, 3.5)
    if kind == "bar":
        return "".join(rrect(x + i * 15, y + 30 - h, 10, h, 3, color)
                       for i, h in enumerate([14, 24, 18, 30]))
    if kind == "pie":
        return (f'<circle cx="{x+18}" cy="{y+16}" r="16" fill="none" stroke="{color}" stroke-width="9" '
                f'stroke-dasharray="62 40" transform="rotate(-90 {x+18} {y+16})"/>'
                f'<circle cx="{x+18}" cy="{y+16}" r="16" fill="none" stroke="{ORANGE}" stroke-width="9" '
                f'stroke-dasharray="24 78" stroke-dashoffset="-64" transform="rotate(-90 {x+18} {y+16})"/>')
    if kind == "candle":
        out = []
        for i, (top, bot, up) in enumerate([(8, 24, True), (14, 30, False), (4, 18, True), (10, 26, True)]):
            cx = x + 8 + i * 17
            c = GREEN if up else RED
            out.append(f'<line x1="{cx}" y1="{y+top-5}" x2="{cx}" y2="{y+bot+5}" stroke="{c}" stroke-width="2.5"/>')
            out.append(rrect(cx - 6, y + top, 12, bot - top, 2, c))
        return "".join(out)
    if kind == "scatter":
        rnd = random.Random(3)
        return "".join(f'<circle cx="{x+rnd.uniform(0,64):.0f}" cy="{y+30-rnd.uniform(0,28):.0f}" r="3.5" fill="{color}" opacity="0.8"/>'
                       for _ in range(14))
    if kind == "heat":
        rnd = random.Random(5)
        return "".join(rrect(x + (i % 5) * 14, y + (i // 5) * 12, 11, 9, 2, GREEN, 0.15 + rnd.random() * 0.85)
                       for i in range(15))
    if kind == "funnel":
        return "".join(rrect(x + i * 8, y + i * 11, 64 - i * 16, 8, 3, PALETTE[i]) for i in range(3))
    if kind == "gauge":
        return (f'<path d="M{x} {y+28} A32 32 0 0 1 {x+64} {y+28}" fill="none" stroke="{color}" '
                f'stroke-width="9" stroke-linecap="round"/>'
                f'<line x1="{x+32}" y1="{y+28}" x2="{x+50}" y2="{y+10}" stroke="{INK}" stroke-width="3.5" stroke-linecap="round"/>')
    return ""


def gallery():
    body = [text(24, 116, "30 chart types, one app", 19, INK, 700),
            text(24, 140, "Trading · Data Science · Business · Basics", 13, SUB)]
    # search bar
    body.append(rrect(24, 156, W - 48, 40, 12, "#E3E3EA"))
    body.append(text(42, 181, "Search charts — try “funnel”", 14, SUB))
    cards = [
        ("line", "Line Chart", "Trends over time", ACCENT),
        ("candle", "Candlestick", "OHLC per period", GREEN),
        ("bar", "Bar Chart", "Compare categories", ORANGE),
        ("pie", "Donut Chart", "Share of a whole", PINK),
        ("scatter", "Scatter Plot", "Correlation", TEAL),
        ("heat", "Heatmap", "Intensity grid", GREEN),
        ("funnel", "Funnel", "Conversion stages", ACCENT),
        ("gauge", "Gauge", "KPI vs target", ORANGE),
    ]
    for i, (kind, name, sub, color) in enumerate(cards):
        cx = 24 + (i % 2) * 178
        cy = 214 + (i // 2) * 128
        body.append(card(cx, cy, 164, 114))
        body.append(mini_glyph(kind, cx + 18, cy + 16, color))
        body.append(text(cx + 16, cy + 78, name, 15, INK, 700))
        body.append(text(cx + 16, cy + 98, sub, 11.5, SUB))
    return phone("ChartGallery", 0, "".join(body))


# ---------------------------------------------------------------- trading
def candles_data(n=26, seed=42):
    rnd = random.Random(seed)
    price, out = 1240.0, []
    for _ in range(n):
        drift = (rnd.random() - 0.44) * 46
        o, c = price, price + drift
        out.append((o, max(o, c) + rnd.random() * 18, min(o, c) - rnd.random() * 18, c,
                    40 + rnd.random() * 90 + abs(drift)))
        price = c
    return out


def trading():
    body = [text(24, 112, "NIFTY 50", 12, SUB, 700),
            text(24, 148, "24,812.45", 34, INK, 800),
            text(W - 24, 148, "+0.84%", 17, GREEN, 700, "end")]
    # candlestick card
    body.append(card(24, 168, W - 48, 300))
    body.append(text(42, 196, "Candlesticks", 14, INK, 700))
    body.append(text(W - 42, 196, "O 1382  H 1410  L 1371  C 1404", 10.5, SUB, 400, "end"))
    data = candles_data()
    lo, hi = min(d[2] for d in data), max(d[1] for d in data)
    x0, y0, pw, ph = 42, 214, W - 84, 200

    def yy(p):
        return y0 + ph * (1 - (p - lo) / (hi - lo))

    for i in range(5):
        gy = y0 + ph * i / 4
        body.append(f'<line x1="{x0}" y1="{gy}" x2="{x0+pw}" y2="{gy}" stroke="#E4E4EA" stroke-width="1"/>')
    step = pw / len(data)
    for i, (o, h, l, c, v) in enumerate(data):
        cx = x0 + step * (i + 0.5)
        col = GREEN if c >= o else RED
        body.append(f'<line x1="{cx:.1f}" y1="{yy(h):.1f}" x2="{cx:.1f}" y2="{yy(l):.1f}" stroke="{col}" stroke-width="1.6"/>')
        body.append(rrect(cx - step * 0.31, yy(max(o, c)), step * 0.62,
                          max(2.5, yy(min(o, c)) - yy(max(o, c))), 1.5, col))
    # volume bars
    vmax = max(d[4] for d in data)
    for i, (o, h, l, c, v) in enumerate(data):
        cx = x0 + step * (i + 0.5)
        bh = 34 * v / vmax
        body.append(rrect(cx - step * 0.31, 456 - bh, step * 0.62, bh, 1.5,
                          GREEN if c >= o else RED, 0.55))
    body.append(text(42, 462, "", 10, SUB))
    # sparkline watchlist cards
    watch = [("RELIANCE", "₹2,941", "+2.14%", GREEN, [8, 10, 9, 12, 14, 13, 17]),
             ("SENSEX", "81,455", "-0.32%", RED, [20, 19, 21, 18, 17, 18, 16])]
    for i, (name, price, chg, col, vals) in enumerate(watch):
        cx = 24 + i * 178
        body.append(card(cx, 484, 164, 128))
        body.append(text(cx + 16, 510, name, 11, SUB, 700))
        body.append(text(cx + 16, 534, price, 18, INK, 800))
        pts = [(cx + 16 + j * 22, 586 - (v - 6) * 2.6) for j, v in enumerate(vals)]
        body.append(f'<path d="{smooth_path(pts)}" fill="none" stroke="{col}" stroke-width="2.5" stroke-linecap="round"/>')
        body.append(text(cx + 16, 604, chg, 12, col, 700))
    # donut allocation strip
    body.append(card(24, 628, W - 48, 108))
    body.append(text(42, 656, "Portfolio Allocation", 14, INK, 700))
    shares = [45, 25, 15, 10, 5]
    labels = ["Stocks", "MFs", "Gold", "Crypto", "Cash"]
    offset = 0
    circ = 2 * math.pi * 30
    for i, share in enumerate(shares):
        dash = circ * share / 100
        body.append(f'<circle cx="86" cy="694" r="30" fill="none" stroke="{PALETTE[i]}" stroke-width="15" '
                    f'stroke-dasharray="{max(dash-2,1):.1f} {circ-dash+2:.1f}" stroke-dashoffset="{-offset:.1f}" '
                    f'transform="rotate(-90 86 694)"/>')
        offset += dash
        ly = 678 + (i % 3) * 20
        lx = 140 + (i // 3) * 108
        body.append(rrect(lx, ly - 10, 11, 11, 3, PALETTE[i]))
        body.append(text(lx + 17, ly, f"{labels[i]} {share}%", 12, INK, 600))
    return phone("Trading", 1, "".join(body))


# ---------------------------------------------------------------- data science
def data_science():
    body = [text(24, 114, "Correlation, distribution, density & spread", 13, SUB)]
    # scatter card
    body.append(card(24, 132, W - 48, 252))
    body.append(text(42, 160, "Scatter · study hours vs score", 14, INK, 700))
    rnd = random.Random(7)
    x0, y0, pw, ph = 52, 182, W - 96, 168
    for i in range(4):
        gy = y0 + ph * i / 3
        body.append(f'<line x1="{x0}" y1="{gy:.0f}" x2="{x0+pw}" y2="{gy:.0f}" stroke="#E4E4EA"/>')
    for _ in range(60):
        x = rnd.random() * 10
        y = 1.6 * x + rnd.random() * 6
        body.append(f'<circle cx="{x0 + pw * x / 10:.0f}" cy="{y0 + ph * (1 - y / 24):.0f}" r="4" fill="{ACCENT}" opacity="0.72"/>')
    body.append(line([(x0, y0 + ph * (1 - 3 / 24)), (x0 + pw, y0 + ph * (1 - 19 / 24))], ORANGE, 2.5, 1, "7 5"))
    body.append(text(x0 + pw / 2, y0 + ph + 24, "Study hours / day", 11, SUB, 400, "middle"))
    # heatmap card
    body.append(card(24, 400, W - 48, 196))
    body.append(text(42, 428, "Heatmap · commits by hour", 14, INK, 700))
    base = [[0.05, 0.02, 0.45, 0.80, 0.95, 0.40], [0.04, 0.02, 0.52, 0.85, 1.00, 0.45],
            [0.06, 0.03, 0.48, 0.78, 0.92, 0.50], [0.05, 0.02, 0.55, 0.88, 0.97, 0.55],
            [0.08, 0.03, 0.50, 0.82, 0.85, 0.70], [0.25, 0.05, 0.30, 0.55, 0.60, 0.85],
            [0.20, 0.04, 0.22, 0.45, 0.50, 0.60]]
    days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    for d in range(7):
        hy = 446 + d * 20
        body.append(text(42, hy + 13, days[d], 10.5, SUB, 700))
        for b in range(6):
            body.append(rrect(82 + b * 44, hy, 38, 15, 4, GREEN, 0.08 + base[d][b] * 0.92))
    # histogram card
    body.append(card(24, 612, W - 48, 124))
    body.append(text(42, 640, "Histogram · exam scores", 14, INK, 700))
    bins = [2, 4, 7, 9, 8, 5, 3]
    for i, count in enumerate(bins):
        bh = count * 6.2
        body.append(rrect(56 + i * 42, 720 - bh, 30, bh, 4, ACCENT, 0.55 + i * 0.06))
        body.append(text(71 + i * 42, 714 - bh, str(count), 10, SUB, 700, "middle"))
    return phone("Data Science", 2, "".join(body))


# ---------------------------------------------------------------- funnel detail
def funnel_detail():
    body = [text(24, 112, "‹ Gallery", 15, ACCENT, 600)]
    body.append(card(24, 130, W - 48, 318))
    stages = [("Visited app store", "100k", 1.00), ("Installed", "62k", 0.62),
              ("Signed up", "41k", 0.41), ("First purchase", "18.5k", 0.185),
              ("Subscribed", "7.2k", 0.072)]
    for i, (name, users, frac) in enumerate(stages):
        inset = (1 - frac) * 78
        sy = 152 + i * 62
        body.append(rrect(42 + inset, sy, W - 84 - inset * 2, 42, 10, PALETTE[i], 0.92))
        body.append(text(56 + inset, sy + 27, name, 13, "#FFFFFF", 700))
        body.append(text(W - 56 - inset, sy + 27, users, 13, "#FFFFFF", 700, "end"))
        if i < len(stages) - 1:
            drop = int((1 - stages[i + 1][2] / frac) * 100)
            body.append(text(W / 2, sy + 58, f"-{drop}% drop", 10.5, RED, 700, "middle"))
    infos = [("Best for", "Conversion through stages"),
             ("Used in", "Signup flows, sales pipelines"),
             ("How to read it", "Each stage is narrower than the last; the\nbiggest drop is your biggest leak."),
             ("Built with", "Custom SwiftUI shapes")]
    iy = 460
    for title, desc in infos:
        h = 78 if "\n" in desc else 62
        body.append(card(24, iy, W - 48, h))
        body.append(text(42, iy + 26, title, 13.5, ACCENT, 700))
        for j, ln in enumerate(desc.split("\n")):
            body.append(text(42, iy + 48 + j * 18, ln, 13, INK))
        iy += h + 10
    return phone("Funnel Chart", 0, "".join(body))



# ---------------------------------------------------------------- playground
def playground():
    body = [text(24, 112, "Edit values — chart redraws live", 13, SUB)]
    # chart card (bar)
    body.append(card(24, 128, W - 48, 248))
    values = [("Jan", 42), ("Feb", 55), ("Mar", 48), ("Apr", 70), ("May", 66), ("Jun", 82)]
    for i, (label, v) in enumerate(values):
        bx = 52 + i * 50
        bh = v * 2.05
        body.append(rrect(bx, 330 - bh, 32, bh, 6, ACCENT, 0.92))
        body.append(text(bx + 16, 322 - bh, str(v), 11, SUB, 700, "middle"))
        body.append(text(bx + 16, 352, label, 11, SUB, 400, "middle"))
    # stats row
    stats = [("363", "Total"), ("60.5", "Average"), ("82", "Max"), ("+95%", "Change")]
    for i, (value, label) in enumerate(stats):
        sx = 24 + i * 88
        body.append(card(sx, 390, 78, 58))
        body.append(text(sx + 39, 416, value, 16, GREEN if label == "Change" else INK, 800, "middle"))
        body.append(text(sx + 39, 436, label, 10, SUB, 400, "middle"))
    # chart type chips
    body.append(text(24, 478, "Chart type", 15, INK, 700))
    chips = ["Line", "Area", "Bar", "Pie", "Donut"]
    cx = 24
    for chip in chips:
        w = 26 + len(chip) * 8
        active = chip == "Bar"
        body.append(rrect(cx, 490, w, 34, 17, ACCENT if active else CARD))
        body.append(text(cx + w / 2, 512, chip, 13, "#FFFFFF" if active else INK, 700, "middle"))
        cx += w + 8
    # data sliders
    body.append(card(24, 538, W - 48, 198))
    body.append(text(42, 566, "Data", 15, INK, 700))
    body.append(text(W - 42, 566, "Randomize · Reset", 11.5, ACCENT, 700, "end"))
    for i, (label, v) in enumerate(values[:4]):
        sy = 596 + i * 36
        body.append(rrect(42, sy - 14, 46, 26, 6, BG))
        body.append(text(65, sy + 4, label, 12, INK, 700, "middle"))
        body.append(rrect(104, sy - 3, 196, 6, 3, "#E3E3EA"))
        body.append(rrect(104, sy - 3, 196 * v / 100, 6, 3, ACCENT))
        body.append(f'<circle cx="{104 + 196 * v / 100:.0f}" cy="{sy}" r="11" fill="#FFFFFF" stroke="#DDDDE3"/>')
        body.append(text(330, sy + 5, str(v), 13, INK, 700, "middle"))
    return phone("Playground", 3, "".join(body))

SCREENS = {
    "01-gallery.svg": gallery,
    "02-trading.svg": trading,
    "03-data-science.svg": data_science,
    "04-funnel-detail.svg": funnel_detail,
    "05-playground.svg": playground,
}

if __name__ == "__main__":
    for name, fn in SCREENS.items():
        path = OUT / name
        path.write_text(fn(), encoding="utf-8")
        print("wrote", path)
