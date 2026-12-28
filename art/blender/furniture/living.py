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
        # pleats running into a covered button, like a rolled arm
        p.append(ball((s * 0.98, -0.466, 0.51), (0.022, 0.012, 0.022), "teal_light", detail=12))
        p += [rope([(s * 0.98 + 0.026 * math.sin(t), -0.466, 0.51 - 0.026 * math.cos(t)), (s * 0.98 + 0.066 * math.sin(t), -0.469, 0.51 - 0.10 * math.cos(t))], [0.005, 0.002], "teal_dark", 5) for t in (-0.75, -0.4, 0, 0.4, 0.75)]
        a, b = sorted((s * 0.005, s * 0.862))
        p.append(seat(a, b, -0.475, 0.24, 0.285, 0.45, "teal", "teal_light"))
        p.append(box(a + 0.01, b - 0.01, 0.06, 0.26, 0.44, 0.82, "teal", 0.08, 2, (0, 0.045, 0.02), 6, (-9, 0, 0)))
        p.append(rope([(q.x, q.y, q.z) for q in place([(x, -0.052, z) for x, z in rrect(-(b - a) / 2 + 0.035, (b - a) / 2 - 0.035, -0.165, 0.165, 0.06, 4)], ((a + b) / 2, 0.16, 0.63), (-9, 0, 0))], 0.006, "teal_light", 6, True))
        for dx in (-0.17, 0.17):
            p.append(ball((s * 0.433 + dx, 0.027, 0.645), (0.018, 0.012, 0.018), "teal_light", detail=10))
            p += [rope([(s * 0.433 + dx + 0.016 * math.cos(t), 0.027 + 0.003, 0.645 + 0.016 * math.sin(t)), (s * 0.433 + dx + 0.06 * math.cos(t), 0.024, 0.645 + 0.06 * math.sin(t))], [0.0035, 0.001], "teal_dark", 5) for t in (0.6, 2.5, 3.9, 5.5)]
    p.append(pillow((-0.66, -0.04, 0.635), 0.36, (-20, 6, 14), "mustard", "cream"))
    p.append(pillow((0.60, -0.04, 0.625), 0.33, (-22, -9, -12), "red", "cream"))
    p.append(pillow((-0.38, -0.02, 0.60), 0.29, (-24, -14, 6), "cream", "red"))
    # The lost remote control, half swallowed by the gap, and the crumbs that went with it
    p += [box(-0.028, 0.028, -0.30, -0.16, 0.425, 0.449, "enamel_dark", 0.007, 2, rot=(32, 0, 8))]
    p += [ball(place([(dx, dy, 0.0125)], (0, -0.23, 0.437), (32, 0, 8))[0], 0.0055, mat, detail=8) for dx, dy, mat in ((-0.012, -0.05, "glaze_red"), (0.012, -0.05, "paper"), (-0.012, -0.03, "paper"), (0.012, -0.03, "glaze_gold"))]
    p += [ball((0.14 + 0.05 * math.sin(k * 4), -0.33 + 0.045 * math.cos(k * 7), 0.4535), (0.006, 0.005, 0.003), "book_rust", detail=8) for k in range(5)]
    # A neat square patch where the dog disagreed with the sofa
    p += [box(-1.035, -0.925, -0.4745, -0.462, 0.22, 0.33, "mustard", 0.004, rot=(0, 8, 0))]
    p += stitches([(x, -0.476, z) for x, z in [(-0.98 + a * 0.99 + b * 0.14, 0.275 - a * 0.14 + b * 0.99) for a, b in ((-0.047, -0.047), (0.047, -0.047), (0.047, 0.047), (-0.047, 0.047), (-0.047, -0.047))]], "red_dark")
    # Blanket thrown over the arm
    over = [(0.853, 0.50), (0.853, 0.53)] + arc(0.965, 0.53, 0.112, 180, 90) + arc(0.995, 0.53, 0.112, 90, 0) + [(1.108, 0.42), (1.112, 0.33), (1.108, 0.26)]
    y = -0.33
    for k, (w, mat) in enumerate(((0.05, "red"), (0.05, "cream"), (0.10, "mustard"), (0.05, "cream"), (0.05, "red"))):
        p.append(ribbon(over, y, y + w, mat, 0.016))
        for f in range(int(w / 0.025)):
            fy = y + 0.0125 + f * 0.025
            p.append(rope([(1.108, fy, 0.265), (1.111, fy + 0.004, 0.225)], [0.0035, 0.006], mat, 5))
        y += w
    return p


