"""Painted porcelain, once broken and mended with gold. The pattern is added in the game."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
porcelain = glaze("Porcelain", WHITE)
gold = metal()
stem = matte("Stem", (0.25, 0.55, 0.2))

outline = [(0.05, 0), (0.057, 0.012), (0.062, 0.03), (0.096, 0.085), (0.113, 0.145), (0.097, 0.2), (0.055, 0.238), (0.042, 0.262), (0.048, 0.285), (0.067, 0.3)]
lathe(outline, porcelain, sides=40, steps=3)
lathe([(0.066, 0.3), (0.058, 0.3), (0.04, 0.268), (0, 0.25)], glaze("Inside", WHITE), sides=28, steps=1)
ring((0, 0, 0.301), 0.0635, 0.0045, gold, around=32)
ring((0, 0, 0.007), 0.054, 0.006, gold, around=28)

# The mended crack follows the outside of the vase.
line = [tuple(p) for p in curve_through(outline, 6)]


def on_side(turn, height):
    radius = next(a[0] + (b[0] - a[0]) * (height - a[1]) / (b[1] - a[1]) for a, b in zip(line, line[1:]) if a[1] <= height <= b[1])
    return (math.sin(turn) * radius, -math.cos(turn) * radius, height)


crack = [on_side(t, 0.294 - i * 0.031) for i, t in enumerate((0.75, 0.6, 0.82, 0.58, 0.74, 0.5, 0.62))]
branches = [crack, [crack[2], on_side(1.0, 0.212), on_side(1.08, 0.18)], [crack[3], on_side(0.38, 0.188), on_side(0.33, 0.16)], [crack[4], on_side(0.92, 0.155)]]
for branch in branches:
    for i in range(len(branch) - 1):
        rope([branch[i], branch[i + 1]], [0.0036, 0.0032], gold, 6)

# One brave daisy and one that has given up.
rope([(0, 0, 0.25), (-0.015, 0, 0.33), (-0.02, -0.013, 0.385)], [0.004, 0.004, 0.0035], stem, 6, 4)
daisy((-0.02, -0.021, 0.386), 0.035, matte("White", (1, 0.98, 0.93)), (-15, 0, -10))
rope([(0.01, 0, 0.25), (0.035, -0.01, 0.33), (0.07, -0.02, 0.355), (0.09, -0.028, 0.328)], [0.004, 0.004, 0.0037, 0.0035], stem, 6, 4)
daisy((0.089, -0.034, 0.316), 0.028, matte("Pink", (1.0, 0.55, 0.65)), (48, 0, 20))
ball((-0.045, -0.008, 0.325), (0.036, 0.004, 0.013), stem, (0, 42, 0), 10)
finish()
