"""A carved wooden decoy duck that saw everything."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
flank = weathered("Flank", (0.52, 0.48, 0.4))
breast = weathered("Breast", (0.33, 0.18, 0.11))
head_green = weathered("Head", (0.09, 0.24, 0.17))
white = weathered("Collar", (0.82, 0.78, 0.68))
black = weathered("Rump", (0.12, 0.11, 0.11))
bill = weathered("Bill", (0.68, 0.52, 0.2))
wing = weathered("Wing", (0.36, 0.29, 0.22))
bar = weathered("Speculum", (0.15, 0.24, 0.42))
parts = []

# He lies along the shelf, carved from one block and looking over his shoulder.
body = loft([(0.158, 0.105, 0.006, 0.006), (0.13, 0.095, 0.034, 0.022), (0.08, 0.075, 0.058, 0.052), (0.01, 0.066, 0.069, 0.065), (-0.06, 0.068, 0.066, 0.067), (-0.115, 0.078, 0.049, 0.054), (-0.142, 0.09, 0.024, 0.029), (-0.149, 0.095, 0.004, 0.005)], flank, 44, 8, 2.2)
dye(body, breast, lambda x, y, z: -0.062 + 0.16 * (z - 0.07) + 0.0025 * math.sin(z * 180) - y)
dye(body, black, lambda x, y, z: y - 0.1 + 0.25 * (z - 0.08) + 0.0025 * math.sin(x * 220))
parts.append(body)
neck = loft([(-0.088, 0.1, 0.034, 0.036), (-0.103, 0.138, 0.0285, 0.031), (-0.106, 0.17, 0.0265, 0.0285), (-0.108, 0.196, 0.0285, 0.032), (-0.112, 0.222, 0.0285, 0.0325), (-0.115, 0.241, 0.0175, 0.02), (-0.116, 0.247, 0.002, 0.002)], head_green, 32, 6)
cheeks = [neck, ball((0, -0.128, 0.212), (0.026, 0.031, 0.0245))]
skull = fuse(cheeks, head_green, 1500, 0.0026, 3)
skull.data.materials.append(breast)
dye(skull, white, lambda x, y, z: 0.1485 + 0.0015 * math.sin(x * 260) - z - 0.12 * (y + 0.1))
dye(skull, breast, lambda x, y, z: 0.1385 - z - 0.12 * (y + 0.1))
beak = [loft([(-0.146, 0.211, 0.0145, 0.0125, ), (-0.166, 0.205, 0.0125, 0.0068), (-0.186, 0.201, 0.0148, 0.0042), (-0.2, 0.2, 0.0125, 0.0032), (-0.205, 0.2, 0.004, 0.0015)], bill, 22, 6)]
beak += [rope([(s * 0.0145, -0.156, 0.2045), (s * 0.0128, -0.17, 0.2005), (s * 0.0146, -0.188, 0.1985)], [0.0008] * 3, black, 5, 4) for s in (-1, 1)]
beak += [ball((s * 0.0062, -0.1625, 0.2108), (0.0014, 0.003, 0.001), black, detail=8) for s in (-1, 1)]
eyes = []
for s in (-1, 1):
    eyes.append(ball((s * 0.0226, -0.1335, 0.2215), (0.0045, 0.0078, 0.0078), gloss("Amber", (0.4, 0.2, 0.05)), detail=12))
    eyes.append(ball((s * 0.0262, -0.1342, 0.2215), (0.0026, 0.0048, 0.0048), gloss("Ink", INK), detail=8))
# Sleepy lids. He saw everything and will say nothing.
eyes += [ball((s * 0.0222, -0.1335, 0.226), (0.0062, 0.0092, 0.0052), head_green, (6, 0, 0), 14) for s in (-1, 1)]
turned(join([skull] + beak + eyes), (0, 0, 0), (0, 0, 0))
top = bpy.context.object
pivot(top, (0, -0.103, 0.15))
top.rotation_euler = (0, 0, math.radians(26))
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
parts.append(top)

# Wings: long carved feathers in rows, then a blue bar and dark tips.
for s in (-1, 1):
    for row, (count, start, long, high) in enumerate(((7, -0.055, 0.052, 0.101), (6, -0.028, 0.055, 0.092), (5, 0.0, 0.06, 0.083))):
        for i in range(count):
            y = start + i * 0.0185
            wide = 0.0655 * math.sqrt(max(0.05, 1 - ((y - 0.005) / 0.165) ** 2 - ((high - 0.068) / 0.078) ** 2))
            parts.append(ball((s * (wide + 0.0005), y + long * 0.3, high + 0.003 * i * 0.6), (0.003, long * 0.62, 0.0105), wing if (i + row) % 5 else flank, (8, s * -34, s * 7 - 0), 14))
    parts.append(ball((s * 0.0575, 0.062, 0.079), (0.0045, 0.017, 0.0065), bar, (6, s * -20, s * 16), 14))
    for i in range(4):
        parts.append(loft([(0.075, 0.103 - i * 0.004, 0.0045, 0.002), (0.11, 0.108 - i * 0.004, 0.0062, 0.0024), (0.146 - i * 0.006, 0.113 - i * 0.005, 0.0012, 0.001)], black, 10, 4))
        turned(parts[-1], (s * (0.012 + i * 0.0085), 0, 0), (0, 0, s * -3))
for i, x in enumerate((-0.005, 0.005)):
    parts.append(rope([(x, 0.128, 0.112), (x, 0.15, 0.125), (x, 0.153, 0.139), (x, 0.141, 0.143), (x, 0.136, 0.135)], [0.0052, 0.0045, 0.0038, 0.003, 0.0015], black, 8, 5))

# An evidence tag on a string.
string = matte("String", (0.72, 0.64, 0.48))
card = matte("Card", (0.76, 0.66, 0.46))
ink = matte("Ink", INK)
parts.append(ring((0, -0.0995, 0.134), 0.0325, 0.0012, string, (8, 0, 0), (1, 1.12, 1), 28))
bird = turned(join(parts), (0, 0, 0), (0, 0, -90))
bird.location = (0.02, 0.0, 0)
bpy.ops.object.transform_apply(location=True)
lathe([(0.0, 0.0), (0.05, 0.0), (0.05, 0.004), (0, 0.004)], black, (0.02, 0, 0), 20, 1, (0, 0, 0), (1.7, 0.7, 1))
rope([(-0.078, -0.036, 0.13), (-0.072, -0.0675, 0.112), (-0.064, -0.0735, 0.098)], [0.0008] * 3, string, 5, 4)
turned(join([board((0, 0, 0), [(-0.0235, -0.0125), (0.0235, -0.0125), (0.0235, 0.0125), (-0.0165, 0.0125), (-0.0235, 0.006)], 0.0012, card, 0.0003, rounds=1),
             letters((0, -0.0007, 0.0052), "WITNESS", 0.0068, ink), letters((0, -0.0007, -0.0052), "NO. 3", 0.0068, matte("Stamp", (0.6, 0.1, 0.08))),
             ring((-0.0185, -0.0005, 0.007), 0.0016, 0.0006, string, (90, 0, 0), around=10)]), (-0.05, -0.0755, 0.089), (-14, 12, 6))
# A big head for such a small witness.
finish(lambda p: grow(p, (-0.085, 0, 0.14), 0.32 * ease(0.135, 0.17, p.z) * ease(-0.02, -0.05, p.x)) if p.x < -0.02 else p)