def armchair():
    p = [box(-0.44, 0.44, -0.40, 0.42, 0.12, 0.28, "mustard_dark", 0.03),
         box(-0.31, 0.31, -0.408, -0.39, 0.115, 0.16, "wood", 0.01),
         box(-0.40, 0.40, 0.20, 0.44, 0.15, 0.91, "mustard", 0.09, 2, (0, 0, 0.04), 4, (-3, 0, 0), lambda x, y, z: (x * (1 - 0.10 * max(0, z)), y, z)),
         box(-0.285, 0.285, 0.05, 0.25, 0.40, 0.83, "mustard", 0.08, 2, (0, 0.05, 0.02), 6, (-8, 0, 0))]
    p += [leg(s * 0.38, y, 0.13, "wood_dark", 0.024) for s in (-1, 1) for y in (-0.33, 0.35)]
    p.append(seat(-0.29, 0.29, -0.44, 0.22, 0.255, 0.42, "mustard", "cream"))
    # skirt nails along the front rail
    p += [ball((-0.29 + 0.0483 * k, -0.4095, 0.172), (0.007, 0.004, 0.007), "brass", detail=8) for k in range(13)]
    for s in (-1, 1):
        p.append(box(s * 0.295, s * 0.475, -0.42, 0.40, 0.12, 0.60, "mustard", 0.085, 3))
        a, b = sorted((s * 0.312, s * 0.458))
        p.append(rope([(x, -0.406, z) for x, z in rrect(a + 0.022, b - 0.022, 0.162, 0.558, 0.052, 4)], 0.007, "cream", 6, True))
        p.append(ball((s * 0.385, -0.417, 0.50), (0.017, 0.010, 0.017), "cream", detail=12))
        p += [rope([(s * 0.385 + 0.02 * math.sin(t), -0.417, 0.50 - 0.02 * math.cos(t)), (s * 0.385 + 0.05 * math.sin(t), -0.4195, 0.50 - 0.085 * math.cos(t))], [0.004, 0.0015], "mustard_dark", 5) for t in (-0.75, -0.38, 0, 0.38, 0.75)]
        p.append(box(s * 0.32, s * 0.44, -0.02, 0.36, 0.50, 0.89, "mustard", 0.055, 2, rot=(-3, 0, 0),
                     shape=lambda x, y, z: (x, y + (0.10 * (-z - 0.05) if y < 0 else 0), z)))
        for z in (0.56, 0.72):
            p.append(ball((s * 0.12, 0.032 + (z - 0.6) * 0.14, z), (0.016, 0.011, 0.016), "cream", detail=10))
    p.append(ball((0, 0.018, 0.64), (0.016, 0.011, 0.016), "cream", detail=10))
    # Crocheted head cloth hanging over the back
    p += drape(p[3:4], -0.16, 0.16, 0.65, 0.835, "cream", "mustard_dark")
    # Ears of grandpa's newspaper stick out of a side pocket
    p += [box(0.474, 0.4775, -0.20, 0.10, 0.24, 0.42, "mustard_dark", 0.003), rope([(0.478, -0.20, 0.42), (0.478, 0.10, 0.42)], 0.005, "cream", 6)]
    p += [box(0.4745, 0.4765, -0.15, 0.04, 0.30, 0.495, "paper", 0.0008, rot=(4, 0, 0)), box(0.4760, 0.4775, -0.12, 0.02, 0.452, 0.472, "ink", 0.0004, rot=(4, 0, 0))]
    # The worn arm got a red elbow patch
    def hug(x, y):
        return 0.516 + math.sqrt(max(0, 0.087 ** 2 - x * x))
    p += [box(-0.445, -0.325, -0.27, -0.13, 0, 0.004, "red", 0.0015, n=8, shape=lambda x, y, z: (x, y, hug(x, y) + z))]
    for v in p[-1].data.vertices:
        v.co.z -= 0.002
    for k in range(6):
        for a, b, c, d in ((-0.054 + 0.019 * k, -0.063, 0.011, 0), (-0.054 + 0.019 * k, 0.063, 0.011, 0), (-0.053, -0.058 + 0.021 * k, 0, 0.011), (0.053, -0.058 + 0.021 * k, 0, 0.011)):
            p.append(rope([(-0.385 + a + c * t, -0.20 + b + d * t, hug(a + c * t, 0) + 0.003) for t in (0, 0.5, 1)], 0.0016, "cream", 5))
    return p


