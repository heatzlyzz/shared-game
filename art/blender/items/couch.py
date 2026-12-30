"""A plump pink loveseat with rolled arms, crochet doilies and one spring that has had enough. Takes two to carry."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
pink = plush("Pink", (0.5, 0.25, 0.3))
deep = plush("Deep pink", (0.34, 0.12, 0.17))
teal = plush("Teal", (0.14, 0.32, 0.33))
sunny = plush("Sunny", (0.6, 0.43, 0.2))
lace = matte("Lace", (0.96, 0.93, 0.85))
legs = wood("Legs", (0.42, 0.22, 0.11))
brass = metal()

# Legs like turned bed knobs.
for x in (-0.6, 0.6):
    for y in (-0.22, 0.22):
        lathe([(0, 0), (0.024, 0), (0.03, 0.012), (0.022, 0.03), (0.036, 0.06), (0.044, 0.095), (0.03, 0.12), (0, 0.12)], legs, (x, y, 0), 20)
# The base, with a fat piping along its front.
slab((0, 0.01, 0.2), (1.32, 0.56, 0.18), 0.055, deep, rounds=4)
rope([(-0.55, -0.268, 0.165), (0, -0.27, 0.165), (0.55, -0.268, 0.165)], [0.009, 0.009, 0.009], sunny, 12)
# Two seat cushions that bulge.
for s in (-1, 1):
    cushion = slab((s * 0.276, -0.045, 0.345), (0.545, 0.49, 0.17), 0.075, pink, (0, s * 1.5, 0), rounds=5)
    rope([(s * 0.05, -0.286, 0.345), (s * 0.276, -0.296, 0.352), (s * 0.505, -0.286, 0.345)], [0.009, 0.009, 0.009], deep, 10)
# The back: three humps, like a cloud, with buttons pulled in.
for x, w, z in ((-0.36, 0.42, 0.56), (0, 0.46, 0.6), (0.36, 0.42, 0.56)):
    slab((x, 0.2, z - 0.06), (w, 0.2, 0.42), 0.095, pink, (-6, 0, 0), rounds=6)
rope([(-0.56, 0.215, 0.66), (-0.5, 0.215, 0.712), (-0.36, 0.22, 0.722), (-0.22, 0.22, 0.716), (-0.17, 0.22, 0.735), (0, 0.225, 0.762), (0.17, 0.22, 0.735), (0.22, 0.22, 0.716), (0.36, 0.22, 0.722), (0.5, 0.215, 0.712), (0.56, 0.215, 0.66)], [0.02] * 11, sunny, 14)
for x, z in ((-0.36, 0.56), (0, 0.6), (0.36, 0.56)):
    ball((x, 0.092, z), (0.021, 0.012, 0.021), sunny, detail=14)
    for a in (45, 135, 225, 315):
        r = math.radians(a)
        rope([(x + math.cos(r) * 0.02, 0.094, z + math.sin(r) * 0.02), (x + math.cos(r) * 0.075, 0.094, z + math.sin(r) * 0.075)], [0.004, 0.0015], deep, 8)
# Rolled arms, with a daisy on each front.
for s in (-1, 1):
    slab((s * 0.63, -0.01, 0.31), (0.17, 0.58, 0.36), 0.06, pink, rounds=4)
    loft([(-0.315, 0.5, 0.085, 0.082), (-0.29, 0.5, 0.102, 0.098), (0.05, 0.505, 0.104, 0.1), (0.27, 0.51, 0.1, 0.098), (0.3, 0.51, 0.08, 0.08)], pink, 30, 4)
    arm = bpy.context.object
    for v in arm.data.vertices:
        v.co.x += s * 0.64
    ring((s * 0.64, -0.329, 0.5), 0.068, 0.009, sunny, (90, 0, 0))
    # Pleats that run to a covered button.
    for k in range(12):
        a = math.tau * k / 12
        rope([(s * 0.64 + math.cos(a) * 0.018, -0.343, 0.5 + math.sin(a) * 0.018), (s * 0.64 + math.cos(a) * 0.064, -0.333, 0.5 + math.sin(a) * 0.06)], [0.0045, 0.002], deep, 6)
    ball((s * 0.64, -0.343, 0.5), (0.021, 0.012, 0.021), sunny, detail=16)
# A doily on one arm, with a scalloped edge.
for i in range(9):
    ball((-0.64 + math.sin(math.radians(-64 + i * 16)) * 0.106, -0.12, 0.503 + math.cos(math.radians(-64 + i * 16)) * 0.106), (0.018, 0.012, 0.018), lace, detail=10)
    ball((-0.64 + math.sin(math.radians(-64 + i * 16)) * 0.106, 0.12, 0.503 + math.cos(math.radians(-64 + i * 16)) * 0.106), (0.018, 0.012, 0.018), lace, detail=10)
sheet_points, sheet_faces = [], []
for j in range(2):
    for i in range(17):
        a = math.radians(-64 + i * 8)
        sheet_points.append((-0.64 + math.sin(a) * 0.108, -0.12 + j * 0.24, 0.503 + math.cos(a) * 0.107))
for i in range(16):
    sheet_faces.append([i, i + 1, i + 18, i + 17])
import shapes
outward(shapes._mesh(sheet_points, sheet_faces, lace))
# A patch that was sewn on in a hurry, a small pillow, and the spring.
slab((0.33, -0.296, 0.2), (0.13, 0.012, 0.105), 0.006, teal, (0, 8, 0))
for i in range(5):
    for z in (0.148, 0.252):
        rope([(0.28 + i * 0.025, -0.302, z - 0.01), (0.282 + i * 0.025, -0.302, z + 0.01)], [0.0028, 0.0028], lace, 6)
slab((-0.36, 0.03, 0.51), (0.27, 0.11, 0.25), 0.052, teal, (-22, 12, 14), rounds=5)
# It comes up through a tear, with the stuffing round it.
coil = [(0.17 + math.cos(i * 0.6) * (0.03 - i * 0.0002) + i * 0.0005, -0.1 + math.sin(i * 0.6) * (0.03 - i * 0.0002), 0.4 + i * 0.0026) for i in range(45)]
rope(coil, [0.0055] * len(coil), brass, 8, 1)
for k in range(9):
    a = math.tau * k / 9
    ball((0.17 + math.cos(a) * 0.041, -0.1 + math.sin(a) * 0.041, 0.4285), (0.02, 0.02, 0.013), lace, (0, 0, k * 40), 12)


finish()
