#!/usr/bin/env python3
from PIL import Image, ImageDraw
import math

S = 1024

def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

TOP = (22, 183, 151)
BOT = (11, 128, 100)

def rounded_bg(size, radius):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=(255, 255, 255, 255))
    mask = img.split()[3]
    grad = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for y in range(size):
        t = y / (size - 1)
        gd.line([(0, y), (size, y)], fill=lerp(TOP, BOT, t) + (255,))
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(grad, (0, 0), mask)
    return out

def highlight(img):
    d = ImageDraw.Draw(img)
    hl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hl)
    cx, cy, r = S * 0.35, S * 0.28, S * 0.62
    for i in range(int(r), 0, -1):
        a = int(26 * (1 - i / r))
        hd.ellipse([cx - i, cy - i, cx + i, cy + i], outline=(255, 255, 255, a), width=6)
    img.alpha_composite(hl)

def rounded_rect(d, box, r, fill):
    d.rounded_rectangle(box, radius=r, fill=fill)

def cross(d, cx, cy, w, thick, color, corner):
    hbar = [cx - w / 2, cy - thick / 2, cx + w / 2, cy + thick / 2]
    vbar = [cx - thick / 2, cy - w / 2, cx + thick / 2, cy + w / 2]
    rounded_rect(d, hbar, corner, color)
    rounded_rect(d, vbar, corner, color)

def pulse(d, cx, cy, span, ybase, color, width, dy):
    seg = span / 10.0
    pts = []
    x = cx - span / 2
    pts.append((x, ybase))
    pts.append((x + seg * 0.6, ybase))
    pts.append((x + seg * 1.15, ybase - dy))
    pts.append((x + seg * 1.65, ybase + dy * 0.7))
    pts.append((x + seg * 2.35, ybase + dy * 0.7))
    pts.append((x + seg * 2.85, ybase))
    pts.append((x + seg * 3.6, ybase))
    pts.append((x + seg * 4.1, ybase - dy * 1.35))
    pts.append((x + seg * 4.6, ybase))
    pts.append((x + seg * 5.4, ybase))
    pts.append((x + seg * 5.9, ybase + dy * 1.35))
    pts.append((x + seg * 6.4, ybase))
    pts.append((x + seg * 7.15, ybase))
    pts.append((x + seg * 7.65, ybase - dy * 0.7))
    pts.append((x + seg * 8.15, ybase - dy * 0.7))
    pts.append((x + seg * 8.85, ybase))
    pts.append((x + span / 2, ybase))
    d.line(pts, fill=color, width=width, joint="curve")

# ---------- full icon (opaque rounded square) ----------
img = rounded_bg(S, int(S * 0.19))
highlight(img)
d = ImageDraw.Draw(img)
cross(d, S / 2, S / 2, S * 0.56, S * 0.20, (255, 255, 255, 255), int(S * 0.075))
pulse(d, S / 2, S / 2, S * 0.34, S / 2, (11, 128, 100, 255), int(S * 0.045), S * 0.055)
img.save("assets/icon/app_icon.png")
print("app_icon.png done")

# ---------- adaptive foreground (transparent, safe-zone) ----------
fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(fg)
cross(d, S / 2, S / 2, S * 0.44, S * 0.16, (255, 255, 255, 255), int(S * 0.06))
pulse(d, S / 2, S / 2, S * 0.27, S / 2, (11, 128, 100, 255), int(S * 0.036), S * 0.045)
fg.save("assets/icon/app_icon_fg.png")
print("app_icon_fg.png done")