def coffee_table():
    p = planks(-0.75, 0.75, -0.35, 0.35, 0.395, 0.45, 4, r=0.012)
    p += [box(-0.66, 0.66, s * 0.285 - 0.012, s * 0.285 + 0.012, 0.335, 0.40, "wood_dark", 0.006) for s in (-1, 1)]
    p += [box(s * 0.64 - 0.012, s * 0.64 + 0.012, -0.28, 0.28, 0.335, 0.40, "wood_dark", 0.006) for s in (-1, 1)]
    for x in (-0.64, 0.64):
        for y in (-0.27, 0.27):
            p.append(box(x - 0.04, x + 0.04, y - 0.04, y + 0.04, 0.03, 0.40, "wood_dark", 0.014, 2,
                         shape=lambda a, b, c: (a * (0.86 + 0.7 * (c + 0.2) * 0.4), b * (0.86 + 0.7 * (c + 0.2) * 0.4), c)))
            p.append(box(x - 0.032, x + 0.032, y - 0.032, y + 0.032, 0, 0.036, "brass", 0.007))
    p += planks(-0.62, 0.62, -0.25, 0.25, 0.12, 0.145, 5, ("wood_light", "wood"), 0.005)
    # Two ghosts of old mugs on the wood, thin as paint
    for cx, cy, r, gap in ((-0.52, 0.18, 0.042, 0.5), (-0.475, 0.225, 0.042, 1.6)):
        p.append(rope([(cx + r * math.cos(t), cy + r * math.sin(t), 0.4499) for t in [gap + (math.tau - 0.9) * k / 30 for k in range(31)]], 0.0011, "wood_dark", 5))
    # Magazines and a forgotten TV guide on the lower shelf
    for k, (mat, turn) in enumerate((("book_teal", 4), ("book_red", -7), ("book_gold", 11))):
        z = 0.145 + k * 0.016
        p += [box(-0.42, -0.18, -0.16, 0.14, z, z + 0.013, "paper", 0.003, rot=(0, 0, turn)), box(-0.421, -0.179, -0.161, 0.141, z + 0.011, z + 0.0155, mat, 0.002, rot=(0, 0, turn))]
    # the top cover: a goose, and what it is famous for
    top = [rope([(-0.33, -0.07, 0.1935), (-0.325, -0.02, 0.1935), (-0.30, 0.01, 0.1935)], [0.034, 0.02, 0.013], "paper", 10), ball((-0.297, 0.025, 0.193), (0.02, 0.017, 0.005), "paper", detail=10), ball((-0.27, 0.027, 0.193), (0.015, 0.006, 0.004), "orange", detail=8)]
    for v in top[0].data.vertices:
        v.co.z = 0.193 + (v.co.z - 0.1935) * 0.12
    p += top + [words("HONK!", -0.31, 0.088, 0.1932, 0.04, "book_plum", (0, 0, 11))]
    # a biscuit tin that holds sewing things, as always
    p += [cyl((0.30, 0.0, 0.145), 0.125, 0.085, "enamel_red", 0.008, 28), cyl((0.30, 0.0, 0.218), 0.13, 0.028, "enamel_cream", 0.008, 28), cyl((0.30, 0.0, 0.244), 0.075, 0.004, "glaze_gold", 0.002, 20)]
    p += [box(0.235, 0.365, -0.1285, -0.10, 0.168, 0.204, "paper", 0.002), words("BISCUITS?", 0.30, -0.1295, 0.186, 0.02, "book_plum"), rope([(0.40, -0.05, 0.219), (0.43, -0.09, 0.19), (0.44, -0.12, 0.1465), (0.49, -0.15, 0.1465)], 0.0022, "glaze_red", 5)]
    return p


