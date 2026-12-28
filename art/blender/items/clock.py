"""A wooden mantel clock, given to somebody for never being on time."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
walnut = wood("Walnut", (0.34, 0.18, 0.1))
dark = wood("Ebony", (0.13, 0.08, 0.06))
brass = metal()
ink = matte("Ink", (0.09, 0.08, 0.08))
C = 0.151

# The case is one sawn shape: a round top that sweeps down to both ends.
right = [(0.182, 0.034), (0.182, 0.05), (0.176, 0.058), (0.15, 0.064), (0.125, 0.082), (0.109, 0.11)]
top = arc(0, C, 0.108, 0.106, -12, 192, 34)
shape = [tuple(p) for p in curve_through(right[2:], 5)][:-1]
outline = right[:2] + shape + top + [(-x, z) for x, z in reversed(shape)] + [(-0.182, 0.05), (-0.182, 0.034)]
board((0, 0.004, 0), outline, 0.098, walnut, 0.004)
board((0, -0.047, 0), [(x * 0.955, 0.04 + (z - 0.034) * 0.93) for x, z in outline], 0.008, dark, 0.002)
slab((0, 0.002, 0.026), (0.372, 0.118, 0.018), 0.005, walnut, rounds=3)
slab((0, 0.002, 0.0135), (0.356, 0.108, 0.009), 0.003, dark)
for x in (-1, 1):
    for y in (-0.034, 0.038):
        lathe([(0, 0), (0.011, 0), (0.013, 0.003), (0.013, 0.008), (0.009, 0.0105)], brass, (x * 0.155, y, 0), 18, 2)
# A line of inlay along the foot.
slab((0, -0.0575, 0.026), (0.34, 0.0012, 0.0022), 0.0004, brass, rounds=1)

lathe([(0.099, 0.048), (0.0985, 0.056), (0.094, 0.0615), (0.088, 0.0625), (0.0835, 0.059), (0.0825, 0.054)], brass, (0, 0, C), 44, 3, (90, 0, 0))
ring((0, -0.0615, C), 0.0935, 0.0009, brass, (90, 0, 0), around=44, sides=5)
lathe([(0.0835, 0.0525), (0.055, 0.0525), (0.0, 0.0525)], glow("Face", (0.86, 0.81, 0.68), 0.04), (0, 0, C), 44, 1, (90, 0, 0))
F = -0.0531
for radius, wide in ((0.0785, 0.0005), (0.0745, 0.0005), (0.0535, 0.0004)):
    ring((0, F, C), radius, wide, ink, (90, 0, 0), around=48, sides=4)
for i in range(60):
    a = math.radians(6 * i)
    slab((math.sin(a) * 0.0765, F, C + math.cos(a) * 0.0765), (0.0016 if i % 5 == 0 else 0.0006, 0.0008, 0.004), 0.0001, ink, (0, 6 * i, 0), 1)
for i, word in enumerate(("XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI")):
    a = math.radians(30 * i)
    turned(letters((0, 0, 0), word, 0.0145, ink), (math.sin(a) * 0.0638, F, C + math.cos(a) * 0.0638), (0, 30 * i, 0))
letters((0, F, C + 0.031), "TARDY & SONS", 0.0052, ink)
letters((0, F, C + 0.0235), "MORE OR LESS", 0.0034, ink)
for x in (-0.026, 0.026):
    lathe([(0.0052, 0), (0.0048, 0.0018), (0.0028, 0.002), (0.0026, 0.0004), (0, 0.0004)], brass, (x, F + 0.0004, C - 0.019), 14, 1, (90, 0, 0))
    slab((x, F - 0.0006, C - 0.019), (0.0022, 0.0012, 0.0022), 0.0002, ink, rounds=1)
# Blued steel hands with a pierced spade.
blue = metal("Blued", (0.1, 0.13, 0.25))
for turn, long in ((-52, 0.04), (112, 0.066)):
    hand = [slab((0, 0, long * 0.33), (0.0022, 0.0011, long * 0.68), 0.0004, blue, rounds=1), ring((0, 0, long * 0.7), 0.0042, 0.0011, blue, (90, 0, 0), around=16, sides=5),
            cutout((0, 0, long * 0.78), [(-0.0036, 0), (0.0036, 0), (0.0008, long * 0.24), (-0.0008, long * 0.24)], 0.0011, blue)]
    turned(join(hand), (0, F - 0.0028 - (0.0012 if long > 0.05 else 0), C), (0, turn, 0))
lathe([(0.0042, 0), (0.0038, 0.003), (0, 0.0042)], brass, (0, F - 0.0028, C), 14, 2, (90, 0, 0))
lathe([(0.0825, 0.056), (0.06, 0.0605), (0.03, 0.063), (0, 0.0638)], glass("Dial", (0.9, 0.95, 1.0), 0.03), (0, 0, C), 40, 2, (90, 0, 0))

plate((0, -0.0525, 0.0435), (0.14, 0.0125), [("FOR 30 YEARS OF ARRIVING LATE", 0.0056, 0)], brass, ink)
# The back door, with its catch and hinge.
lathe([(0.082, 0), (0.08, 0.003), (0, 0.003)], dark, (0, 0.0525, C), 40, 1, (-90, 0, 0))
ball((0.066, 0.057, C), 0.005, brass, detail=10)
for z in (-0.012, 0.012):
    slab((-0.078, 0.0555, C + z), (0.018, 0.003, 0.012), 0.001, brass)
# A proud, slightly tipsy clock: the dial is big and the top leans.
finish(lambda p: Vector((p.x * (1 + 0.1 * ease(0.06, 0.15, p.z)) + max(0, p.z - 0.04) * 0.09, p.y, p.z)))
