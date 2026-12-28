"""A walnut table radio with a taped antenna."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
walnut = wood("Walnut", (0.36, 0.2, 0.11))
cream = plastic("Cream", (0.8, 0.74, 0.6))
brown = plastic("Brown", (0.17, 0.09, 0.06))
brass = metal()
chrome = metal("Chrome", CHROME)
ink = matte("Ink", INK)
cloth = matte("Cloth", (0.5, 0.41, 0.27))
dark = matte("Dark", (0.1, 0.07, 0.06))
tape = matte("Tape", (0.72, 0.68, 0.56))

# A box of boards: the sides wrap round a face that sits a little back.
outer = arc(0.166, 0.21, 0.015, 0.015, 0, 90, 5) + arc(-0.166, 0.21, 0.015, 0.015, 90, 180, 5) + arc(-0.166, 0.03, 0.015, 0.015, 180, 270, 5) + arc(0.166, 0.03, 0.015, 0.015, 270, 360, 5)
board((0, 0.004, 0), outer, 0.118, walnut, 0.0025)
for z in (0.0215, 0.2185):
    slab((0, -0.0585, z), (0.345, 0.014, 0.013), 0.0022, walnut)
for s in (-1, 1):
    slab((s * 0.1745, -0.0585, 0.12), (0.013, 0.014, 0.19), 0.0022, walnut)
slab((0, -0.0555, 0.12), (0.337, 0.006, 0.185), 0.001, cream, rounds=1)
for x in (-0.14, 0.14):
    for y in (-0.036, 0.044):
        lathe([(0, 0), (0.009, 0), (0.0105, 0.016), (0, 0.016)], brown, (x, y, 0), 14, 1)

# Woven speaker cloth in a brass frame, with a crooked badge.
S = Vector((-0.082, -0.059, 0.122))
slab(S, (0.152, 0.002, 0.158), 0.0008, dark, rounds=1)
for i in range(38):
    slab(S + Vector(((i - 18.5) * 0.004, -0.0011, 0)), (0.0025, 0.0012, 0.155), 0.0004, cloth, rounds=1)
for i in range(26):
    slab(S + Vector((0, -0.0015, (i - 12.5) * 0.006)), (0.15, 0.0011, 0.0024), 0.0004, cloth, rounds=1)
for s in (-1, 1):
    slab(S + Vector((s * 0.0765, -0.002, 0)), (0.004, 0.006, 0.164), 0.0014, brass, rounds=1)
    slab(S + Vector((0, -0.002, s * 0.08)), (0.157, 0.006, 0.004), 0.0014, brass, rounds=1)
for i in range(3):
    slab(S + Vector((0, -0.004, -0.04 + i * 0.04)), (0.153, 0.004, 0.004), 0.0012, brass, rounds=1)
turned(join([slab((0, 0, 0), (0.078, 0.003, 0.0125), 0.001, brass, rounds=1), letters((0, -0.0017, 0), "NIGHT OWL", 0.0078, ink)]), S + Vector((-0.03, -0.0065, -0.0585)), (0, 4, 0))

# The dial: a lit glass strip with a needle.
slab((0.083, -0.0595, 0.17), (0.146, 0.006, 0.062), 0.002, brown)
slab((0.083, -0.062, 0.17), (0.134, 0.004, 0.05), 0.001, glow("Dial", (0.86, 0.62, 0.3), 0.9), rounds=1)
for i in range(29):
    slab((0.027 + i * 0.004, -0.0643, 0.172), (0.0006, 0.0006, 0.008 if i % 4 == 0 else 0.0042), 0.0001, ink, rounds=1)
letters((0.083, -0.0641, 0.1855), "54   60   70   80   100   130   160", 0.0058, ink)
letters((0.083, -0.0641, 0.157), "OSLO    PARIS    NEXT DOOR    MARS", 0.0046, ink)
slab((0.0655, -0.0652, 0.17), (0.0012, 0.0012, 0.044), 0.0003, plastic("Red", (0.62, 0.08, 0.06)), rounds=1)
for s in (-1, 1):
    slab((0.083 + s * 0.0695, -0.0632, 0.17), (0.004, 0.005, 0.058), 0.0012, brass, rounds=1)
    slab((0.083, -0.0632, 0.17 + s * 0.0275), (0.143, 0.005, 0.004), 0.0012, brass, rounds=1)

for s, word in ((-1, "LOUD"), (1, "TUNE")):
    at = Vector((0.083 + 0.0385 * s, -0.0585, 0.097))
    lathe([(0.032, 0), (0.032, 0.003), (0.029, 0.0045), (0, 0.003)], brass, at, 28, 1, (90, 0, 0))
    lathe([(0.0275, 0.002), (0.026, 0.019), (0.0235, 0.022), (0.02, 0.021), (0, 0.021)], brown, at, 72, 1, (90, 0, 0), ridges=24, depth=0.022, crisp=30)
    slab(at + Vector((0.0085 * s, -0.0225, 0.0098)), (0.0028, 0.0014, 0.0115), 0.0003, cream, (0, 40 * s, 0), 1)
    letters(at + Vector((0, 0.0, -0.0375)), word, 0.0062, ink)
    for i in range(11):
        a = math.radians(-135 + i * 27)
        slab(at + Vector((math.sin(a) * 0.0345, 0.0001, math.cos(a) * 0.0345)), (0.0008, 0.0008, 0.0035), 0.0001, ink, (0, math.degrees(a), 0), 1)
for i in range(5):
    slab((0.043 + i * 0.02, -0.062 - (0.0 if i == 2 else 0.003), 0.04), (0.0175, 0.014, 0.0135), 0.003, cream if i != 2 else brown)

# A leather strap handle, held by brass plates.
leather = matte("Leather", (0.24, 0.12, 0.07))
strap = [(-0.125, 0.232), (-0.118, 0.247), (-0.09, 0.257), (0, 0.261), (0.045, 0.257), (0.073, 0.247), (0.08, 0.232)]
line = curve_through([(x, z) + () for x, z in strap], 6)
points, faces = [], []
for i, p in enumerate(line):
    a, b = line[max(i - 1, 0)], line[min(i + 1, len(line) - 1)]
    n = Vector((-(b[1] - a[1]), b[0] - a[0])).normalized() * 0.0025
    for x, y, z in ((p[0] - n[0], -0.012, p[1] - n[1]), (p[0] + n[0], -0.0115, p[1] + n[1]), (p[0] + n[0], 0.0115, p[1] + n[1]), (p[0] - n[0], 0.012, p[1] - n[1])):
        points.append((x, y, z))
for i in range(len(line) - 1):
    faces += [[i * 4 + s, i * 4 + (s + 1) % 4, (i + 1) * 4 + (s + 1) % 4, (i + 1) * 4 + s] for s in range(4)]
import shapes
outward(shapes._mesh(points, faces, leather, crisp=40))
for i in range(3, len(line) - 3):
    p, q = line[i], line[i + 1]
    for y in (-0.009, 0.009):
        rope([(p[0] + (q[0] - p[0]) * 0.2, y, p[1] + 0.0027), (p[0] + (q[0] - p[0]) * 0.75, y, p[1] + (q[1] - p[1]) * 0.6 + 0.0027)], [0.0006, 0.0006], cream, 5)
for x in (-0.125, 0.08):
    slab((x, 0, 0.2275), (0.026, 0.032, 0.005), 0.0015, brass)
    slab((x, 0, 0.236), (0.009, 0.03, 0.014), 0.002, brass)
    for y in (-0.0125, 0.0125):
        lathe([(0.0022, 0), (0.0018, 0.001), (0, 0.0013)], brass, (x + 0.0085, y, 0.23), 8, 1)

# The antenna snapped once.
lathe([(0.009, 0), (0.009, 0.004), (0.0065, 0.007), (0.0065, 0.016), (0, 0.018)], chrome, (0.15, 0.032, 0.225), 16, 1)
rope([(0.15, 0.032, 0.238), (0.05, 0.032, 0.278)], [0.0034, 0.0034], chrome, 8)
rope([(0.052, 0.032, 0.2772), (-0.004, 0.032, 0.297)], [0.0026, 0.0026], chrome, 8)
rope([(-0.004, 0.032, 0.297), (-0.05, 0.032, 0.306)], [0.0018, 0.0018], chrome, 8)
ball((-0.052, 0.032, 0.3065), 0.0038, chrome, detail=10)
rope([(0.022, 0.032, 0.2878), (-0.004, 0.032, 0.2972), (-0.02, 0.032, 0.3002)], [0.0052, 0.0062, 0.0048], tape, 10, 2)
cutout((-0.003, 0.0315, 0.289), [(-0.0075, 0.007), (0.0075, 0.005), (0.0055, -0.008), (0.001, -0.005), (-0.005, -0.009)], 0.0008, tape)

# The back: pressed board with slots, screws and a warning.
slab((0, 0.0635, 0.12), (0.318, 0.004, 0.176), 0.0012, matte("Pressboard", (0.3, 0.2, 0.13)), rounds=1)
for i in range(12):
    slab((0.03, 0.0657, 0.1 + i * 0.0075), (0.17, 0.0008, 0.0026), 0.0002, ink, rounds=1)
for x in (-0.148, 0.148):
    for z in (0.042, 0.198):
        lathe([(0.0036, 0), (0.003, 0.0014), (0, 0.0016)], brass, (x, 0.0655, z), 10, 1, (-90, 0, 0))
turned(letters((0, 0, 0), "NO USER SERVICEABLE JAZZ INSIDE", 0.0072, ink), (0.0, 0.0657, 0.063), (0, 0, 180))
# Wider at the top, with a belly.
finish(lambda p: Vector((p.x * (0.9 + 0.16 * ease(0.0, 0.24, p.z)), p.y * (0.92 + 0.16 * math.sin(math.pi * min(1, p.z / 0.24))), p.z + 0.012 * math.cos(p.x * 9) * ease(0.1, 0.23, p.z))))
