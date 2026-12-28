"""A cactus in a clay pot, with a polite warning."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
import random
random.seed(5)
clay_pot = rough("Pot", (0.62, 0.34, 0.22))
soil = rough("Soil", (0.17, 0.12, 0.09))
green = matte("Cactus", (0.21, 0.35, 0.2))
spine = matte("Spines", (0.78, 0.68, 0.48))
wool = matte("Areoles", (0.72, 0.65, 0.5))
pink = matte("Blossom", (0.78, 0.25, 0.42))
pollen = matte("Pollen", (0.85, 0.65, 0.2))
ink = matte("Ink", INK)
blue = glaze("Saucer", (0.22, 0.32, 0.4))

lathe([(0, 0), (0.07, 0), (0.086, 0.005), (0.094, 0.016), (0.0925, 0.018), (0.089, 0.0165), (0.08, 0.0085), (0, 0.007)], blue, sides=36, steps=2)
lathe([(0, 0.0075), (0.062, 0.0075), (0.0645, 0.01), (0.0805, 0.088), (0.0815, 0.0905), (0.0905, 0.0905), (0.0925, 0.093), (0.0945, 0.118), (0.0925, 0.121), (0.0865, 0.121), (0.085, 0.118), (0.083, 0.1)], clay_pot, sides=40, steps=1, crisp=30)
lathe([(0.0842, 0.1035), (0.05, 0.108), (0, 0.11)], soil, sides=24, steps=1)
for i in range(46):
    a, r = random.uniform(0, math.tau), random.uniform(0.05, 0.08)
    slab((math.sin(a) * r, -math.cos(a) * r, 0.1075), [random.uniform(0.004, 0.0105) for _ in range(3)], 0.002, rough("Gravel %d" % (i % 3), ((0.55, 0.52, 0.47), (0.4, 0.36, 0.32), (0.66, 0.6, 0.5))[i % 3]), [random.uniform(0, 90) for _ in range(3)], 1)


def stem(path, radii, ribs):
    """A ribbed stem with woolly dots and a fan of spines along every rib."""
    line = curve_through([(*p, r) for p, r in zip(path, radii)], 7)
    sides = ribs * 8
    points, faces, spots = [], [], []
    side = Vector((0, -1, 0))
    for i, p in enumerate(line):
        ahead = (line[min(i + 1, len(line) - 1)].to_3d() - line[max(i - 1, 0)].to_3d()).normalized()
        side = (side - ahead * side.dot(ahead)).normalized()
        other = ahead.cross(side)
        for s in range(sides):
            t = math.tau * s / sides
            r = max(p[3], 0.0005) * (1 - 0.2 * abs(math.sin(t * ribs / 2)) ** 1.4)
            points.append(tuple(p.to_3d() + (side * math.cos(t) + other * math.sin(t)) * r))
        if i % 3 == 0 and 0 < i < len(line) - 1:
            for rib in range(ribs):
                t = math.tau * rib / ribs
                spots.append((p.to_3d() + (side * math.cos(t) + other * math.sin(t)) * p[3], side * math.cos(t) + other * math.sin(t), ahead))
    n = len(line)
    faces = [[i * sides + s, i * sides + (s + 1) % sides, (i + 1) * sides + (s + 1) % sides, (i + 1) * sides + s] for i in range(n - 1) for s in range(sides)]
    faces.append([(n - 1) * sides + s for s in range(sides)])
    import shapes
    outward(shapes._mesh(points, faces, green, crisp=70))
    thorns, sheet, tips, caps = [], [], [], []
    for at, out, ahead in spots:
        if at.z < 0.116:
            continue
        m = len(tips)
        a, b = ahead * 0.0026, out.cross(ahead) * 0.0026
        tips += [tuple(at + a), tuple(at + b), tuple(at - a), tuple(at - b), tuple(at + out * 0.0016)]
        caps += [[m, m + 1, m + 4], [m + 1, m + 2, m + 4], [m + 2, m + 3, m + 4], [m + 3, m, m + 4]]
        for k in range(6):
            a = math.tau * k / 6 + random.random()
            way = (out * random.uniform(0.6, 1.0) + (ahead * math.sin(a) + out.cross(ahead) * math.cos(a)) * (0.0 if k == 0 else 0.85)).normalized()
            across = way.orthogonal().normalized() * 0.0006
            m = len(thorns)
            long = 0.0145 if k == 0 else 0.0095
            thorns += [tuple(at + across), tuple(at - across * 0.5 + way.cross(across) * 0.9), tuple(at - across * 0.5 - way.cross(across) * 0.9), tuple(at + way * long)]
            sheet += [[m, m + 1, m + 3], [m + 1, m + 2, m + 3], [m + 2, m, m + 3]]
    shapes._mesh(thorns, sheet, spine, crisp=180)
    outward(shapes._mesh(tips, caps, wool, crisp=180))


stem([(0, 0, 0.1), (0.001, 0, 0.15), (0.0, 0, 0.23), (-0.003, 0, 0.32), (-0.004, 0, 0.375), (-0.004, 0, 0.4), (-0.004, 0, 0.407)], [0.044, 0.049, 0.052, 0.049, 0.038, 0.021, 0.002], 11)
stem([(0.03, 0, 0.215), (0.072, 0, 0.213), (0.102, 0, 0.232), (0.11, 0, 0.275), (0.111, 0, 0.32), (0.111, 0, 0.337), (0.111, 0, 0.341)], [0.02, 0.0225, 0.025, 0.026, 0.022, 0.012, 0.001], 8)
stem([(-0.03, 0.004, 0.27), (-0.064, 0.004, 0.268), (-0.09, 0.004, 0.284), (-0.096, 0.004, 0.32), (-0.096, 0.004, 0.345), (-0.096, 0.004, 0.357), (-0.096, 0.004, 0.36)], [0.017, 0.0195, 0.0215, 0.0215, 0.017, 0.009, 0.001], 7)


def blossom(at, size):
    """Three rows of pointed petals round a yellow middle."""
    at = Vector(at)
    for row, (count, lean, long) in enumerate(((9, 22, 1.0), (8, 42, 0.9), (6, 62, 0.7))):
        for i in range(count):
            petal = [(-0.12, 0), (-0.2, 0.45), (-0.13, 0.8), (0, 1.0), (0.13, 0.8), (0.2, 0.45), (0.12, 0)]
            turned(turned(cutout((0, 0, 0), [(x * size, z * size * long) for x, z in petal], 0.0008, pink), (0, 0, 0), (90 - lean, 0, 0)), at + Vector((0, 0, row * 0.0015)), (0, 0, 360 * (i + row * 0.5) / count))
    ball(at + Vector((0, 0, size * 0.16)), (size * 0.17, size * 0.17, size * 0.22), pollen, detail=10)


blossom((-0.004, 0, 0.405), 0.034)
blossom((0.111, 0, 0.339), 0.018)

# A split garden stake with a hand painted board.
plank = wood("Plank", (0.52, 0.4, 0.26))
paint = matte("Paint", (0.16, 0.12, 0.1))
slab((-0.05, -0.0745, 0.14), (0.008, 0.005, 0.105), 0.001, plank, (4, 2, -10), 1)
sign = [board((0, 0, 0), [(-0.045, -0.02), (0.044, -0.0215), (0.046, 0.001), (0.0445, 0.0205), (-0.044, 0.019), (-0.0455, 0.004)], 0.006, plank, 0.001, rounds=1),
        letters((0, -0.0033, 0.0085), "FREE", 0.0115, paint), letters((0, -0.0033, -0.0075), "HUGS", 0.0115, paint)]
sign += [lathe([(0.0019, 0), (0.0017, 0.0007), (0, 0.001)], metal("Steel", CHROME), (0, -0.0028, z), 8, 1, (90, 0, 0)) for z in (-0.0165, 0.0165)]
turned(join(sign), (-0.05, -0.08, 0.182), (4, -5, -10))


def bend(p):
    up = ease(0.12, 0.2, p.z)
    if p.z > 0.12 and p.y > -0.066:
        p.x, p.y = p.x * (1 + 0.1 * up) + 0.016 * math.sin((p.z - 0.12) * 11), p.y * (1 + 0.18 * up)
    return p


finish(bend)