def side_table():
    p = [lathe([(0.27, 0.55), (0.292, 0.557), (0.30, 0.57), (0.30, 0.588), (0.296, 0.597), (0.29, 0.60)], (0, 0, 0), "wood", 40),
         cyl((0, 0, 0.525), 0.19, 0.035, "wood_dark", 0.01, 28),
         lathe([(0.03, 0.10), (0.05, 0.115), (0.055, 0.16), (0.03, 0.20), (0.026, 0.24), (0.05, 0.31), (0.055, 0.36), (0.03, 0.43), (0.028, 0.46),
                (0.045, 0.475), (0.045, 0.49), (0.06, 0.53)], (0, 0, 0), "wood_dark", 20),
         clay.ring((0, 0, 0.205), 0.03, 0.011, M("brass")), clay.ring((0, 0, 0.468), 0.031, 0.007, M("brass")), ball((0, 0, 0.095), (0.026, 0.026, 0.03), "brass", detail=14)]
    # top glued from wedges round a dark heart, flush with the surface
    for k in range(8):
        a, b = math.tau * k / 8 + 0.004, math.tau * (k + 1) / 8 - 0.004
        arcs = [(0.284 * math.cos(a + (b - a) * i / 5), 0.284 * math.sin(a + (b - a) * i / 5)) for i in range(6)]
        inner = [(0.10 * math.cos(b + (a - b) * i / 5), 0.10 * math.sin(b + (a - b) * i / 5)) for i in range(6)]
        wedge = loft([[(x, y, z) for x, y in arcs + inner] for z in (0.596, 0.6003)], ("wood", "wood_light")[k % 2])
        turn = Euler((0, 0, -(a + b) / 2)).to_matrix()
        grain(wedge, [turn @ v.co * 1.0 for v in wedge.data.vertices])
        p.append(wedge)
    star = [((0.098 if k % 2 == 0 else 0.045) * math.sin(math.pi * k / 8), (0.098 if k % 2 == 0 else 0.045) * math.cos(math.pi * k / 8)) for k in range(16)]
    p += [cyl((0, 0, 0.59), 0.0995, 0.0102, "wood_dark", 0.0003, 28), loft([[(x, y, z) for x, y in star[::-1]] for z in (0.598, 0.6005)], "wood_light")]
    for k in range(3):
        a = math.radians(-90 + 120 * k)
        c, s = math.cos(a), math.sin(a)
        path = curve([(0.02 * c, 0.02 * s, 0.17), (0.10 * c, 0.10 * s, 0.17), (0.19 * c, 0.19 * s, 0.075), (0.262 * c, 0.262 * s, 0.032)], 5)
        p += [rope(path, [0.030 - 0.008 * i / len(path) for i in range(len(path))], "wood_dark", 10), ball((0.262 * c, 0.262 * s, 0.030), (0.036, 0.036, 0.030), "wood_dark")]
        # each foot holds on with three toes
        p += [ball((0.262 * c + 0.032 * math.cos(a + d), 0.262 * s + 0.032 * math.sin(a + d), 0.013), (0.013, 0.013, 0.013), "brass", detail=8) for d in (-0.75, 0, 0.75)]
    # Inlaid ring under the rim, and a folded beer mat that stops the wobble
    p.append(rope([(0.301 * math.cos(t), 0.301 * math.sin(t), 0.579) for t in [2 * math.pi * k / 40 for k in range(40)]], 0.004, "brass", 5, True))
    return p


