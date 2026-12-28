"""A nervous cactus in a clay pot."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
clay_pot = rough("Pot", (0.88, 0.42, 0.22))
soil = rough("Soil", (0.3, 0.18, 0.11))
green = matte("Green", (0.2, 0.58, 0.27))
spine = matte("Spines", (1.0, 0.95, 0.75))
ink = matte("Ink", INK)
pink = matte("Blossom", (1.0, 0.3, 0.58))
pollen = matte("Pollen", (1, 0.8, 0.2))

lathe([(0, 0), (0.064, 0), (0.07, 0.006), (0.086, 0.1), (0.096, 0.1), (0.1, 0.106), (0.1, 0.13), (0.096, 0.136), (0.088, 0.136), (0.084, 0.116)], clay_pot, sides=28, steps=1)
ball((0, 0, 0.114), (0.085, 0.085, 0.016), soil, detail=16)
for i in range(7):
    a = i * 2.4
    ball((math.sin(a) * 0.066, -math.cos(a) * 0.066, 0.128), (0.012, 0.01, 0.009), rough("Pebble", (0.85, 0.8, 0.72)), (0, 0, i * 50), 6)

# Trunk and arms melt together at the elbows, and the ribs stay crisp.
trunk = lathe([(0, 0.108), (0.046, 0.109), (0.054, 0.16), (0.058, 0.25), (0.054, 0.33), (0.043, 0.375), (0.022, 0.401), (0, 0.408)], green, sides=80, steps=3, ridges=10, depth=0.1)
right = rope([(0.03, 0, 0.212), (0.085, 0, 0.216), (0.119, 0, 0.248), (0.123, 0, 0.32)], [0.026, 0.028, 0.03, 0.027], green, 42, 6, 7, 0.1)
left = rope([(-0.03, 0, 0.258), (-0.08, 0, 0.262), (-0.113, 0, 0.29), (-0.116, 0, 0.345)], [0.024, 0.026, 0.028, 0.025], green, 42, 6, 7, 0.1)
fuse([trunk, right, left], green, 1950, 0.0032, 1)


def thorn(at, out):
    tip = at + out * 0.017
    side = out.orthogonal().normalized() * 0.0019
    other = out.cross(side)
    points = [at + side, at - side * 0.5 + other * 0.87, at - side * 0.5 - other * 0.87, tip]
    mesh = bpy.data.meshes.new("thorn")
    mesh.from_pydata([tuple(p) for p in points], [], [(0, 1, 3), (1, 2, 3), (2, 0, 3)])
    mesh.materials.append(spine)
    bpy.context.collection.objects.link(bpy.data.objects.new("thorn", mesh))


for rib in range(10):
    a = math.tau * rib / 10
    out = Vector((math.sin(a), -math.cos(a), 0))
    for step in range(7):
        z = 0.16 + step * 0.032 + (rib % 2) * 0.014
        if out.y < -0.75 and 0.25 < z < 0.34:
            continue
        for lean in (-0.5, 0.5):
            thorn(out * 0.0605 + Vector((0, 0, z)), (out + Vector((-out.y, out.x, 0.4)) * lean).normalized())
for at, wide in ((Vector((0.122, 0, 0.29)), 0.03), (Vector((-0.115, 0, 0.32)), 0.028)):
    for i in range(14):
        a = math.tau * i / 7 + 0.2
        out = Vector((math.sin(a), -math.cos(a), 0.1)).normalized()
        thorn(at + out * wide + Vector((0, 0, 0.022 if i > 6 else -0.014)), out)

for s in (-1, 1):
    googly((s * 0.022, -0.053, 0.306), 0.021, s * 12)
    rope([(s * 0.014, -0.057, 0.327 + 0.006), (s * 0.03, -0.053, 0.327)], [0.003, 0.0022], ink, 6)
rope([(-0.017, -0.057, 0.268), (-0.0085, -0.061, 0.274), (0, -0.063, 0.268), (0.0085, -0.061, 0.274), (0.017, -0.057, 0.268)], [0.0026] * 5, ink, 6, 3)


def blossom(at, size):
    for i in range(6):
        a = math.tau * i / 6
        ball((at[0] + math.sin(a) * size * 0.55, at[1] - math.cos(a) * size * 0.55, at[2] + size * 0.35),
             (size * 0.38, size * 0.6, size * 0.13), pink, (-38, 0, math.degrees(a)), 8)
    ball((at[0], at[1], at[2] + size * 0.35), size * 0.3, pollen, detail=8)


blossom((0, 0, 0.404), 0.036)
blossom((0.123, 0, 0.342), 0.021)
finish()
