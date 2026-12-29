"""Bedroom: an unmade bed, nightstand, wardrobe and dresser."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def smooth(a, b, t):
    t = max(0, min(1, (t - a) / (b - a)))
    return t * t * (3 - 2 * t)


def pillow(at, size, rot, mat, dent=0.0):
    a, b, c = size

    def sag(x, y, z):
        k = 1 - 0.07 * (abs(x / a) ** 2 * (1 - abs(y / b) ** 2) + abs(y / b) ** 2 * (1 - abs(x / a) ** 2))
        hollow = dent * math.exp(-(x / 0.13) ** 2 - ((y + 0.01) / 0.10) ** 2) if z > 0 else 0
        return (x * k, y * k, z - hollow)
    x, y, z = at
    return box(x - a, x + a, y - b, y + b, z - c, z + c, mat, c * 0.95, 2, (0, 0, 0.035), 6, rot, sag)


def duvet():
    """Patchwork cover: flat over the mattress, hanging at the sides, thrown open where someone climbed out."""
    half, hang, top = 0.80, 0.20, 0.605
    n, m = 32, 30

    def head(x):  # where the folded edge crosses the bed
        return 0.42 - 0.62 * smooth(-0.15, 0.62, x) + 0.03 * math.sin(x * 9)

    def point(u, v):
        s = (u - 0.5) * 2 * (half + hang + 0.05)
        x = max(-half, min(half, s))
        over = abs(s) - half
        foot = -1.0
        y = foot + (head(x) - foot) * v
        puff = 0.018 * math.sin(x * 7 + y * 4) * math.sin(y * 6 - x * 3 + 1) + 0.010 * math.sin(x * 17 - y * 9) + 0.012 * math.sin(3 * x * y * 5 + 2)
        lump = 0.055 * math.exp(-((x - 0.25) / 0.20) ** 2 - ((y + 0.22) / 0.16) ** 2) + 0.03 * math.exp(-((x + 0.3) / 0.16) ** 2 - ((y + 0.45) / 0.35) ** 2)
        z = top + puff + lump
        if over > 0:
            bend = min(over, 0.05) / 0.05
            side = math.copysign(1, s)
            x = side * (half + 0.055 * math.sin(bend * math.pi / 2) + 0.012 * math.sin(y * 14 + side) * smooth(0.05, 0.2, over))
            z = z - 0.05 * (1 - math.cos(bend * math.pi / 2)) - max(0, over - 0.05) + 0.015 * math.sin(y * 8) * smooth(0.05, 0.2, over)
        end = smooth(0.06, 0, v)
        z -= 0.075 * end * end
        y -= 0.02 * math.sin(end * math.pi)
        return Vector((x, y, z))
    grid = [[point(i / n, j / m) for i in range(n + 1)] for j in range(m + 1)]
    under = [[p + Vector((-math.copysign(0.02, p.x) * smooth(0.79, 0.84, abs(p.x)), 0, -0.022)) for p in row] for row in grid]
    w = n + 1
    base = w * (m + 1)
    verts = [p for row in grid for p in row] + [p for row in under for p in row]
    faces, tags = [], []
    colors = ["teal", "mustard", "cream", "red", "teal_light", "sky"]
    for j in range(m):
        for i in range(n):
            a = j * w + i
            faces.append((a, a + 1, a + 1 + w, a + w))
            pi, pj = i // 4, j // 5
            tags.append((pi * 2 + pj * 3 + pi // 3) % len(colors))
            faces.append((base + a, base + a + w, base + a + 1 + w, base + a + 1))
            tags.append(2)
    rim = [i for i in range(w)] + [j * w + n for j in range(1, m + 1)] + [m * w + i for i in range(n - 1, -1, -1)] + [j * w for j in range(m - 1, 0, -1)]
    for a, b in zip(rim, rim[1:] + rim[:1]):
        faces.append((a, base + a, base + b, b))
        tags.append(2)
    obj = mesh(verts, faces, colors[0], fix=False)
    for c in colors[1:]:
        obj.data.materials.append(M(c))
    for face, tag in zip(obj.data.polygons, tags):
        face.material_index = tag
    hem = [verts[i] - Vector((0, 0, 0.011)) for i in rim]
    # Turned-back edge: a fat soft roll showing the cream underside
    edge = [grid[m][i] + Vector((0, -0.045, 0.022)) for i in range(2, n - 1, 2)]
    for k in (0, -1):
        edge[k].z -= 0.02
    roll = [0.055 + 0.011 * math.sin(i * 1.3) + 0.006 * math.sin(i * 2.9) for i in range(len(edge))]
    roll[0] = roll[-1] = 0.035
    return [obj, rope(hem, 0.013, "cream", 5, True), rope(edge, roll, "cream", 12)]


def bed():
    p = [box(-0.84, 0.84, -1.0, 1.0, 0.16, 0.30, "wood", 0.02), box(-0.815, 0.815, -0.97, 0.965, 0.28, 0.535, "white", 0.06, 3),
         rope([(x, y, 0.42) for x, y in rrect(-0.817, 0.817, -0.972, 0.967, 0.06)], 0.007, "sky", 6, True)]
    # Headboard with cushions between chunky posts, and a low footboard
    for s in (-1, 1):
        p += [box(s * 0.80, s * 0.895, 0.955, 1.045, 0, 0.99, "wood_dark", 0.018, 2), cyl((s * 0.8475, 1.0, 0.985), 0.042, 0.02, "wood", 0.006, 18), ball((s * 0.8475, 1.0, 1.05), 0.05, "wood_dark"),
              box(s * 0.81, s * 0.885, -1.045, -0.97, 0, 0.43, "wood_dark", 0.018, 2), ball((s * 0.8475, -1.007, 0.455), 0.042, "wood_dark")]
    p += [box(-0.81, 0.81, 0.975, 1.03, 0.25, 1.0, "wood", 0.02, 1, (0, 0, 0.055), 6), box(-0.81, 0.81, -1.035, -0.985, 0.12, 0.37, "wood", 0.02, 1, (0, 0, 0.03), 4)]
    p += [box(a, a + 0.375, 0.935, 0.985, 0.58, 0.95, "mustard", 0.024, 2, (0, 0.022, 0), 2) for a in (-0.775, -0.3875, 0.0, 0.3875)]
    p += duvet()
    p += [pillow((-0.40, 0.70, 0.62), (0.34, 0.21, 0.045), (10, 0, 5), "white", 0.055), pillow((0.40, 0.66, 0.615), (0.33, 0.21, 0.045), (7, 3, -19), "sky", 0.03)]
    # Sleep mask left on the pillow
    zed = [(-0.115, 0.002), (-0.10, 0.036), (-0.055, 0.046), (0, 0.040), (0.055, 0.046), (0.10, 0.036), (0.115, 0.002), (0.095, -0.036), (0.05, -0.044), (0.012, -0.016), (-0.012, -0.016), (-0.05, -0.044), (-0.095, -0.036)]
    at, turn = (0.40, 0.62, 0.690), (10, 3, -19)
    mask = place([(x, y, 0) for x, y in zed] + [(x, y, 0.014) for x, y in zed], at, turn)
    p.append(loft([mask[:13], mask[13:]], "teal_dark"))
    for s in (-1, 1):
        lash = [(s * 0.055 + d, 0.006 - 0.014 * (1 - (d / 0.028) ** 2), 0.0145) for d in (-0.028, -0.019, -0.009, 0, 0.009, 0.019, 0.028)]
        p += [rope(place(lash, at, turn), 0.0032, "cream", 5), rope(place([(s * 0.11, 0, 0.007), (s * 0.17, 0.02, -0.006), (s * 0.22, 0.05, -0.03)], at, turn), 0.006, "cream", 5)]
    return p


def nightstand():
    p = planks(-0.25, 0.25, -0.225, 0.225, 0.515, 0.55, 2, r=0.01)
    p += carcass(-0.235, 0.235, -0.195, 0.215, 0.335, 0.52, "wood", "wood_light", 0.035)
    p += [box(-0.235, 0.235, -0.195, 0.215, 0.13, 0.155, "wood", 0.006), box(-0.225, 0.225, 0.19, 0.212, 0.14, 0.34, "wood_dark", 0.004)]
    p += [box(s * 0.235, s * 0.213, -0.195, 0.215, 0.153, 0.337, "wood", 0.006) for s in (-1, 1)]
    p += drawer(-0.218, 0.218, 0.345, 0.505, -0.195, "teal")
    p += [box(-0.012, 0.012, -0.2215, -0.21, 0.448, 0.476, "brass", 0.002), box(-0.0018, 0.0018, -0.2222, -0.22, 0.454, 0.468, "ink", 0.0005)]
    p += [leg(s * 0.19, y, 0.135, "wood_dark", 0.016, 0.024, 0.02) for s in (-1, 1) for y in (-0.15, 0.17)]
    # Two bedtime books with a ribbon, and a glass where somebody's teeth sleep
    for z, high, mat, a, b, c, d, turn in ((0.155, 0.036, "book_red", -0.17, 0.05, -0.15, 0.06, 6), (0.191, 0.028, "book_gold", -0.155, 0.04, -0.14, 0.05, -5)):
        p += [box(a, b, c, d, z, z + 0.004, mat, 0.0015, rot=(0, 0, turn)), box(a, b, c, d, z + high - 0.004, z + high, mat, 0.0015, rot=(0, 0, turn)),
              box(a + 0.004, b - 0.006, c + 0.006, d - 0.006, z + 0.003, z + high - 0.003, "paper", 0.002, rot=(0, 0, turn)), box(a - 0.001, a + 0.006, c, d, z, z + high, mat, 0.003, rot=(0, 0, turn))]
    p += [rope([(-0.02, -0.132, 0.203), (-0.022, -0.17, 0.199), (-0.018, -0.18, 0.165)], 0.0035, "glaze_red", 5)]
    p += [lathe([(0.021, 0), (0.026, 0.002), (0.031, 0.088), (0.0285, 0.088), (0.0275, 0.066), (0, 0.066)], (0.145, -0.07, 0.155), "glaze_blue", 18)]
    p += [rope([(0.145 + 0.0175 * math.cos(t), -0.07 + 0.014 * math.sin(t) - 0.004, 0.2255 + dz) for t in [math.pi * (1 + k / 8) for k in range(9)]], 0.0055, mat, 7) for dz, mat in ((0, "pink"), (0.007, "white"))]
    return p


def wardrobe():
    p = carcass(-0.66, 0.66, -0.235, 0.27, 0.09, 2.0, "wood", "wood_light", 0.075)
    p += [box(-0.68, 0.68, -0.262, 0.285, 0.07, 0.13, "wood_dark", 0.014), box(-0.665, 0.665, -0.25, 0.28, 0.128, 0.142, "wood", 0.006)]
    p += [box(-0.68, 0.68, -0.27, 0.285, 1.98, 2.045, "wood_dark", 0.014), box(-0.70, 0.70, -0.30, 0.30, 2.035, 2.10, "wood", 0.018, 2)]
    # little teeth under the crown
    p += [box(-0.655 + 0.0935 * k, -0.655 + 0.0935 * k + 0.045, -0.284, -0.262, 2.008, 2.036, "wood_light", 0.004) for k in range(15)]
    for s in (-1, 1):
        for y in (-0.2, 0.22):
            p.append(lathe([(0.022, 0), (0.036, 0.006), (0.052, 0.036), (0.048, 0.055), (0.03, 0.066), (0.034, 0.075)], (s * 0.60, y, 0), "wood_dark", 16))
        a, b = sorted((s * 0.004, s * 0.645))
        p += panel(a, b, 0.40, 1.965, -0.235, "wood", "wood_light", 0.075, 0.026)
        p.append(box(a + 0.0758, b - 0.0758, -0.259, -0.232, 1.08, 1.15, "wood", 0.004))
        p += drawer(a, b, 0.150, 0.385, -0.235, "wood", 2, 0.026)
        p.append(pull(s * 0.042, -0.263, 1.10, 0.16, upright=True, out=0.03, r=0.008))
        p.append(box(s * 0.042 - 0.012, s * 0.042 + 0.012, -0.2645, -0.257, 1.0, 1.2, "brass", 0.002))
        for z in (0.55, 1.12, 1.82):
            p += hinge(s * 0.648, z, -0.262, s, 0.08)
        # a moon and stars sawn into the doors, to let the moths breathe
        x = s * 0.325
        moon = [(0.045 * math.cos(t), 0.045 * math.sin(t)) for t in [math.radians(60 + 240 * k / 14) for k in range(15)]] + [(0.018 + 0.034 * math.cos(t), 0.034 * math.sin(t)) for t in [math.radians(290 - 220 * k / 12) for k in range(13)]]
        p.append(slab([(x + a * -s, 1.80 + b) for a, b in moon][::-s], -0.2545, -0.24, "ink"))
        for dx, dz, size in ((0.03, 0.02, 0.016), (0.055, -0.03, 0.011)):
            star = [(x + s * dx + size * (1 if k % 2 == 0 else 0.42) * math.sin(math.pi * k / 5), 1.80 + dz + size * (1 if k % 2 == 0 else 0.42) * math.cos(math.pi * k / 5)) for k in range(10)]
            p.append(slab(star, -0.2545, -0.24, "ink"))
    # The key, with a tassel so nobody loses it again
    p += [cyl((0.042, -0.2645, 1.015), 0.004, 0.022, "brass", 0.001, 8, (90, 0, 0)), rope([(0.042 + 0.011 * math.cos(t), -0.288, 1.015 + 0.011 * math.sin(t)) for t in [math.tau * k / 12 for k in range(12)]], 0.003, "brass", 6, True),
          rope([(0.042, -0.288, 1.005), (0.045, -0.287, 0.975)], 0.0018, "red_dark", 5), lathe([(0.012, 0), (0.0075, 0.028), (0.008, 0.032), (0.004, 0.04)], (0.045, -0.284, 0.935), "red_dark", 10)]
    # A striped sleeve caught in the doors
    path = curve([(0.0, -0.245, 0.88), (0.006, -0.278, 0.86), (0.02, -0.284, 0.76), (0.012, -0.284, 0.66), (0.024, -0.285, 0.57)], 3)
    for k in range(len(path) - 1):
        a, b = path[k], path[k + 1]
        ring = [[(q.x + (0.028 + 0.0018 * (k + e)) * math.cos(t), q.y + 0.012 * math.sin(t), q.z) for t in [2 * math.pi * i / 12 for i in range(12)]] for e, q in enumerate((a, b))]
        p.append(loft(ring, "red" if k % 2 else "cream"))
    p += [lathe([(0.046, 0), (0.046, 0.026), (0.04, 0.03)], (0, 0, 0), "teal", 12)]
    for v in p[-1].data.vertices:
        v.co = Vector((0.024 + v.co.x, -0.285 + v.co.y * 0.31, 0.545 + v.co.z))
    return p


def dresser():
    p = planks(-0.65, 0.65, -0.25, 0.25, 0.86, 0.90, 3, r=0.012)
    p += carcass(-0.625, 0.625, -0.195, 0.235, 0.10, 0.865, "wood", "wood_light", 0.055) + [box(-0.635, 0.635, -0.208, 0.24, 0.09, 0.13, "wood_dark", 0.01)]
    p += [box(-0.632, 0.632, -0.205, 0.238, 0.852, 0.862, "wood_dark", 0.004)]
    p += [leg(s * 0.56, y, 0.10, "wood_dark", 0.022, 0.034, 0.015) for s in (-1, 1) for y in (-0.17, 0.18)]
    rows = ((0.145, 0.375), (0.385, 0.615), (0.625, 0.85))
    for s in (-1, 1):
        a, b = sorted((s * 0.004, s * 0.612))
        for k, (z0, z1) in enumerate(rows):
            if s > 0 and k == 2:
                # Left ajar, with a sock trying to escape
                p += drawer(a, b, z0, z1 - 0.012, -0.213, "teal", 2) + [box(a + 0.02, b - 0.02, -0.218, -0.19, z0 + 0.01, z1 - 0.045, "wood_light", 0.004)]
                p += [rope(curve([(0.20, -0.205, 0.835), (0.20, -0.228, 0.848), (0.20, -0.244, 0.82), (0.20, -0.249, 0.73)], 4), 0.021, "mustard", 10), rope(curve([(0.20, -0.249, 0.735), (0.205, -0.251, 0.71), (0.232, -0.251, 0.692), (0.268, -0.251, 0.688)], 3), [0.021, 0.022, 0.024, 0.024, 0.023, 0.022, 0.021, 0.02, 0.019, 0.017], "mustard", 10),
                      ball((0.268, -0.251, 0.688), (0.024, 0.0185, 0.0185), "red", detail=10), ball((0.206, -0.251, 0.704), (0.022, 0.021, 0.02), "red", detail=10)]
                p += [rope([(0.20, -0.2485, z), (0.20, -0.249, z - 0.012)], 0.0222, "cream", 10) for z in (0.80, 0.77)]
            elif s < 0 and k == 1:
                # one knob got lost and was replaced by a much better one
                p += drawer(a, b, z0, z1, -0.195, "teal", 0)
                x = a + (b - a) * 0.22
                p += [knob(a + (b - a) * 0.78, -0.219, (z0 + z1) / 2), lathe([(0.009, 0), (0.008, 0.008), (0.024, 0.016), (0.026, 0.024), (0.02, 0.031), (0, 0.034)], (x, -0.219, (z0 + z1) / 2), "glaze_red", 16, (90, 0, 0))]
                p += [ball((x + dx, -0.2475 - 0.0015 * (1 - abs(dx) * 60), (z0 + z1) / 2 + dz), (0.0038, 0.002, 0.0038), "white", detail=8) for dx, dz in ((-0.01, 0.007), (0.009, 0.009), (0.0, -0.004), (0.013, -0.008), (-0.013, -0.009))]
            else:
                p += drawer(a, b, z0, z1, -0.195, "teal", 2)
    p += note(-0.575, -0.525, 0.80, 0.832, -0.2205, "paper", 2, rot=-7)
    return p


run({"bed": (1.8, 1.1, 2.1, bed), "nightstand": (0.5, 0.55, 0.45, nightstand), "wardrobe": (1.4, 2.1, 0.6, wardrobe), "dresser": (1.3, 0.9, 0.5, dresser)}, columns=2)