def bookshelf():
    p = []
    for s in (-1, 1):
        a, b = sorted((s * 0.95, s * 0.905))
        p += [box(a, b, -0.21, -0.12, 0, 1.95, "wood", 0.008), box(a, b, 0.14, 0.225, 0, 1.95, "wood", 0.008), box(a + 0.004, b - 0.004, -0.13, 0.15, 0.03, 1.945, "wood_light", 0.004)]
        p += [box(a, b, -0.1195, 0.1395, z0, z1, "wood", 0.007) for z0, z1 in ((0, 0.10), (0.98, 1.06), (1.86, 1.95))]
    p.append(box(-0.91, 0.91, -0.19, 0.2, 0, 0.055, "wood_dark", 0.006))
    p += [box(-0.91 + 1.82 / 8 * k, -0.91 + 1.82 / 8 * (k + 1) - 0.002, 0.195, 0.215, 0.03, 1.94, "teal_dark", 0.004) for k in range(8)]
    tops = (0.09, 0.5, 1.05, 1.58)
    for z in tops:
        p += [box(-0.91, 0.91, -0.205, 0.2, z - 0.035, z, "wood", 0.006), box(-0.906, 0.906, -0.214, -0.2, z - 0.037, z - 0.002, "wood_light", 0.006)]
        # brass pins under each shelf
        p += [cyl((s * 0.906, y, z - 0.043), 0.006, 0.022, "brass", 0.002, 8, (0, -s * 90, 0)) for s in (-1, 1) for y in (-0.16, 0.15)]
    p += [box(-0.95, 0.95, -0.215, 0.225, 1.94, 1.97, "wood", 0.01), box(-0.95, 0.95, -0.225, 0.225, 1.962, 2.0, "wood_light", 0.014)]
    p += [box(-0.12, 0.12, -0.2225, -0.21, 1.946, 1.966, "brass", 0.002), words("QUIET PLEASE", 0, -0.2232, 1.956, 0.0125)]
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
        # sliding shutters of rounded slats, held in a frame
        p += [cyl((a + 0.0415 + 0.0227 * k, -0.234, 0.2), 0.0105, 0.288, "teal_light", 0.003, 10) for k in range(21)]
        p += [box(a, a + 0.026, -0.243, -0.23, 0.182, 0.505, "teal", 0.005), box(b - 0.026, b, -0.243, -0.23, 0.182, 0.505, "teal", 0.005), box(a + 0.0265, b - 0.0265, -0.243, -0.23, 0.182, 0.202, "teal", 0.005), box(a + 0.0265, b - 0.0265, -0.243, -0.23, 0.485, 0.505, "teal", 0.005)]
        p.append(cyl((s * 0.335, -0.241, 0.345), 0.03, 0.009, "brass", 0.004, 20, (90, 0, 0)))
        p.append(cyl((s * 0.335, -0.2415, 0.345), 0.02, 0.0095, "wood_dark", 0.003, 16, (90, 0, 0)))
        p += [leg(s * 0.72, y, 0.175, "wood_dark", 0.017, 0.027, 0.035) for y in (-0.15, 0.16)]
    # Game console with its cable, and two tapes
    p += [box(-0.2, 0.08, -0.13, 0.08, 0.362, 0.42, "enamel_cream", 0.012), box(-0.19, 0.07, -0.134, -0.12, 0.372, 0.388, "enamel_dark", 0.003), box(-0.13, 0.01, -0.06, 0.02, 0.4195, 0.4235, "enamel_dark", 0.003),
          ball((0.05, -0.133, 0.405), 0.006, "led", detail=8), box(-0.155, -0.125, -0.134, -0.128, 0.398, 0.41, "glaze_red", 0.003),
          rope(curve([(-0.1, -0.13, 0.38), (-0.1, -0.17, 0.366), (0.02, -0.165, 0.366), (0.15, -0.14, 0.368)], 5), 0.004, "black", 6),
          box(0.12, 0.23, -0.165, -0.1, 0.362, 0.386, "book_night", 0.011, 2, rot=(0, 0, 14))]
    pad = place([(-0.03, 0.0, 0.0135), (0.025, 0.012, 0.0135), (0.037, -0.006, 0.0135)], (0.175, -0.1325, 0.374), (0, 0, 14))
    p += [box(pad[0].x - 0.011, pad[0].x + 0.011, pad[0].y - 0.0035, pad[0].y + 0.0035, 0.384, 0.390, "enamel_dark", 0.001), box(pad[0].x - 0.0035, pad[0].x + 0.0035, pad[0].y - 0.011, pad[0].y + 0.011, 0.384, 0.390, "enamel_dark", 0.001),
          ball(pad[1] - Vector((0, 0, 0.001)), (0.006, 0.006, 0.004), "glaze_red", detail=8), ball(pad[2] - Vector((0, 0, 0.001)), (0.006, 0.006, 0.004), "glaze_gold", detail=8)]
    for k, (z, mat, text, turn) in enumerate(((0.195, "enamel_dark", "HOLIDAY 87", 0), (0.224, "enamel_dark", "DO NOT TAPE OVER", 6))):
        p += [box(-0.22, -0.03, -0.14, -0.03, z, z + 0.028, mat, 0.003, rot=(0, 0, turn)), box(-0.205, -0.045, -0.1415 - 0.001 * k, -0.10, z + 0.006, z + 0.022, "paper", 0.001, rot=(0, 0, turn))]
    p += [words("DO NOT TAPE OVER", -0.127, -0.1435, 0.238, 0.0095, rot=(90, 0, 6))]
    # a jigsaw box, one piece short
    p += [box(0.06, 0.2, -0.13, 0.05, 0.195, 0.27, "paper", 0.004, rot=(0, 0, -8)), box(0.057, 0.203, -0.133, 0.053, 0.235, 0.285, "book_gold", 0.004, rot=(0, 0, -8)), words("999", 0.117, -0.1345, 0.259, 0.026, "book_plum", (90, 0, -8))]
    return p


