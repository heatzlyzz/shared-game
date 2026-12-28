"""More living room and hallway: fireplace, lamps, clock, plant, dog bed, loot bench, door, picture."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def fireplace():
    p = [box(-1.0, 1.0, -0.35, 0.35, 0, 0.07, "stone", 0.016)]
    # Walls around the opening; the hearth itself is black with soot
    p += [box(s * 0.44, s * 0.90, -0.13, 0.35, 0.06, 1.06, "stone", 0.01) for s in (-1, 1)]
    p += [box(-0.45, 0.45, -0.13, 0.35, 0.76, 1.06, "stone", 0.01), box(-0.45, 0.45, 0.24, 0.35, 0.06, 0.78, "soot", 0.004),
          box(-0.45, 0.45, -0.12, 0.25, 0.066, 0.074, "soot", 0.003), box(-0.45, 0.45, -0.115, 0.25, 0.752, 0.764, "soot", 0.003)]
    p += [box(s * 0.434, s * 0.446, -0.115, 0.25, 0.07, 0.76, "soot", 0.003) for s in (-1, 1)]
    mats = ["clay_brick", "clay_brick", "clay_brick_light", "clay_brick_dark"]
    rows, tall, wide = 10, 0.0985, 0.23
    for row in range(rows):
        z0, z1 = 0.072 + row * tall, 0.072 + (row + 1) * tall - 0.010
        for a, b in (((-0.90, -0.44), (0.44, 0.90)) if z1 < 0.755 else ((-0.90, 0.90),)):
            x = a - (wide / 2 if row % 2 else 0)
            while x < b - 0.01:
                l, r = max(x, a), min(x + wide, b)
                if r - l > 0.03:
                    p.append(tile(l + 0.004, r - 0.004, z0, z1, -0.128, random.choice(mats), 0.018 + random.uniform(0, 0.006)))
                x += wide
        for s in (-1, 1):
            x = -0.13 - (0.12 if row % 2 else 0)
            while x < 0.34:
                l, r = max(x, -0.13), min(x + 0.24, 0.35)
                if r - l > 0.03:
                    p.append(tile(l + 0.004, r - 0.004, z0, z1, 0, random.choice(mats), 0.018, wall=(s, s * 0.90)))
                x += 0.24
    # Bricks standing up over the opening, with a pale keystone
    for k in range(11):
        x = -0.475 + 0.95 / 11 * k
        if k != 5:
            p.append(tile(x + 0.004, x + 0.95 / 11 - 0.004, 0.745, 0.905, -0.128, "clay_brick_light" if k % 2 else "clay_brick", 0.034, 0.01))
    p.append(box(-0.055, 0.055, -0.18, -0.12, 0.735, 0.925, "cream", 0.012, shape=lambda x, y, z: (x * (1 + 1.6 * z), y, z)))
    p += [box(-0.95, 0.95, -0.21, 0.35, 1.05, 1.09, "wood_dark", 0.012), box(-0.97, 0.97, -0.25, 0.35, 1.08, 1.13, "wood", 0.016), box(-1.0, 1.0, -0.30, 0.35, 1.12, 1.2, "wood", 0.018, 2)]
    for s in (-1, 1):
        p.append(box(s * 0.70, s * 0.80, -0.25, -0.12, 0.88, 1.06, "wood_dark", 0.015, 2, shape=lambda x, y, z: (x, y if y > 0 else y * (0.5 + 5.5 * (z + 0.09) * 0.5), z)))
    # Logs on an iron grate, still glowing
    for x in (-0.24, 0.24):
        p.append(rope([(x, -0.10, 0.20), (x, -0.095, 0.13), (x, 0.17, 0.13)], 0.011, "iron", 8))
        p += [cyl((x, y, 0.07), 0.01, 0.06, "iron", 0.002, 8) for y in (-0.08, 0.15)]
        p.append(ball((x, -0.10, 0.215), 0.02, "iron", detail=10))
    for x, y, z, r, half, turn in ((0, -0.035, 0.195, 0.058, 0.32, 4), (0.02, 0.105, 0.195, 0.062, 0.30, -5), (-0.01, 0.035, 0.30, 0.055, 0.28, 11)):
        def at(t, dz=0, dy=0):
            a = math.radians(turn)
            return (x + math.cos(a) * t, y + math.sin(a) * t + dy, z + dz)
        p.append(rope([at(-half), at(-half * 0.4, 0.006), at(half * 0.3, -0.003), at(half)], [r, r * 0.95, r, r * 0.93], "wood_dark", 12))
        for s in (-1, 1):
            way = Vector(at(1)) - Vector(at(0))
            p.append(rope([Vector(at(s * half)) - way * 0.002, Vector(at(s * half)) + way * s * 0.004], r * 0.86, "wood_light", 12))
            p.append(rope([Vector(at(s * half)) - way * 0.002, Vector(at(s * half)) + way * s * 0.0055], r * 0.45, "wood", 10))
    p.append(rope([(0.1, 0.03, 0.31), (0.15, -0.03, 0.37), (0.17, -0.05, 0.385)], [0.02, 0.017, 0.013], "wood_dark", 8))
    for k in range(24):
        s = random.uniform(0.016, 0.032)
        p.append(ball((random.uniform(-0.3, 0.3), random.uniform(-0.09, 0.13), 0.078 + s * 0.4), (s * 1.3, s, s * 0.8), "ember" if k % 3 else "soot", detail=8))
    return p


def shade(r0, r1, z0, z1, mat="glow", trim="mustard", folds=0):
    n = folds * 2 or 32

    def ring(r, z):
        return [((r - (0.007 if folds and k % 2 else 0)) * math.cos(2 * math.pi * k / n), (r - (0.007 if folds and k % 2 else 0)) * math.sin(2 * math.pi * k / n), z) for k in range(n)]
    parts = [loft([ring(r0 - 0.005, z0), ring(r0, z0), ring(r1, z1), ring(r1 - 0.005, z1), ring(r0 - 0.005, z0)], mat, (False, False))]
    for r, z in ((r0 - 0.002, z0), (r1 - 0.002, z1)):
        parts.append(rope([(r * math.cos(t), r * math.sin(t), z) for t in [2 * math.pi * k / 32 for k in range(32)]], 0.007, trim, 6, True))
    parts += [rope([(0, 0, z1 - 0.012), (r1 * math.cos(a), r1 * math.sin(a), z1 - 0.004)], 0.003, "brass", 5) for a in (0.3, 2.4, 4.5)]
    return parts


def floor_lamp():
    body = [lathe([(0.15, 0), (0.158, 0.008), (0.158, 0.02), (0.14, 0.034), (0.06, 0.05), (0.03, 0.075), (0.016, 0.10)], (0, 0, 0), "wood_dark", 32),
            cyl((0, 0, 0.08), 0.013, 1.14, "brass", 0.002, 12),
            lathe([(0.012, 0.50), (0.024, 0.52), (0.034, 0.60), (0.036, 0.70), (0.028, 0.82), (0.018, 0.88), (0.012, 0.90)], (0, 0, 0), "wood", 16),
            clay.ring((0, 0, 0.505), 0.018, 0.008, M("brass")), clay.ring((0, 0, 0.895), 0.016, 0.007, M("brass")),
            lathe([(0.013, 1.2), (0.026, 1.215), (0.026, 1.27), (0.015, 1.28)], (0, 0, 0), "brass", 14),
            cyl((0, 0, 1.27), 0.004, 0.305, "brass", 0.001, 8), ball((0, 0, 1.584), 0.016, "brass", detail=10),
            rope(curve([(0.02, -0.01, 1.24), (0.06, -0.03, 1.235), (0.075, -0.037, 1.12)], 5), 0.0025, "brass", 5), ball((0.075, -0.037, 1.105), (0.011, 0.011, 0.017), "red", detail=10)]
    top = shade(0.225, 0.145, 1.20, 1.545) + [ball((0, 0, 1.33), (0.042, 0.042, 0.055), "glow", detail=12)]
    # Little tassels around the shade
    for k in range(20):
        t = 2 * math.pi * k / 20
        top.append(rope([(0.219 * math.cos(t), 0.219 * math.sin(t), 1.197), (0.219 * math.cos(t), 0.219 * math.sin(t), 1.165)], [0.004, 0.007], "mustard", 6))
    return {"floor_lamp": (body, None), "Shade": (top, None)}


def table_lamp():
    body = [lathe([(0.066, 0), (0.07, 0.006), (0.07, 0.014), (0.055, 0.024)], (0, 0, 0), "wood_dark", 24),
            lathe([(0.04, 0.022), (0.05, 0.03), (0.082, 0.075), (0.09, 0.115), (0.078, 0.16), (0.045, 0.195), (0.026, 0.215), (0.024, 0.235), (0.032, 0.243)], (0, 0, 0), "teal", 28),
            cyl((0, 0, 0.235), 0.012, 0.06, "brass", 0.002, 12), cyl((0, 0, 0.28), 0.0035, 0.20, "brass", 0.001, 8), ball((0, 0, 0.488), (0.011, 0.011, 0.012), "brass", detail=10)]
    for z, r in ((0.09, 0.0866), (0.135, 0.0868)):
        body.append(rope([(r * math.cos(t), r * math.sin(t), z) for t in [2 * math.pi * k / 28 for k in range(28)]], 0.004, "cream", 6, True))
    for k in range(10):
        t = 2 * math.pi * (k + 0.5) / 10
        body.append(ball((0.0885 * math.cos(t), 0.0885 * math.sin(t), 0.1125), 0.0075, "mustard", detail=8))
    return {"table_lamp_fixed": (body, None), "Shade": (shade(0.15, 0.095, 0.27, 0.47, trim="red", folds=28) + [ball((0, 0, 0.34), (0.028, 0.028, 0.038), "glow", detail=10)], None)}


def clock():
    p = [box(-0.275, 0.275, -0.20, 0.20, 0, 0.07, "wood_dark", 0.014), box(-0.255, 0.255, -0.18, 0.19, 0.06, 0.43, "wood", 0.012), box(-0.27, 0.27, -0.195, 0.2, 0.41, 0.45, "wood_dark", 0.012)]
    p += panel(-0.20, 0.20, 0.10, 0.39, -0.178, "wood", "wood_light", 0.05, 0.012)
    # Trunk is a real hollow box, so the pendulum can swing inside
    p += [box(-0.2, 0.2, 0.15, 0.17, 0.44, 1.42, "red_dark", 0.004), box(-0.2, 0.2, -0.14, 0.17, 1.33, 1.42, "wood", 0.01)]
    for s in (-1, 1):
        p += [box(s * 0.205, s * 0.185, -0.14, 0.17, 0.44, 1.42, "wood", 0.006), box(s * 0.215, s * 0.145, -0.155, -0.12, 0.44, 1.40, "wood", 0.01)]
        p.append(rope([(s * 0.178, -0.158, 0.47), (s * 0.178, -0.158, 1.37)], 0.008, "wood_light", 8))
    p += [box(-0.15, 0.15, -0.152, -0.12, 0.44, 0.50, "wood", 0.01), box(-0.15, 0.15, -0.152, -0.12, 1.30, 1.40, "wood", 0.01)]
    for x, z in ((-0.085, 0.86), (0.085, 0.72)):
        p += [cyl((x, 0.09, z), 0.024, 0.17, "brass", 0.006, 14), rope([(x, 0.09, z + 0.16), (x, 0.09, 1.34)], 0.003, "brass", 5)]
    # Hood and face
    p += [box(-0.27, 0.27, -0.19, 0.2, 1.40, 1.445, "wood_dark", 0.012), box(-0.245, 0.245, -0.165, 0.19, 1.43, 1.88, "wood", 0.014)]
    arch = [(-0.265, 1.84)] + [(0.265 * math.cos(math.radians(a)), 1.84 + 0.115 * math.sin(math.radians(a))) for a in range(180, -1, -15)] + [(0.265, 1.84)]
    p += [slab(arch, -0.175, 0.195, "wood"), rope([(x, -0.176, z + 0.004) for x, z in arch[1:-1]], 0.013, "wood_dark", 8), ball((0, -0.08, 1.978), (0.02, 0.02, 0.022), "brass", detail=12)]
    p += [ball((s * 0.245, -0.13, 1.875), (0.022, 0.022, 0.032), "brass", detail=12) for s in (-1, 1)]
    zc = 1.655
    p += [cyl((0, -0.16, zc), 0.195, 0.022, "brass", 0.006, 36, (90, 0, 0)), cyl((0, -0.166, zc), 0.178, 0.02, "cream", 0.003, 36, (90, 0, 0))]
    for k in range(12):
        t = math.radians(30 * k)
        big = k % 3 == 0
        x, z = 0.152 * math.sin(t), zc + 0.152 * math.cos(t)
        p.append(box(x - 0.005, x + 0.005, -0.189, -0.183, z - (0.018 if big else 0.009), z + (0.018 if big else 0.009), "black", 0.002, rot=(0, 30 * k, 0)))
    # The hands droop like a mustache under two sleepy eyes
    for angle, long, wide in ((120, 0.115, 0.013), (240, 0.085, 0.016)):
        t = math.radians(angle)
        c, s = math.sin(t), math.cos(t)
        pts = [(-0.012, 0), (0.25 * long, wide), (0.6 * long, wide * 0.8), (long, 0), (0.6 * long, -wide * 0.35), (0.25 * long, -wide * 0.5)]
        p.append(slab([(a * c - b * s * (1 if c > 0 else -1), zc + a * s + b * c * (1 if c > 0 else -1)) for a, b in pts], -0.195, -0.188, "black"))
    p.append(ball((0, -0.193, zc), (0.017, 0.012, 0.017), "red", detail=12))
    for s in (-1, 1):
        p += [ball((s * 0.052, -0.186, zc + 0.055), (0.016, 0.005, 0.020), "black", detail=12), ball((s * 0.052 + 0.005, -0.1905, zc + 0.062), (0.0045, 0.002, 0.0055), "white", detail=8),
              rope(curve([(s * 0.03, -0.187, zc + 0.086), (s * 0.052, -0.187, zc + 0.094), (s * 0.076, -0.187, zc + 0.084)], 4), 0.0035, "black", 6)]
    swing = [rope([(0, 0.02, 1.34), (0, 0.02, 0.66)], 0.006, "brass", 8), cyl((0, 0.032, 0.62), 0.062, 0.022, "brass", 0.008, 28, (90, 0, 0)),
             cyl((0, 0.012, 0.62), 0.04, 0.006, "mustard", 0.003, 24, (90, 0, 0))]
    return {"grandfather_clock": (p, None), "Pendulum": (swing, (0, 0.02, 1.34))}


def plant():
    p = [lathe([(0.125, 0), (0.135, 0.008), (0.172, 0.24), (0.172, 0.255), (0.192, 0.262), (0.194, 0.31), (0.186, 0.318), (0.168, 0.318), (0.163, 0.285)], (0, 0, 0), "clay", 28),
         lathe([(0.165, 0.275), (0.12, 0.292), (0, 0.297)], (0, 0, 0), "soil", 20)]
    p.append(rope([(0.158 * math.cos(t), 0.158 * math.sin(t), 0.125 + (0.012 if k % 2 else -0.012)) for k, t in enumerate([2 * math.pi * k / 32 for k in range(32)])], 0.006, "cream", 6, True))
    stems = []
    for k in range(21):
        ring = 0 if k < 8 else 1 if k < 16 else 2
        t = k * 2.4 + random.uniform(-0.2, 0.2)
        out, high = ((0.125, 0.47), (0.095, 0.72), (0.04, 0.95))[ring]
        out, high = out * random.uniform(0.85, 1.1), high + random.uniform(-0.05, 0.05)
        c, s = math.cos(t), math.sin(t)
        root = (c * 0.035, s * 0.035, 0.28)
        tip = Vector((c * out, s * out, high))
        stem = curve([root, (c * out * 0.35, s * out * 0.35, (0.28 + high) / 2 + 0.03), tip], 4)
        p.append(rope(stem, [0.0095 - 0.004 * i / len(stem) for i in range(len(stem))], "leaf", 6))
        long, wide = ((0.22, 0.092), (0.25, 0.092), (0.25, 0.082))[ring]
        rise = (0.35, 0.8, 1.15)[ring]
        side = Vector((-s, c, 0))
        verts, faces, spine = [], [], []
        at, lift = tip.copy(), rise
        n = 9
        for i in range(n + 1):
            f = i / n
            w = wide * (math.sin(math.pi * min(1, f * 1.02) ** 0.72) ** 0.8 if 0 < f < 0.98 else 0.02)
            way = Vector((c * math.cos(lift), s * math.cos(lift), math.sin(lift)))
            up = Vector((-c * math.sin(lift), -s * math.sin(lift), math.cos(lift)))
            wave = 0.006 * math.sin(i * 1.9 + k)
            verts += [at - side * w + up * (w * 0.32 + wave), at - side * w * 0.5 + up * w * 0.09, at, at + side * w * 0.5 + up * w * 0.09, at + side * w + up * (w * 0.32 - wave)]
            spine.append(at + up * 0.0015)
            at = at + way * long / n
            lift -= 0.19
        for i in range(n):
            faces += [(i * 5 + a, i * 5 + a + 1, i * 5 + a + 6, i * 5 + a + 5) for a in range(4)]
        p.append(mesh(verts, faces, "leaf" if k % 3 else "leaf_light"))
        p.append(rope(spine, [0.0045 * (1 - 0.8 * i / n) for i in range(n + 1)], "leaf_light" if k % 3 else "leaf", 5))
    top = max(v.co.z for o in p for v in o.data.vertices)
    for o in p[3:]:
        for v in o.data.vertices:
            v.co.z = 0.28 + (v.co.z - 0.28) * (1.02 / (top - 0.28))
    return p


def dog_bed():
    a, b = 0.40, 0.30
    outer = [oval(a - 0.03, b - 0.03, 0, 64, 2.5), oval(a - 0.006, b - 0.006, 0.02, 64, 2.5), oval(a, b, 0.055, 64, 2.5), oval(a - 0.012, b - 0.012, 0.09, 64, 2.5), oval(a - 0.04, b - 0.04, 0.114, 64, 2.5),
             oval(a - 0.07, b - 0.07, 0.12, 64, 2.5), oval(a - 0.10, b - 0.10, 0.11, 64, 2.5), oval(a - 0.125, b - 0.125, 0.085, 64, 2.5), oval(a - 0.13, b - 0.13, 0.04, 64, 2.5)]
    # The rim dips at the front so Biscuit can climb in, and is a bit lumpy from chewing
    def dip(q):
        x, y, z = q
        f = max(0, 1 - abs(x) / 0.26) * min(1, max(0, (-0.08 - y) / 0.08))
        f = f * f * (3 - 2 * f)
        return (x, y, z * (1 - 0.36 * f) + (0.0 if z < 0.03 else 0.0015 * math.sin(x * 60 + y * 47)) - (0.0015 if z > 0.1 else 0))
    p = [loft([[dip(q) for q in ring] for ring in outer], "red")]
    p.append(rope([dip((x * 1.004, y * 1.004, 0.052)) for x, y, _ in oval(a, b, 0, 64, 2.5)], 0.006, "cream", 6, True))
    p.append(loft([oval(0.285, 0.185, 0.03, 48, 2.3), oval(0.283, 0.183, 0.055, 48, 2.3), oval(0.24, 0.145, 0.071, 48, 2.3), oval(0.13, 0.08, 0.066, 48, 2.3), oval(0.02, 0.015, 0.062, 48, 2)], "cream"))
    p += [ball((x, y, 0.068), (0.013, 0.013, 0.006), "mustard", detail=10) for x, y in ((-0.13, 0.05), (0.13, 0.05), (0, -0.05))]
    # Chewed toy bone and a mustard patch
    for s in (-1, 1):
        p += [ball((0.15 + s * 0.034, -0.045 + s * 0.012 + d * 0.012, 0.088), (0.017, 0.016, 0.014), "white", detail=12) for d in (-1, 1)]
    p.append(rope([(0.116, -0.057, 0.088), (0.184, -0.033, 0.088)], 0.011, "white", 10))
    return p


def loot_bench():
    p = planks(-1.8, 1.8, -0.25, 0.25, 0.445, 0.5, 4, r=0.012)
    p += [box(-1.70, 1.70, s * 0.20 - 0.015, s * 0.20 + 0.015, 0.36, 0.45, "wood_dark", 0.008) for s in (-1, 1)]
    for x in (-1.6, -0.55, 0.55, 1.6):
        p.append(box(x - 0.045, x + 0.045, -0.21, 0.21, 0.39, 0.447, "wood_dark", 0.012))
        for s in (-1, 1):
            p.append(box(x - 0.045, x + 0.045, s * 0.19 - 0.04, s * 0.19 + 0.04, 0, 0.41, "wood_dark", 0.016, 2, shape=lambda a, b, c: (a * (0.95 + 0.4 * c), b * (0.95 + 0.4 * c), c)))
    p += planks(-1.63, 1.63, -0.15, 0.15, 0.12, 0.145, 3, ("wood_light", "wood"), 0.006)
    p += [box(x - 0.035, x + 0.035, -0.20, 0.20, 0.09, 0.122, "wood_dark", 0.008) for x in (-1.6, -0.55, 0.55, 1.6)]
    # A tiny money bag badge between coins on the front rail
    y = -0.215
    p += [cyl((x, y + 0.002, 0.405), 0.026, 0.012, "brass", 0.004, 20, (90, 0, 0)) for x in (-1.08, -1.0, 1.0, 1.08)]
    p += [cyl((x, y - 0.0075, 0.405), 0.016, 0.004, "mustard", 0.002, 16, (90, 0, 0)) for x in (-1.08, -1.0, 1.0, 1.08)]
    p += [box(-0.30, 0.30, y - 0.012, y + 0.005, 0.355, 0.44, "teal", 0.008), ball((0, y - 0.012, 0.388), (0.031, 0.010, 0.025), "cream"), box(-0.012, 0.012, y - 0.02, y - 0.008, 0.405, 0.425, "cream", 0.004),
          box(-0.016, 0.016, y - 0.023, y - 0.01, 0.41, 0.416, "red", 0.002), box(-0.018, 0.018, y - 0.02, y - 0.008, 0.421, 0.43, "cream", 0.004)]
    # Return arrows on both sides of the bag: loot goes back home
    for s in (-1, 1):
        p.append(slab([(s * 0.08, 0.397), (s * 0.13, 0.427), (s * 0.13, 0.407), (s * 0.24, 0.407), (s * 0.24, 0.387), (s * 0.13, 0.387), (s * 0.13, 0.367)][::s], y - 0.016, y - 0.008, "mustard"))
    return p


def door():
    w, h = 0.95, 2.1
    f = 0.018
    core = 0.008
    p = [box(0.02, w - 0.02, -core, core, 0.02, h - 0.02, "teal", 0.002)]
    p += [box(0, 0.13, -f, f, 0, h, "teal", 0.008), box(w - 0.13, w, -f, f, 0, h, "teal", 0.008)]
    for z0, z1 in ((0, 0.22), (0.90, 1.06), (1.94, h)):
        p.append(box(0.126, w - 0.126, -f + 0.0008, f - 0.0008, z0, z1, "teal", 0.008))
    p += [box(w / 2 - 0.05, w / 2 + 0.05, -f + 0.0008, f - 0.0008, z0, z1, "teal", 0.008) for z0, z1 in ((0.21, 0.91), (1.05, 1.95))]
    for x0, x1 in ((0.13, w / 2 - 0.05), (w / 2 + 0.05, w - 0.13)):
        for z0, z1 in ((0.22, 0.90), (1.06, 1.94)):
            p.append(box(x0 + 0.035, x1 - 0.035, -0.0145, 0.0145, z0 + 0.035, z1 - 0.035, "teal_light", 0.006))
    for s in (-1, 1):
        turn = (90, 0, 0) if s < 0 else (-90, 0, 0)
        p += [box(w - 0.09, w - 0.035, s * 0.016, s * 0.023, 0.90, 1.10, "brass", 0.003), lathe([(0.012, 0), (0.012, 0.006), (0.030, 0.010), (0.034, 0.016), (0.028, 0.021), (0.01, 0.0225)], (w - 0.0625, s * 0.0175, 1.03), "brass", 20, turn),
              disc(w - 0.0625, 0.945, 0.006, 0.006, s * 0.0235, s * 0.02, "black", 10), box(w - 0.0655, w - 0.0595, s * 0.0235, s * 0.02, 0.922, 0.945, "black", 0.0008),
              box(0.0, w, s * 0.0175, s * 0.021, 0.02, 0.16, "brass", 0.0015)]
        p += [ball((x, s * 0.021, z), (0.007, 0.003, 0.007), "mustard_dark", detail=8) for x in (0.03, w / 2, w - 0.03) for z in (0.04, 0.14)]
    p += [cyl((0.006, -0.013, z), 0.006, 0.10, "brass", 0.002, 10) for z in (0.25, 1.0, 1.75)]
    return p


def picture():
    f = 0.02
    p = [box(-0.27, 0.27, -0.002, f, -0.195, 0.195, "wood_dark", 0.004), box(-0.255, 0.255, -0.006, 0.0, -0.18, 0.18, "cream", 0.002)]
    p += [box(-0.30, 0.30, -f, f, s * 0.18, s * 0.225, "brass", 0.012, 2) for s in (-1, 1)]
    p += [box(s * 0.255, s * 0.30, -f, f, -0.225, 0.225, "brass", 0.012, 2) for s in (-1, 1)]
    p += [ball((s * 0.277, -0.012, t * 0.202), (0.021, 0.0075, 0.021), "mustard", detail=12) for s in (-1, 1) for t in (-1, 1)]
    p.append(slab([(-0.225, -0.15), (0.225, -0.15), (0.225, 0.15), (-0.225, 0.15)], -0.0075, -0.004, "teal_dark"))
    # A very important goose in a very important hat
    def layer(k):
        return -0.0078 - 0.0011 * k, -0.005
    p.append(disc(0, 0.03, 0.115, 0.115, *layer(0), "teal", 28))
    p.append(slab([(-0.115, -0.15), (-0.10, -0.10), (-0.06, -0.068), (0, -0.058), (0.06, -0.068), (0.10, -0.10), (0.115, -0.15)], *layer(1), "red_dark"))
    p.append(slab([(-0.038, -0.15), (-0.030, -0.04), (-0.026, 0.03), (0.026, 0.03), (0.030, -0.04), (0.038, -0.15)], *layer(2), "white"))
    p.append(disc(0.004, 0.045, 0.043, 0.036, *layer(3), "white", 22))
    p.append(slab([(0.032, 0.062), (0.060, 0.048), (0.092, 0.036), (0.094, 0.028), (0.060, 0.027), (0.034, 0.026)], *layer(4), "orange"))
    p.append(slab([(0.036, 0.0405), (0.092, 0.0335), (0.092, 0.0315), (0.036, 0.0375)], *layer(5), "red_dark"))
    p.append(disc(0.012, 0.056, 0.0085, 0.0105, *layer(4), "black", 14))
    p.append(disc(0.0145, 0.0595, 0.0028, 0.0035, *layer(5), "white", 10))
    p.append(rope([(0.012 + 0.017 * math.cos(t), -0.0135, 0.055 + 0.017 * math.sin(t)) for t in [2 * math.pi * k / 20 for k in range(20)]], 0.0022, "brass", 5, True))
    p.append(rope(curve([(-0.004, -0.0135, 0.047), (-0.018, -0.0125, 0.01), (-0.012, -0.0125, -0.05)], 5), 0.0013, "brass", 5))
    p.append(slab([(-0.006, 0.073), (0.024, 0.081), (0.022, 0.085), (-0.008, 0.078)], *layer(5), "black"))
    p.append(slab([(-0.060, 0.074), (0.056, 0.074), (0.056, 0.083), (-0.060, 0.083)], *layer(5), "black"))
    p.append(slab([(-0.038, 0.082), (0.034, 0.082), (0.040, 0.142), (-0.044, 0.142)], *layer(4), "black"))
    p.append(slab([(-0.039, 0.084), (0.035, 0.084), (0.0362, 0.098), (-0.0402, 0.098)], *layer(5), "red"))
    p += [slab([(0, -0.068), (s * 0.036, -0.048), (s * 0.036, -0.088)][::s], *layer(5), "mustard") for s in (-1, 1)] + [disc(0, -0.068, 0.009, 0.010, *layer(6), "mustard_dark", 12)]
    p += [disc(-0.075, -0.115, 0.013, 0.013, *layer(4), "brass", 14), slab([(-0.085, -0.103), (-0.065, -0.103), (-0.068, -0.085), (-0.082, -0.085)], *layer(3), "mustard")]
    p.append(box(-0.055, 0.055, -0.0215, -0.012, -0.216, -0.189, "cream", 0.002))
    return p


run({"fireplace": (2.0, 1.2, 0.7, fireplace), "floor_lamp": (0.45, 1.6, 0.45, floor_lamp), "table_lamp_fixed": (0.3, 0.5, 0.3, table_lamp),
     "grandfather_clock": (0.55, 2.0, 0.4, clock), "plant_large": (0.6, 1.3, 0.6, plant), "dog_bed": (0.8, 0.12, 0.6, dog_bed),
     "loot_bench": (3.6, 0.5, 0.5, loot_bench), "door": (0.95, 2.1, 0.08, door, "hinge"), "picture_frame": (0.6, 0.45, 0.04, picture, "center")}, columns=3)
