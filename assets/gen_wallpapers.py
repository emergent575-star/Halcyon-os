#!/usr/bin/env python3
"""Generates the Lantern OS 'sky lanterns' wallpapers (SVG; render with rsvg-convert)."""
import math
import random


def wall(name, W, H, seed, n):
    random.seed(seed)
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>',
         '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0B0918"/>'
         '<stop offset="0.45" stop-color="#1E1638"/><stop offset="0.8" stop-color="#4A2546"/>'
         '<stop offset="1" stop-color="#7C3A2E"/></linearGradient>',
         '<radialGradient id="lg"><stop offset="0" stop-color="#FDBA74" stop-opacity="0.85"/>'
         '<stop offset="0.3" stop-color="#F97316" stop-opacity="0.25"/>'
         '<stop offset="1" stop-color="#F97316" stop-opacity="0"/></radialGradient>',
         '<linearGradient id="lb" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF7ED"/>'
         '<stop offset="0.5" stop-color="#FCD34D"/><stop offset="1" stop-color="#EA580C"/></linearGradient>',
         '<radialGradient id="horizon" cx="0.5" cy="1" r="0.8"><stop offset="0" stop-color="#F59E0B" stop-opacity="0.45"/>'
         '<stop offset="1" stop-color="#F59E0B" stop-opacity="0"/></radialGradient>',
         '</defs>',
         f'<rect width="{W}" height="{H}" fill="url(#sky)"/>',
         f'<rect width="{W}" height="{H}" fill="url(#horizon)"/>']
    # stars
    for _ in range(int(W * H / 9000)):
        x, y = random.uniform(0, W), random.uniform(0, H * 0.6)
        r = random.uniform(0.6, 2.0)
        s.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.1f}" fill="#FFF7ED" opacity="{random.uniform(0.2, 0.8):.2f}"/>')
    # lanterns: far ones small and near the horizon, near ones larger and spread across the sky
    L = []
    for _ in range(n):
        d = random.random() ** 1.6
        size = (0.006 + 0.03 * d) * max(W, H)
        x = random.uniform(0.05, 0.95) * W
        y = H * ((1 - d) * random.uniform(0.38, 0.72) + d * random.uniform(0.08, 0.6))
        L.append((d, x, y, size))
    L.sort()
    for d, x, y, sz in L:
        s.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{sz * 3:.0f}" fill="url(#lg)" opacity="{0.25 + 0.4 * d:.2f}"/>')
        w, h = sz * 0.75, sz
        tilt = random.uniform(-6, 6)
        s.append(f'<g transform="translate({x:.0f},{y:.0f}) rotate({tilt:.1f})" opacity="{0.55 + 0.45 * d:.2f}">'
                 f'<path d="M{-w / 2:.1f},{-h / 2:.1f} L{w / 2:.1f},{-h / 2:.1f} L{w * 0.38:.1f},{h / 2:.1f} L{-w * 0.38:.1f},{h / 2:.1f} Z" fill="url(#lb)"/>'
                 f'<rect x="{-w * 0.38:.1f}" y="{h / 2 - h * 0.08:.1f}" width="{w * 0.76:.1f}" height="{h * 0.1:.1f}" fill="#7C2D12" opacity="0.6"/></g>')
    # hills
    for i, (col, base, amp) in enumerate([("#2A1B3A", 0.80, 0.05), ("#1A1128", 0.86, 0.04), ("#0D0915", 0.92, 0.03)]):
        pts = [f"M0,{H}"]
        ph = random.uniform(0, 6)
        for xx in range(0, W + 1, max(8, W // 200)):
            yy = H * (base + amp * math.sin(xx / W * math.pi * (2 + i) + ph) + amp * 0.4 * math.sin(xx / W * math.pi * 7 + ph * 2))
            pts.append(f"L{xx},{yy:.0f}")
        pts.append(f"L{W},{H} Z")
        s.append(f'<path d="{" ".join(pts)}" fill="{col}"/>')
    s.append('</svg>')
    with open(name, 'w') as f:
        f.write("\n".join(s))


if __name__ == "__main__":
    wall("wall-portrait.svg", 1440, 3120, 7, 38)
    wall("wall-landscape.svg", 3840, 2160, 11, 55)