def tv():
    body = [box(-0.6, 0.6, -0.05, 0.035, 0.09, 0.75, "wood", 0.03, 2), box(-0.578, 0.578, -0.056, -0.03, 0.166, 0.731, "brass", 0.02, 2), box(-0.571, 0.571, -0.059, -0.03, 0.173, 0.724, "enamel_dark", 0.018, 2),
            box(-0.46, 0.46, 0.02, 0.085, 0.17, 0.65, "enamel_dark", 0.04, 2),
            box(-0.28, 0.28, -0.1, 0.1, 0, 0.022, "wood_dark", 0.01), box(-0.09, 0.09, -0.02, 0.035, 0.015, 0.12, "enamel_dark", 0.01),
            box(-0.55, 0.29, -0.056, -0.04, 0.104, 0.154, "enamel_cream", 0.007), ball((0.555, -0.052, 0.128), (0.009, 0.006, 0.009), "led", detail=8)]
    body += [cyl((-0.535 + 0.0195 * k, -0.057, 0.112), 0.0052, 0.034, "wood_dark", 0.002, 8) for k in range(30)]
    body += [box(0.075, 0.275, -0.0605, -0.05, 0.110, 0.148, "brass", 0.003), words("GOGGLER 3000", 0.175, -0.0612, 0.129, 0.0185)]
    for x, turn in ((0.36, 30), (0.45, -50)):
        body += [cyl((x, -0.047, 0.129), 0.03, 0.006, "enamel_dark", 0.002, 20, (90, 0, 0)), lathe([(0.021, 0), (0.021, 0.014), (0.018, 0.018), (0, 0.018)], (x, -0.052, 0.129), "brass", 16, (90, 0, 0))]
        t = math.radians(turn)
        body.append(rope([(x + 0.004 * math.sin(t), -0.071, 0.129 + 0.004 * math.cos(t)), (x + 0.018 * math.sin(t), -0.071, 0.129 + 0.018 * math.cos(t))], 0.002, "ink", 5))
        body += [ball((x + 0.036 * math.sin(math.radians(a)), -0.051, 0.129 + 0.036 * math.cos(math.radians(a))), (0.0022, 0.0015, 0.0022), "enamel_cream", detail=8) for a in range(-120, 121, 48)]
    # A tiny strip of tape: the only fix this set ever got
    body += [box(0.50, 0.57, -0.0625, -0.05, 0.712, 0.732, "book_gold", 0.001, rot=(0, -24, 0))]
    glass = [box(-0.555, 0.555, -0.0625, -0.05, 0.19, 0.707, "glass", 0.006),
             slab([(-0.44, 0.665), (-0.36, 0.665), (-0.45, 0.50), (-0.49, 0.50)], -0.0632, -0.06, "book_night"),
             slab([(-0.34, 0.665), (-0.32, 0.665), (-0.42, 0.50), (-0.435, 0.50)], -0.0632, -0.06, "book_night")]
    return {"tv": (body, None), "Screen": (glass, None)}


def stitches(points, mat="cream", long=0.012, gap=0.009, r=0.0016):
    """A row of little thread stitches along a path."""
    parts, pts = [], [Vector(q) for q in points]
    for a, b in zip(pts, pts[1:]):
        way, far = (b - a).normalized(), (b - a).length
        t = gap / 2
        while t + long < far:
            parts.append(rope([a + way * t, a + way * (t + long / 2) + Vector((0, -0.0014, 0)), a + way * (t + long)], r, mat, 5))
            t += long + gap
    return parts


run({"sofa": (2.2, 0.9, 0.95, sofa), "armchair": (0.95, 0.95, 0.9, armchair), "coffee_table": (1.5, 0.45, 0.7, coffee_table),
     "side_table": (0.6, 0.6, 0.6, side_table), "bookshelf": (1.9, 2.0, 0.45, bookshelf), "tv_stand": (1.7, 0.55, 0.5, tv_stand),
     "tv": (1.2, 0.75, 0.2, tv)}, columns=4)
