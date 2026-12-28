"""A holiday snow globe of a house, with somebody on the ladder."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
random.seed(12)
base = plastic("Bakelite", (0.16, 0.08, 0.06))
brass = metal()
ink = matte("Ink", INK)
snow = matte("Snow", (0.86, 0.88, 0.92))
siding = matte("Siding", (0.6, 0.42, 0.28))
trim = matte("Trim", (0.82, 0.78, 0.68))
roof = matte("Roof", (0.28, 0.17, 0.16))
brick = rough("Brick", (0.45, 0.22, 0.17))
pine = matte("Pine", (0.14, 0.26, 0.17))
bark = wood("Bark", (0.25, 0.17, 0.11))
lit = glow("Windows", (0.98, 0.7, 0.32), 1.6)
black = matte("Black", (0.09, 0.09, 0.1))

lathe([(0, 0), (0.122, 0), (0.126, 0.004), (0.126, 0.014), (0.12, 0.02), (0.112, 0.024), (0.106, 0.036), (0.105, 0.052), (0.109, 0.062), (0.115, 0.067), (0.115, 0.075), (0.11, 0.079), (0.1, 0.08)], base, sides=48, steps=3)
for i in range(24):
    a = math.tau * (i + 0.5) / 24
    if abs(math.sin(a / 2)) > 0.42:
        slab((math.sin(a) * 0.1055, -math.cos(a) * 0.1055, 0.044), (0.012, 0.006, 0.026), 0.002, base, (0, 0, math.degrees(a)))
ring((0, 0, 0.0795), 0.1035, 0.0035, brass, around=48, sides=8)
plate((0, -0.1085, 0.0445), (0.088, 0.026), [("WISH YOU", 0.0074, 0.0055), ("WEREN'T HERE", 0.0074, -0.0055)], brass, ink, (3, 0, 0))

# Snowy ground in the glass.
lathe([(0.1, 0.08), (0.098, 0.088), (0.06, 0.098), (0.025, 0.101), (0, 0.101)], snow, sides=32, steps=3, ridges=3, depth=0.03)
house = [slab((0, 0, 0.022), (0.078, 0.056, 0.05), 0.001, siding, rounds=1)]
house += [slab((0, -0.0285, 0.0045 + i * 0.0052), (0.078, 0.0014, 0.0044), 0.0004, siding, (6, 0, 0), 1) for i in range(9)]
house += [slab((s * 0.0395, 0, 0.0045 + i * 0.0052), (0.0014, 0.056, 0.0044), 0.0004, siding, (0, s * -6, 0), 1) for i in range(9) for s in (-1, 1)]
house += [slab((sx * 0.039, sy * 0.028, 0.022), (0.004, 0.004, 0.05), 0.0006, trim, rounds=1) for sx in (-1, 1) for sy in (-1, 1)]
for s in (-1, 1):
    house.append(turned(outward(cutout((0, 0, 0), [(-0.028, 0), (0.028, 0), (0, 0.0305)], 0.0022, siding)), (s * 0.0385, 0, 0.047), (0, 0, 90)))
    # Shingles, then a thick, uneven blanket of snow higher up.
    for i in range(5):
        house.append(slab((0, s * (0.0345 - i * 0.0068), 0.0445 + i * 0.0073), (0.09, 0.0108, 0.002), 0.0005, roof, (s * -47, 0, 0), 1))
    edge = [(-0.044 + i * 0.0088, -0.013 - random.uniform(0, 0.005)) for i in range(11)]
    house.append(turned(board((0, 0, 0), edge + [(0.044, 0.018), (-0.044, 0.018)], 0.006, snow, 0.0026), (0, s * 0.0145, 0.0685), (s * 43, 0, 0)))
house.append(slab((0.022, 0.012, 0.08), (0.0135, 0.0135, 0.034), 0.001, brick))
house.append(slab((0.022, 0.012, 0.098), (0.017, 0.017, 0.004), 0.001, trim))
house.append(slab((0.022, 0.012, 0.1012), (0.0155, 0.0155, 0.004), 0.0018, snow))


def window(x, z, w=0.0125, h=0.0145, y=-0.0295):
    parts = [slab((x, y, z), (w, 0.0012, h), 0.0002, lit, rounds=1)]
    parts += [slab((x + s * w / 2, y - 0.0008, z), (0.0018, 0.0022, h + 0.002), 0.0003, trim, rounds=1) for s in (-1, 0, 1)]
    parts += [slab((x, y - 0.0008, z + s * h / 2), (w + 0.002, 0.0022, 0.0018), 0.0003, trim, rounds=1) for s in (-1, 0, 1)]
    return parts + [slab((x, y - 0.0018, z - h / 2 - 0.0002), (w + 0.004, 0.0045, 0.002), 0.0006, snow, rounds=1)]


house += window(-0.026, 0.016) + window(0.0265, 0.016) + window(-0.018, 0.0365, 0.0105, 0.0095)
house += [slab((0.0025, -0.0298, 0.0125), (0.0115, 0.002, 0.022), 0.0005, matte("Door", (0.42, 0.1, 0.09)), rounds=1), ball((0.0062, -0.0312, 0.0118), 0.0009, brass, detail=6),
          slab((0.0025, -0.034, 0.0022), (0.018, 0.011, 0.004), 0.0008, trim), slab((0.0025, -0.0345, 0.0275), (0.021, 0.013, 0.0018), 0.0005, roof, (14, 0, 0), 1), slab((0.0025, -0.0345, 0.0295), (0.0215, 0.0135, 0.0028), 0.0012, snow, (14, 0, 0))]
# The visitor, halfway up to the attic window.
top, foot = Vector((-0.0185, -0.0315, 0.034)), Vector((-0.0185, -0.0465, 0.0))
house += [rope([foot + Vector((s * 0.0045, 0, 0)), top + Vector((s * 0.0045, 0, 0))], [0.0008, 0.0008], bark, 5) for s in (-1, 1)]
house += [rope([foot.lerp(top, t) + Vector((-0.0045, 0, 0)), foot.lerp(top, t) + Vector((0.0045, 0, 0))], [0.0007, 0.0007], bark, 5) for t in (0.12, 0.27, 0.42, 0.57, 0.72, 0.87)]
M = foot.lerp(top, 0.5) + Vector((0, -0.0045, 0.002))
house += [rope([M + Vector((0, 0, -0.001)), M + Vector((0, 0.001, 0.006)), M + Vector((0, 0.0012, 0.0085))], [0.0028, 0.0033, 0.002], black, 8, 2),
          ball(M + Vector((0, 0.0012, 0.0118)), (0.0022, 0.0022, 0.0026), matte("Skin", (0.7, 0.5, 0.4)), detail=8),
          lathe([(0.0025, 0), (0.0024, 0.0014), (0, 0.0028)], black, M + Vector((0, 0.0012, 0.0122)), 10, 2),
          ball(M + Vector((0.0042, -0.003, 0.0045)), (0.0036, 0.0032, 0.0045), matte("Sack", (0.55, 0.44, 0.28)), detail=10)]
for s in (-1, 1):
    house.append(rope([M + Vector((s * 0.0018, 0, 0)), M + Vector((s * 0.0028, 0.0002, -0.0045)), M + Vector((s * 0.002, 0.0022, -0.0085 + (s + 1) * 0.0013))], [0.0016, 0.0014, 0.0011], black, 6, 2))
    house.append(rope([M + Vector((s * 0.0028, 0, 0.0072)), M + Vector((s * 0.0045, 0.0028, 0.0082)), M + Vector((s * 0.0042, 0.0052, 0.0118))], [0.0013, 0.0011, 0.001], black, 6, 2))
turned(join(house), (-0.012, 0.004, 0.098), (0, 0, 14))


def tree(at, tall):
    """A fir: a trunk with rings of drooping branches, each one a small notched card."""
    at = Vector(at)
    rope([at, at + Vector((0, 0, tall))], [0.0022, 0.0006], bark, 6)
    for level in range(8):
        t = level / 7
        reach, z = tall * 0.36 * (1 - t) + 0.002, tall * (0.2 + 0.8 * t)
        for i in range(9):
            twig = [(-0.12, 0), (0.12, 0), (0.24, 0.4), (0.12, 0.45), (0.16, 0.75), (0, 1), (-0.16, 0.75), (-0.12, 0.45), (-0.24, 0.4)]
            card = outward(cutout((0, 0, 0), [(x * reach, y * reach) for x, y in twig], 0.0012, pine if (i + level) % 4 else snow))
            turned(turned(card, (0, 0, 0), (118, 0, 0)), at + Vector((0, 0, z)), (0, 0, 40 * i + level * 17))


tree((0.058, 0.02, 0.095), 0.078)
tree((-0.068, 0.04, 0.094), 0.062)
tree((0.03, 0.064, 0.094), 0.09)
# A picket fence.
for x in (-0.062, -0.052, 0.036, 0.046, 0.056):
    slab((x, -0.056, 0.1), (0.0035, 0.002, 0.014), 0.0005, trim, rounds=1)
for z in (0.0985, 0.103):
    slab((-0.058, -0.0565, z), (0.02, 0.0015, 0.002), 0.0003, trim, rounds=1)
    slab((0.046, -0.0565, z), (0.028, 0.0015, 0.002), 0.0003, trim, rounds=1)
C, G = Vector((0, 0, 0.183)), 0.128
for i in range(120):
    way = Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(0.25, 0.8))).normalized() * random.uniform(0.07, 0.119)
    if way.z > -0.05:
        slab(C + way, (0.0026, 0.0026, 0.0008), 0.0002, snow, [random.uniform(0, 180) for _ in range(3)], 1)
lathe([(math.sin(math.radians(a)) * G, -math.cos(math.radians(a)) * G) for a in range(52, 181, 6)], glass("Bowl", (0.84, 0.92, 0.97), 0.05), C, 48, 1)


def bend(p):
    """The village fills the glass, and the house leans on its chimney."""
    r = math.hypot(p.x, p.y)
    if 0.094 < p.z < 0.23 and r < 0.105:
        near = 1 - ease(0.07, 0.105, r)
        p = grow(p, (0, 0, 0.097), 0.32 * near)
        p.x += 0.1 * near * (p.z - 0.097)
    return p


finish(bend)
