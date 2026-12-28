"""Living room: sofa, armchair, tables, bookshelf, TV and its stand."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def arc(cx, cz, r, start, end, n=5):
    return [(cx + r * math.cos(math.radians(start + (end - start) * k / n)), cz + r * math.sin(math.radians(start + (end - start) * k / n))) for k in range(n + 1)]


def pillow(at, size, rot, mat, trim=None):
    s = size / 2
    x, y, z = at

    def pinch(a, b, c):
        f = 1 + 0.10 * (abs(a / s) * abs(c / s)) ** 2 - 0.05 * max(abs(a / s) ** 2 * (1 - abs(c / s) ** 2), abs(c / s) ** 2 * (1 - abs(a / s) ** 2))
        return (a * f, b, c * f)
    parts = [box(x - s, x + s, y - 0.035, y + 0.035, z - s, z + s, mat, 0.034, 2, (0, 0.05, 0), 6, rot, pinch)]
    if trim:
        parts.append(ball(place([(0, -0.085, 0)], at, rot)[0], (0.017, 0.01, 0.017), trim, rot, 10))
    return parts


def drape(under, x0, x1, z0, z1, mat, dots):
    """Cloth that hugs the front of the given parts, with a scalloped lower edge."""
    from mathutils.bvhtree import BVHTree
    trees = [BVHTree.FromPolygons([v.co for v in o.data.vertices], [f.vertices for f in o.data.polygons]) for o in under]

    def front(x, z):
        hits = [t.ray_cast(Vector((x, -1, z)), Vector((0, 1, 0)))[0] for t in trees]
        return min(h.y for h in hits if h)
    n, m = 10, 14
    rings = []
    for i in range(m + 1):
        z = z0 + (z1 - z0) * i / m
        row = [(x0 + (x1 - x0) * k / n, z) for k in range(n + 1)]
        rings.append([(x, front(x, z) - 0.010, z) for x, z in row] + [(x, front(x, z) + 0.004, z) for x, z in reversed(row)])
    parts = [loft(rings, mat)]
    for k in range(7):
        x = x0 + (x1 - x0) * (k + 0.5) / 7
        y = front(x, z0)
        parts += [ball((x, y - 0.003, z0), (0.026, 0.008, 0.024), mat, detail=10), ball((x, y - 0.011, z0 + 0.002), (0.008, 0.004, 0.008), dots, detail=8)]
    return parts


def seat(x0, x1, y0, y1, z0, z1, mat, cord):
    zc = (z0 + z1) / 2
    return [box(x0, x1, y0, y1, z0, z1, mat, 0.055, 2),
            rope([(a, b, zc) for a, b in rrect(x0 - 0.001, x1 + 0.001, y0 - 0.001, y1, 0.055)], 0.007, cord, 6, True)]


def sofa():
    p = [box(-1.05, 1.05, -0.43, 0.45, 0.11, 0.31, "teal_dark", 0.03),
         box(-0.88, 0.88, -0.437, -0.42, 0.105, 0.155, "wood", 0.01),
         box(-1.07, 1.07, 0.22, 0.475, 0.14, 0.86, "teal", 0.09, 2, (0, 0, 0.04), 6)]
    p += [leg(s * 0.97, y, 0.12, "wood_dark", 0.026) for s in (-1, 1) for y in (-0.36, 0.38)]
    for s in (-1, 1):
        p.append(box(s * 0.865, s * 1.095, -0.47, 0.45, 0.11, 0.63, "teal", 0.1, 3))
        a, b = sorted((s * 0.885, s * 1.075))
        p.append(rope([(x, -0.455, z) for x, z in rrect(a + 0.026, b - 0.026, 0.158, 0.582, 0.066, 4)], 0.008, "teal_light", 6, True))
        a, b = sorted((s * 0.005, s * 0.862))
        p.append(seat(a, b, -0.475, 0.24, 0.285, 0.45, "teal", "teal_light"))
        p.append(box(a + 0.01, b - 0.01, 0.06, 0.26, 0.44, 0.82, "teal", 0.08, 2, (0, 0.045, 0.02), 6, (-9, 0, 0)))
        for dx in (-0.17, 0.17):
            p.append(ball((s * 0.433 + dx, 0.027, 0.645), (0.018, 0.012, 0.018), "teal_light", detail=10))
    p.append(pillow((-0.66, -0.04, 0.635), 0.36, (-20, 6, 14), "mustard", "cream"))
    p.append(pillow((0.60, -0.04, 0.625), 0.33, (-22, -9, -12), "red", "cream"))
    p.append(pillow((-0.38, -0.02, 0.60), 0.29, (-24, -14, 6), "cream", "red"))
    # Blanket thrown over the arm
    over = [(0.853, 0.50), (0.853, 0.53)] + arc(0.965, 0.53, 0.112, 180, 90) + arc(0.995, 0.53, 0.112, 90, 0) + [(1.108, 0.42), (1.112, 0.33), (1.108, 0.26)]
    y = -0.33
    for k, (w, mat) in enumerate(((0.05, "red"), (0.05, "cream"), (0.10, "mustard"), (0.05, "cream"), (0.05, "red"))):
        p.append(ribbon(over, y, y + w, mat, 0.016))
        for f in range(int(w / 0.025)):
            fy = y + 0.0125 + f * 0.025
            p.append(rope([(1.108, fy, 0.265), (1.111, fy + 0.004, 0.225)], 0.005, mat, 5))
        y += w
    return p


def armchair():
    p = [box(-0.44, 0.44, -0.40, 0.42, 0.12, 0.28, "mustard_dark", 0.03),
         box(-0.31, 0.31, -0.408, -0.39, 0.115, 0.16, "wood", 0.01),
         box(-0.40, 0.40, 0.20, 0.44, 0.15, 0.91, "mustard", 0.09, 2, (0, 0, 0.04), 4, (-3, 0, 0), lambda x, y, z: (x * (1 - 0.10 * max(0, z)), y, z)),
         box(-0.285, 0.285, 0.05, 0.25, 0.40, 0.83, "mustard", 0.08, 2, (0, 0.05, 0.02), 6, (-8, 0, 0))]
    p += [leg(s * 0.38, y, 0.13, "wood_dark", 0.024) for s in (-1, 1) for y in (-0.33, 0.35)]
    p.append(seat(-0.29, 0.29, -0.44, 0.22, 0.255, 0.42, "mustard", "cream"))
    for s in (-1, 1):
        p.append(box(s * 0.295, s * 0.475, -0.42, 0.40, 0.12, 0.60, "mustard", 0.085, 3))
        a, b = sorted((s * 0.312, s * 0.458))
        p.append(rope([(x, -0.406, z) for x, z in rrect(a + 0.022, b - 0.022, 0.162, 0.558, 0.052, 4)], 0.007, "cream", 6, True))
        p.append(box(s * 0.32, s * 0.44, -0.02, 0.36, 0.50, 0.89, "mustard", 0.055, 2, rot=(-3, 0, 0),
                     shape=lambda x, y, z: (x, y + (0.10 * (-z - 0.05) if y < 0 else 0), z)))
        for z in (0.56, 0.72):
            p.append(ball((s * 0.12, 0.032 + (z - 0.6) * 0.14, z), (0.016, 0.011, 0.016), "cream", detail=10))
    p.append(ball((0, 0.018, 0.64), (0.016, 0.011, 0.016), "cream", detail=10))
    # Crocheted head cloth hanging over the back
    p += drape(p[3:4], -0.16, 0.16, 0.65, 0.835, "cream", "mustard_dark")
    return p


def coffee_table():
    p = planks(-0.75, 0.75, -0.35, 0.35, 0.395, 0.45, 4, r=0.012)
    p += [box(-0.66, 0.66, s * 0.285 - 0.012, s * 0.285 + 0.012, 0.335, 0.40, "wood_dark", 0.006) for s in (-1, 1)]
    p += [box(s * 0.64 - 0.012, s * 0.64 + 0.012, -0.28, 0.28, 0.335, 0.40, "wood_dark", 0.006) for s in (-1, 1)]
    for x in (-0.64, 0.64):
        for y in (-0.27, 0.27):
            p.append(box(x - 0.04, x + 0.04, y - 0.04, y + 0.04, 0, 0.40, "wood_dark", 0.016, 2,
                         shape=lambda a, b, c: (a * (0.86 + 0.7 * (c + 0.2) * 0.4), b * (0.86 + 0.7 * (c + 0.2) * 0.4), c)))
    p += planks(-0.62, 0.62, -0.25, 0.25, 0.12, 0.145, 5, ("wood_light", "wood"), 0.005)
    # Magazines and a forgotten TV guide on the lower shelf
    for k, (mat, turn) in enumerate((("teal", 4), ("red", -7), ("mustard", 11))):
        z = 0.145 + k * 0.016
        p.append(box(-0.42, -0.18, -0.16, 0.14, z, z + 0.015, mat, 0.004, rot=(0, 0, turn)))
    p.append(box(-0.37, -0.23, -0.10, -0.05, 0.191, 0.1945, "cream", 0.0015, rot=(0, 0, 11)))
    p += [box(0.16, 0.44, -0.12, 0.10, 0.145, 0.235, "wood", 0.014, rot=(0, 0, -5)), box(0.15, 0.45, -0.13, 0.11, 0.225, 0.255, "wood_dark", 0.01, rot=(0, 0, -5))]
    p.append(knob(0.29, -0.127, 0.215, r=0.014))
    return p


def side_table():
    p = [lathe([(0.27, 0.55), (0.292, 0.557), (0.30, 0.57), (0.30, 0.588), (0.296, 0.597), (0.29, 0.60)], (0, 0, 0), "wood", 40),
         cyl((0, 0, 0.525), 0.19, 0.035, "wood_dark", 0.01, 28),
         lathe([(0.03, 0.10), (0.05, 0.115), (0.055, 0.16), (0.03, 0.20), (0.026, 0.24), (0.05, 0.31), (0.055, 0.36), (0.03, 0.43), (0.028, 0.46),
                (0.045, 0.475), (0.045, 0.49), (0.06, 0.53)], (0, 0, 0), "wood_dark", 20),
         clay.ring((0, 0, 0.205), 0.03, 0.011, M("brass"))]
    for k in range(3):
        a = math.radians(-90 + 120 * k)
        c, s = math.cos(a), math.sin(a)
        path = curve([(0.02 * c, 0.02 * s, 0.17), (0.10 * c, 0.10 * s, 0.17), (0.19 * c, 0.19 * s, 0.075), (0.262 * c, 0.262 * s, 0.032)], 5)
        p += [rope(path, [0.030 - 0.008 * i / len(path) for i in range(len(path))], "wood_dark", 10), ball((0.262 * c, 0.262 * s, 0.030), (0.036, 0.036, 0.030), "wood_dark")]
    # Inlaid ring under the rim
    p.append(rope([(0.301 * math.cos(t), 0.301 * math.sin(t), 0.579) for t in [2 * math.pi * k / 40 for k in range(40)]], 0.004, "brass", 5, True))
    return p


def bookshelf():
    p = [box(-0.95, -0.905, -0.21, 0.225, 0, 1.95, "wood", 0.01), box(0.905, 0.95, -0.21, 0.225, 0, 1.95, "wood", 0.01),
         box(-0.91, 0.91, -0.19, 0.2, 0, 0.055, "wood_dark", 0.006)]
    p += [box(-0.91 + 1.82 / 8 * k, -0.91 + 1.82 / 8 * (k + 1) - 0.002, 0.195, 0.215, 0.03, 1.94, "teal_dark", 0.004) for k in range(8)]
    tops = (0.09, 0.5, 1.05, 1.58)
    for z in tops:
        p += [box(-0.91, 0.91, -0.205, 0.2, z - 0.035, z, "wood", 0.006), box(-0.906, 0.906, -0.214, -0.2, z - 0.037, z - 0.002, "wood_light", 0.006)]
    p += [box(-0.95, 0.95, -0.215, 0.225, 1.94, 1.97, "wood", 0.01), box(-0.95, 0.95, -0.225, 0.225, 1.962, 2.0, "wood_light", 0.014)]
    colors = ["teal", "mustard", "red", "cream", "teal_dark", "red_dark", "teal_light", "wood_light", "mustard_dark"]
    last = None
    for row, z in enumerate(tops):
        left = row % 2 == 0
        room = 0.395
        x = -0.90 if left else 0.90 - room
        end = x + room
        lean = None
        if left:
            lean, end = 1, end - 0.085
        else:
            lean, x = -1, x + 0.085
        start = x
        while True:
            w = random.uniform(0.028, 0.056)
            if x + w > end:
                break
            h = random.uniform(0.27, 0.36) if row in (1, 2) else random.uniform(0.25, 0.32)
            mat = random.choice([c for c in colors if c != last])
            last = mat
            p += book(x, -0.17 + random.uniform(0, 0.025), z, w, h, 0.22, mat)
            x += w + 0.0015
        # One tired book leans on the others
        h, tilt = 0.27, 12
        wide = 0.034 * math.cos(math.radians(tilt)) + h * math.sin(math.radians(tilt))
        lift = (0.034 * math.sin(math.radians(tilt)) + h * math.cos(math.radians(tilt)) - h) / 2
        cx = x + wide / 2 if lean > 0 else start - wide / 2
        p += book(cx - 0.017, -0.16, z + lift, 0.034, h, 0.2, "red" if left else "mustard", -tilt if lean > 0 else tilt)
    return p


def tv_stand():
    p = planks(-0.85, 0.85, -0.25, 0.25, 0.51, 0.55, 3, r=0.012)
    p += [box(-0.82, 0.82, -0.215, 0.235, 0.17, 0.195, "wood", 0.008), box(-0.82, 0.82, 0.21, 0.232, 0.18, 0.52, "wood_dark", 0.004)]
    p += [box(x - 0.012, x + 0.012, -0.215, 0.23, 0.18, 0.52, "wood", 0.006) for x in (-0.808, -0.29, 0.29, 0.808)]
    p.append(box(-0.285, 0.285, -0.19, 0.22, 0.345, 0.362, "wood_light", 0.005))
    for s in (-1, 1):
        a, b = sorted((s * 0.282, s * 0.818))
        p.append(box(a, b, -0.232, -0.212, 0.182, 0.505, "teal", 0.006))
        p += [box(a + 0.018 + 0.0505 * k, a + 0.018 + 0.0505 * k + 0.04, -0.241, -0.23, 0.2, 0.488, "teal_light", 0.005) for k in range(10)]
        p.append(knob(s * 0.335, -0.238, 0.345, r=0.02))
        p += [leg(s * 0.72, y, 0.175, "wood_dark", 0.017, 0.027, 0.035) for y in (-0.15, 0.16)]
    # Game console with its cable, and two tapes
    p += [box(-0.2, 0.08, -0.13, 0.08, 0.362, 0.42, "cream", 0.012), box(-0.19, 0.07, -0.134, -0.12, 0.372, 0.388, "black", 0.003),
          ball((0.05, -0.133, 0.405), 0.006, "led", detail=8),
          rope(curve([(-0.1, -0.13, 0.38), (-0.1, -0.17, 0.366), (0.02, -0.165, 0.366), (0.15, -0.14, 0.368)], 5), 0.004, "black", 6),
          box(0.12, 0.23, -0.165, -0.1, 0.362, 0.386, "teal_dark", 0.011, rot=(0, 0, 14)),
          box(-0.22, -0.03, -0.14, 0.0, 0.195, 0.228, "black", 0.004), box(-0.215, -0.025, -0.135, 0.005, 0.228, 0.258, "red", 0.004, rot=(0, 0, 6)),
          box(0.06, 0.2, -0.13, 0.05, 0.195, 0.285, "mustard", 0.008, rot=(0, 0, -8))]
    return p


def tv():
    body = [box(-0.6, 0.6, -0.05, 0.035, 0.09, 0.75, "wood", 0.03, 2), box(-0.575, 0.575, -0.058, -0.03, 0.17, 0.727, "black", 0.02, 2),
            box(-0.46, 0.46, 0.02, 0.085, 0.17, 0.65, "black", 0.04, 2),
            box(-0.28, 0.28, -0.1, 0.1, 0, 0.022, "wood_dark", 0.01), box(-0.09, 0.09, -0.02, 0.035, 0.015, 0.12, "black", 0.01),
            box(-0.4, 0.28, -0.056, -0.04, 0.108, 0.15, "cream", 0.006),
            ball((0.555, -0.052, 0.128), (0.009, 0.006, 0.009), "led", detail=8)]
    body += [box(-0.39 + 0.0242 * k, -0.39 + 0.0242 * k + 0.012, -0.0585, -0.05, 0.114, 0.144, "wood_dark", 0.002) for k in range(28)]
    body += [cyl((x, -0.045, 0.129), 0.02, 0.022, "brass", 0.005, 14, (90, 0, 0)) for x in (0.36, 0.43)]
    glass = [box(-0.555, 0.555, -0.0625, -0.05, 0.19, 0.707, "glass", 0.006),
             slab([(-0.44, 0.665), (-0.36, 0.665), (-0.45, 0.50), (-0.49, 0.50)], -0.0632, -0.06, "teal_dark"),
             slab([(-0.34, 0.665), (-0.32, 0.665), (-0.42, 0.50), (-0.435, 0.50)], -0.0632, -0.06, "teal_dark")]
    return {"tv": (body, None), "Screen": (glass, None)}


run({"sofa": (2.2, 0.9, 0.95, sofa), "armchair": (0.95, 0.95, 0.9, armchair), "coffee_table": (1.5, 0.45, 0.7, coffee_table),
     "side_table": (0.6, 0.6, 0.6, side_table), "bookshelf": (1.9, 2.0, 0.45, bookshelf), "tv_stand": (1.7, 0.55, 0.5, tv_stand),
     "tv": (1.2, 0.75, 0.2, tv)}, columns=4)
