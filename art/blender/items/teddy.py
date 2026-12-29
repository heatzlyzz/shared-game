"""An old mohair teddy bear with stitched joints, a bald patch and a mended ear."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
fur = plush("Mohair", (0.5, 0.35, 0.2))
hair = plush("Hair", (0.6, 0.42, 0.24))
pad = matte("Felt", (0.66, 0.54, 0.4))
thread = matte("Thread", (0.1, 0.07, 0.06))
ribbon = matte("Ribbon", (0.42, 0.13, 0.14))
patch = matte("Patch", (0.27, 0.35, 0.42))

# Sitting, with a long muzzle, a hump and long bent arms, the way they used to be made.
body = fuse([loft([(0.0, 0.028, 0.03, 0.03), (0.0, 0.06, 0.077, 0.068), (0.004, 0.115, 0.083, 0.072), (0.012, 0.17, 0.066, 0.058), (0.014, 0.21, 0.04, 0.04), (0.012, 0.225, 0.02, 0.02)], fur, 28),
             ball((0, 0.05, 0.175), (0.045, 0.035, 0.035))], fur, 1500, 0.0042, 5)
head = fuse([ball((0, 0.008, 0.292), (0.071, 0.066, 0.064)), ball((0, -0.012, 0.268), (0.06, 0.05, 0.043)),
             loft([(-0.03, 0.27, 0.042, 0.038), (-0.07, 0.262, 0.031, 0.027), (-0.094, 0.26, 0.0225, 0.0195), (-0.102, 0.26, 0.01, 0.01)], fur, 20)], fur, 1500, 0.0036, 4)
rope([(0, 0.012, 0.19), (0, 0.008, 0.25)], [0.044, 0.046], fur, 20)
parts = [body, head]
for s in (-1, 1):
    ear = lathe([(0, -0.009), (0.022, -0.008), (0.031, -0.002), (0.032, 0.004), (0.027, 0.006), (0.018, -0.0005), (0, -0.003)], fur, (s * 0.058, 0.006, 0.342), 20, 2, (90, s * 24, s * 12), (1, 1, 1))
    parts.append(ear)
    parts.append(fuse([rope([(s * 0.066, 0.008, 0.193), (s * 0.104, -0.012, 0.15), (s * 0.112, -0.06, 0.11), (s * 0.104, -0.088, 0.112)], [0.026, 0.026, 0.021, 0.022], fur, 16, 6)], fur, 620, 0.0036, 3))
    parts.append(fuse([rope([(s * 0.058, 0.01, 0.045), (s * 0.084, -0.045, 0.04), (s * 0.098, -0.092, 0.036)], [0.038, 0.035, 0.028], fur, 16, 6),
                       ball((s * 0.1, -0.1, 0.05), (0.029, 0.019, 0.044), None, (0, 0, s * 14))], fur, 760, 0.0036, 3))
    # Felt pads with a sewn edge.
    foot = Vector((s * 0.1045, -0.1125, 0.05))
    ball(foot + Vector((0, 0, 0)), (0.0215, 0.0085, 0.035), pad, (0, 0, s * 14), 18)
    for i in range(16):
        a = math.tau * i / 16
        out = Vector((math.cos(a) * 0.0205 * math.cos(math.radians(14)), math.cos(a) * 0.0205 * math.sin(math.radians(14)) * s - 0.0045, math.sin(a) * 0.0335))
        rope([foot + out * 0.9 + Vector((0, -0.0014, 0)), foot + out * 1.09 + Vector((0, 0.0012, 0))], [0.0008, 0.0008], thread, 5)
    ball((s * 0.103, -0.1005, 0.104), (0.0165, 0.0135, 0.0165), pad, detail=14)
    for toe in range(4):
        rope([(s * (0.092 + toe * 0.0082), -0.1115, 0.088), (s * (0.092 + toe * 0.0082), -0.1155, 0.081), (s * (0.092 + toe * 0.0082), -0.118, 0.074)], [0.0009] * 3, thread, 5, 2)
    # Glass eyes sit close to the muzzle.
    if s > 0:
        continue
    ball((s * 0.0285, -0.0535, 0.2965), (0.0115, 0.0075, 0.0115), gloss("Amber", (0.3, 0.14, 0.04)), detail=14)
    ball((s * 0.0285, -0.0578, 0.2965), (0.0078, 0.0042, 0.0078), gloss("Ink", INK), detail=10)
# The other eye went missing in 1962. A coat button does the job.
button = plastic("Button", (0.12, 0.32, 0.5))
B = turned(join([lathe([(0, 0), (0.0145, 0), (0.0155, 0.0015), (0.0155, 0.0038), (0.014, 0.0052), (0.0118, 0.0044), (0.0105, 0.0034), (0, 0.0034)], button, sides=28, steps=2, rotation=(90, 0, 0))]
                + [ball((x * 0.0034, -0.0034, z * 0.0034), (0.0015, 0.0006, 0.0015), thread, detail=8) for x in (-1, 1) for z in (-1, 1)]
                + [rope([(-0.0034, -0.0034, z * 0.0034), (0, -0.0052, 0), (0.0034, -0.0034, -z * 0.0034)], [0.0009] * 3, thread, 5, 3) for z in (-1, 1)]), (0.0295, -0.0568, 0.2965), (0, 0, 14))
for part in parts:
    tufts(part, int(700 + 13000 * sum(p.area for p in part.data.polygons)), 0.005, hair, 0.95, 0.0015,
          test=lambda x, y, z: not (x > 0.02 and y < -0.03 and 0.115 < z < 0.17) and not (y < -0.075 and 0.24 < z < 0.29))

# The nose is a block of close stitches.
for i in range(11):
    x = (i - 5) * 0.0025
    low = 0.0035 + abs(i - 5) * 0.0011
    rope([(x, -0.097 + abs(x) * 0.35, 0.2745), (x, -0.1045 + abs(x) * 0.35, 0.2675), (x, -0.1055 + abs(x) * 0.35, 0.257 + low)], [0.0015] * 3, thread, 6, 3)
rope([(0, -0.1055, 0.262), (0, -0.1045, 0.2515), (0, -0.1, 0.246)], [0.0011] * 3, thread, 6, 3)
for s in (-1, 1):
    rope([(0, -0.1005, 0.2465), (s * 0.009, -0.0955, 0.243), (s * 0.0175, -0.086, 0.246)], [0.0011] * 3, thread, 6, 4)

# A seam down the front, a square patch and a ribbon that lost its shine.
rope([(-0.004, -0.0735 + 1.9 * (z - 0.112) ** 2 * 3.2, z) for z in (0.07, 0.09, 0.112, 0.135, 0.155)], [0.0012] * 5, thread, 6, 3)
for i in range(9):
    z = 0.072 + i * 0.0098
    rope([(-0.01, -0.0728 + 6.1 * (z - 0.112) ** 2, z + 0.002), (0.002, -0.0738 + 6.1 * (z - 0.112) ** 2, z - 0.002)], [0.0009, 0.0009], thread, 5)
points, faces = [], []
for i in range(7):
    for j in range(7):
        x, z = 0.014 + i * 0.0068, 0.118 + j * 0.0068
        t = (x / 0.083) ** 2
        points.append((x, 0.006 - 0.0785 * math.sqrt(max(0.05, 1 - t)) + 0.0 + max(0, z - 0.13) * 0.33, z))
faces = [[i * 7 + j, (i + 1) * 7 + j, (i + 1) * 7 + j + 1, i * 7 + j + 1] for i in range(6) for j in range(6)]
import shapes
shapes._mesh(points, faces, patch)
for i in range(7):
    for a, b in ((points[i * 7], (0, -1)), (points[i * 7 + 6], (0, 1)), (points[i], (-1, 0)), (points[42 + i], (1, 0))):
        p, d = Vector(a), Vector((b[0], 0, b[1]))
        rope([p - d * 0.0035 + Vector((0, -0.0012, 0)), p + d * 0.003 + Vector((0, -0.0005, 0))], [0.0008, 0.0008], thread, 5)

lathe([(0.049, 0), (0.0515, 0.004), (0.051, 0.012), (0.0485, 0.016)], ribbon, (0, 0.006, 0.212), 32, 2, (8, 0, 0), (1, 0.98, 1))
B = Vector((0.004, -0.052, 0.2115))
for s in (-1, 1):
    # Each loop is a folded strip.
    for lift, tilt in ((0.004, 14), (-0.005, -10)):
        turned(loft([(0, 0, 0.0035, 0.0016), (-0.018, 0.003, 0.0085, 0.0016), (-0.034, 0.001, 0.0095, 0.0018), (-0.038, -0.003, 0.0085, 0.001)], ribbon, 12, 4), B + Vector((0, -0.002, lift * 0.6)), (0, s * tilt, s * 72))
    turned(cutout((0, 0, 0), [(-0.0045, 0), (0.0045, 0), (0.0075, -0.045), (0.0, -0.039), (-0.0075, -0.046)], 0.0012, ribbon), B + Vector((s * 0.003, -0.004, -0.002)), (14, s * -20, 0))
slab(B + Vector((0, -0.0055, 0)), (0.0125, 0.008, 0.0125), 0.003, ribbon, (6, 0, 0))
finish(lambda p: grow(p, (0, 0, 0.225), 0.2 * ease(0.215, 0.25, p.z)))
