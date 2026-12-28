"""Painted porcelain, once broken and mended with gold and one sticking plaster. The pattern is shared/items/porcelain.png."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
porcelain = glaze("Porcelain", WHITE)
gold = metal()
stem = matte("Stem", (0.26, 0.4, 0.17))

outline = [(0.05, 0), (0.057, 0.012), (0.062, 0.03), (0.096, 0.085), (0.113, 0.145), (0.097, 0.2), (0.055, 0.238), (0.042, 0.262), (0.048, 0.285), (0.067, 0.3)]
lathe(outline, porcelain, sides=56, steps=5)
lathe([(0.066, 0.3), (0.058, 0.3), (0.04, 0.268), (0, 0.25)], glaze("Inside", WHITE), sides=28, steps=2)
ring((0, 0, 0.301), 0.0635, 0.0045, gold, around=40, sides=8)
ring((0, 0, 0.007), 0.054, 0.006, gold, around=36, sides=8)

# The mended crack follows the outside of the vase.
line = [tuple(p) for p in curve_through(outline, 8)]


def on_side(turn, height, lift=0.0):
    radius = lift + next(a[0] + (b[0] - a[0]) * (height - a[1]) / (b[1] - a[1]) for a, b in zip(line, line[1:]) if a[1] <= height <= b[1])
    return (math.sin(turn) * radius, -math.cos(turn) * radius, height)


def seam(corners, wide, end):
    """Gold that hugs the side between corners, a little fatter where it pooled."""
    spots, radii = [], []
    for (t0, z0), (t1, z1) in zip(corners, corners[1:]):
        for i in range(6):
            f = i / 6
            spots.append(on_side(t0 + (t1 - t0) * f, z0 + (z1 - z0) * f))
            radii.append(wide * (1.35 if i == 0 else 0.9 + 0.2 * (i % 2)))
    spots.append(on_side(*corners[-1]))
    radii.append(end)
    rope(spots, radii, gold, 8, 1)


main = [(t, 0.294 - i * 0.031) for i, t in enumerate((0.55, 0.4, 0.66, 0.42, 0.62, 0.38, 0.5))]
seam(main, 0.0032, 0.0012)
seam([main[1], (0.12, 0.235), (0.05, 0.215)], 0.0026, 0.0008)
seam([main[2], (0.95, 0.212), (1.06, 0.178), (1.25, 0.17)], 0.0026, 0.0008)
seam([main[3], (0.2, 0.192), (0.12, 0.165), (-0.05, 0.158)], 0.0026, 0.0008)
seam([main[4], (0.86, 0.15), (0.95, 0.125)], 0.0026, 0.0008)

# A sticking plaster, because gold is expensive.
skin = matte("Plaster", (0.93, 0.68, 0.5))
pad = matte("Pad", (0.98, 0.84, 0.7))
C, along = (-0.62, 0.178), 0.62
for mat, long, wide, lift in ((skin, 0.031, 0.0105, 0.0012), (pad, 0.0105, 0.0085, 0.0026)):
    points, faces = [], []
    N, K = 16, 6
    for i in range(N + 1):
        u = -1 + 2 * i / N
        full = (1 - max(0, abs(u) - 0.68) ** 2 / 0.1024) ** 0.5 if mat == skin and abs(u) > 0.68 else 1
        for j in range(K + 1):
            v = -1 + 2 * j / K
            a, b = u * long, v * wide * max(full, 0.05)
            x, z = a * math.cos(along) - b * math.sin(along), a * math.sin(along) + b * math.cos(along)
            points.append(on_side(C[0] + x / 0.108, C[1] + z, lift * (1 - 0.7 * abs(v) ** 4)))
    faces = [[i * (K + 1) + j, (i + 1) * (K + 1) + j, (i + 1) * (K + 1) + j + 1, i * (K + 1) + j + 1] for i in range(N) for j in range(K)]
    clay_strip = bpy.data.meshes.new("plaster")
    clay_strip.from_pydata(points, [], faces)
    clay_strip.materials.append(mat)
    clay_strip.polygons.foreach_set("use_smooth", [True] * len(faces))
    bpy.context.collection.objects.link(bpy.data.objects.new("plaster", clay_strip))
for i in range(6):
    s = -1 if i < 3 else 1
    a, b = s * (0.018 + 0.0035 * (i % 2)), (i % 3 - 1) * 0.0048
    x, z = a * math.cos(along) - b * math.sin(along), a * math.sin(along) + b * math.cos(along)
    ball(on_side(C[0] + x / 0.108, C[1] + z, 0.0013), 0.0009, matte("Holes", (0.6, 0.35, 0.25)), detail=6)

# One brave daisy and one that has given up.
rope([(0, 0, 0.25), (-0.015, 0, 0.33), (-0.02, -0.013, 0.385)], [0.004, 0.0036, 0.0035], stem, 8, 5)
daisy((-0.02, -0.021, 0.386), 0.035, matte("White", (1, 0.98, 0.93)), (-15, 0, -10), 13)
rope([(0.01, 0, 0.25), (0.035, -0.01, 0.33), (0.07, -0.02, 0.355), (0.09, -0.028, 0.328)], [0.004, 0.004, 0.0037, 0.0035], stem, 8, 5)
daisy((0.088, -0.034, 0.316), 0.028, matte("Pink", (0.82, 0.5, 0.55)), (48, 0, 20), 11)
for x, turn in ((-0.045, 42), (0.02, -62)):
    ball((x, -0.008, 0.325), (0.034, 0.004, 0.012), stem, (0, turn, 0), 14)
# A petal that did not make it.
ball((0.052, -0.0665, 0.228), (0.011, 0.0012, 0.0055), matte("Pink", (0.82, 0.5, 0.55)), (-38, 20, 38), 10)


def bend(p):
    if p.z > 0.31:
        p = grow(p, (0, 0, 0.31), 0.22 * ease(0.31, 0.35, p.z))
    pinch = 1 - 0.1 * ease(0.2, 0.26, p.z) * ease(0.31, 0.28, p.z) if 0.2 < p.z < 0.31 else 1
    return Vector((p.x * pinch, p.y * pinch, p.z))


finish(bend)
