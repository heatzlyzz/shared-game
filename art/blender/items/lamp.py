"""A glowing bedside lamp with a pleated shade, a fringe and a resident moth."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
brass = metal()
jade = glaze("Jade", (0.1, 0.24, 0.21))
cream = glaze("Cream", (0.66, 0.6, 0.46))
trim = plush("Trim", (0.46, 0.2, 0.14))
shade = glow("Shade", (1.0, 0.9, 0.7), 0.85)

lathe([(0, 0), (0.092, 0), (0.098, 0.004), (0.098, 0.01), (0.09, 0.015), (0.086, 0.015), (0.08, 0.021), (0.06, 0.026), (0.05, 0.036)], brass, sides=36, steps=2)
lathe([(0.042, 0.03), (0.076, 0.06), (0.09, 0.1), (0.072, 0.148), (0.035, 0.176), (0.03, 0.192), (0.04, 0.206), (0.02, 0.224)], jade, sides=70, steps=5, ridges=10, depth=0.045)


def on_body(angle, z, lift=0.0):
    z0 = max(0.06, min(0.176, z))
    spots = [(0.076, 0.06), (0.09, 0.1), (0.072, 0.148), (0.035, 0.176)]
    r = next(a[0] + (b[0] - a[0]) * (z0 - a[1]) / (b[1] - a[1]) for a, b in zip(spots, spots[1:]) if a[1] <= z0 <= b[1])
    r = r * (1 + 0.045 * math.cos(angle * 10)) + lift
    return (math.sin(angle) * r, -math.cos(angle) * r, z)


# Cream glaze that ran down from the neck before the potter could stop it.
drips = [lathe([(0.028, 0.158), (0.069, 0.156), (0.0705, 0.1535), (0.056, 0.169), (0.041, 0.179), (0.028, 0.184)], cream, sides=40, steps=2)]
for i, low in enumerate((0.125, 0.142, 0.108, 0.137, 0.12, 0.145, 0.115, 0.134, 0.104, 0.139)):
    a = math.tau * (i + 0.5) / 10
    drips.append(rope([on_body(a, 0.164, 0.0), on_body(a, (0.16 + low) / 2, 0.001), on_body(a, low, 0.001)], [0.013, 0.0068, 0.0082], cream, 10, 4))
fuse(drips, cream, 800, 0.0024, 3)

ring((0, 0, 0.18), 0.037, 0.0055, brass, around=24, sides=8)
ring((0, 0, 0.19), 0.033, 0.0035, brass, around=24, sides=8)
rope([(0, 0, 0.21), (0, 0, 0.42)], [0.011, 0.008], brass, 8)
# The shade is one thin pleated sheet that glows, bright near the bulb.
lathe([(0.129, 0.246), (0.118, 0.285), (0.1, 0.335), (0.087, 0.38), (0.078, 0.42)], shade, sides=96, steps=2, ridges=0, depth=0.0, crisp=80)
ball((0, 0, 0.31), (0.028, 0.028, 0.036), glow("Bulb", (1.0, 0.92, 0.7), 2.5), detail=10)
ring((0, 0, 0.247), 0.1285, 0.0055, trim, around=48, sides=8)
ring((0, 0, 0.42), 0.0785, 0.005, trim, around=36, sides=8)
for i in range(26):
    a = math.tau * i / 26
    x, y = math.sin(a) * 0.1285, -math.cos(a) * 0.1285
    ball((x, y, 0.24), 0.005, trim, detail=8)
    lathe([(0, 0.0), (0.0062, 0.0), (0.0058, 0.008), (0.003, 0.014), (0, 0.016)], trim, (x, y, 0.2205), 7, 2)
for turn in (0, 60, 120):
    a = math.radians(turn)
    rope([(math.cos(a) * 0.077, math.sin(a) * 0.077, 0.42), (-math.cos(a) * 0.077, -math.sin(a) * 0.077, 0.42)], [0.002, 0.002], brass, 5)
lathe([(0.004, 0.418), (0.013, 0.427), (0.007, 0.431), (0.012, 0.438), (0.007, 0.446), (0, 0.45)], brass, sides=14, steps=3)
for i in range(9):
    ball((0.05, -0.068, 0.25 - i * 0.0085), 0.0036, brass, detail=6)
lathe([(0, 0), (0.007, 0.002), (0.0085, 0.008), (0.004, 0.017), (0, 0.019)], brass, (0.05, -0.068, 0.157), 10, 2)

# A moth that has moved in.
wing = matte("Moth", (0.5, 0.42, 0.33))
M = Vector((-0.036, -0.0985, 0.352))
for s in (-1, 1):
    cutout(M + Vector((0, -0.002, 0)), [(0, 0.006), (s * 0.02, 0.012), (s * 0.017, 0.002), (s * 0.013, -0.005), (0, -0.006)], 0.0007, wing, (-20, 0, s * 9))
    cutout(M + Vector((0, -0.0012, -0.002)), [(0, 0.002), (s * 0.013, -0.001), (s * 0.009, -0.012), (0, -0.006)], 0.0007, wing, (-20, 0, s * 9))
    ball(M + Vector((s * 0.012, -0.0045, 0.005)), (0.0018, 0.0007, 0.0018), matte("Moth spots", (0.2, 0.13, 0.1)), (-20, 0, 0), 8)
    rope([M + Vector((s * 0.001, -0.003, 0.009)), M + Vector((s * 0.006, -0.005, 0.016))], [0.0004, 0.0003], wing, 5)
rope([M + Vector((0, -0.0035, 0.01)), M + Vector((0, -0.003, 0.0)), M + Vector((0, -0.001, -0.012))], [0.0024, 0.0022, 0.0007], wing, 8, 3)


def bend(p):
    p.x += max(0, p.z - 0.22) * 0.13
    wide = 1 + 0.1 * math.sin(math.pi * ease(0.03, 0.2, p.z))
    return Vector((p.x * wide, p.y * wide, p.z)) if p.z < 0.2 else p


finish(bend)
