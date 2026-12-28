"""A goldfish in a blown glass bowl, next to a sign he did not ask for."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
import shapes

reset()
random.seed(9)
scales = glow("Scales", (0.78, 0.3, 0.07), 0.12)
back = glow("Fins", (0.6, 0.17, 0.04), 0.12)
belly = glow("Belly", (0.85, 0.58, 0.28), 0.1)
fin = glow("Webs", (0.85, 0.42, 0.16), 0.2)
weed = matte("Weed", (0.16, 0.34, 0.15))
stone = rough("Stone", (0.45, 0.43, 0.4))
ink = matte("Ink", INK)
plank = wood("Plank", (0.5, 0.37, 0.24))

bowl = [(0, 0.0), (0.066, 0.0), (0.072, 0.002), (0.074, 0.007), (0.094, 0.022), (0.124, 0.062), (0.134, 0.11), (0.127, 0.157), (0.106, 0.196), (0.089, 0.217), (0.0865, 0.229), (0.093, 0.243), (0.103, 0.253)]
lathe(bowl, glass("Bowl", (0.85, 0.95, 0.96), 0.05), sides=44, steps=3)
ring((0, 0, 0.2535), 0.1035, 0.0032, glass("Rim", (0.85, 0.95, 0.96), 0.5), around=44, sides=8)
lathe([(0, 0.008), (0.066, 0.008), (0.09, 0.0235), (0.12, 0.063), (0.13, 0.11), (0.1235, 0.156), (0.1125, 0.177), (0.1095, 0.1775), (0, 0.177)], glass("Water", (0.25, 0.42, 0.42), 0.14), sides=40, steps=1)

lathe([(0, 0.006), (0.066, 0.006), (0.093, 0.027), (0.08, 0.034), (0, 0.038)], rough("Sand", (0.55, 0.46, 0.33)), sides=26, steps=1)
gravel = [rough("Gravel %d" % i, c) for i, c in enumerate([(0.62, 0.57, 0.48), (0.42, 0.36, 0.3), (0.33, 0.42, 0.45), (0.7, 0.62, 0.45)])]
for i in range(120):
    a, r = i * 2.39996, 0.0079 * math.sqrt(i + 0.3)
    slab((math.sin(a) * r, -math.cos(a) * r, 0.0385 - max(0, r - 0.05) * 0.16), [random.uniform(0.007, 0.012) for _ in range(3)], 0.0025, random.choice(gravel), [random.uniform(0, 90) for _ in range(3)], 1)

# Ribbon weed in three clumps.
for cx, cy in ((0.062, 0.035), (-0.07, 0.03), (0.04, 0.062)):
    for k in range(6):
        a, tall, wave = random.uniform(0, math.tau), random.uniform(0.07, 0.125), random.uniform(0, 6)
        flat = Vector((math.cos(a), math.sin(a), 0))
        points, faces = [], []
        for i in range(10):
            t = i / 9
            mid = Vector((cx, cy, 0.034 + t * tall)) + Vector((-flat.y, flat.x, 0)) * math.sin(t * 5 + wave) * 0.009 * t + flat * t * 0.012 * math.cos(k)
            w = 0.0034 * (1 - t ** 3) + 0.0003
            points += [tuple(mid - flat * w), tuple(mid + flat * w)]
        points += points[:]
        for i in range(9):
            n = i * 2
            faces += [[n, n + 1, n + 3, n + 2], [n + 22, n + 23, n + 21, n + 20]]
        shapes._mesh(points, faces, weed, crisp=180)

# A ruined stone arch.
for x, z, turn in [(-0.074, 0.042, 0), (-0.073, 0.056, 3), (-0.0735, 0.07, -2), (-0.069, 0.084, 22), (-0.057, 0.0945, 55), (-0.041, 0.097, 88), (-0.0265, 0.09, 122), (-0.018, 0.077, 160), (-0.017, 0.062, 178), (-0.0165, 0.047, 180)]:
    slab((x, 0.052, z), (0.0165, 0.02, 0.0148), 0.0022, stone, (random.uniform(-4, 4), turn, random.uniform(-6, 6)), 1)

# The goldfish: deep body, veil tail and rows of scales. Built facing -Y, then turned to the side.
F = Vector((0.004, -0.026, 0.112))
fish = [loft([(0.052, 0.003, 0.0045, 0.0085), (0.036, 0.0015, 0.0085, 0.0125), (0.014, 0.0, 0.0165, 0.0235), (-0.008, 0.0, 0.0205, 0.0285), (-0.028, -0.001, 0.0185, 0.0245), (-0.044, -0.003, 0.0125, 0.0165), (-0.053, -0.004, 0.0065, 0.0085), (-0.056, -0.004, 0.0015, 0.002)], scales, 36, 6)]
paint(fish[0], back, lambda x, y, z: z > 0.0125 - 0.12 * abs(y))
paint(fish[0], belly, lambda x, y, z: z < -0.0125 + 0.1 * abs(y))
for s in (-1, 1):
    for row in range(6):
        for i in range(9):
            y, u = -0.022 + i * 0.0072 + (row % 2) * 0.0036, -0.62 + row * 0.24
            t = (y + 0.056) / 0.108
            w, h = 0.0208 * math.sin(math.pi * t ** 0.8) ** 0.8 if t < 1 else 0, 0.0285 * max(0.3, math.sin(math.pi * min(1, t ** 0.85)))
            if w > 0.006:
                at = Vector((s * w * math.sqrt(1 - u * u), y, u * h))
                fish.append(ring(at, 0.0041, 0.0005, back, (0, 90 - s * math.degrees(math.asin(u)) * 0.8, 0), (1, 1, 1), 9, 3))
    # Gill cover and eye.
    fish.append(rope([(s * 0.0135, -0.0335, 0.0125), (s * 0.0192, -0.026, 0.002), (s * 0.0145, -0.031, -0.0125)], [0.0008, 0.0014, 0.0008], back, 6, 4))
    fish.append(ball((s * 0.0128, -0.0415, 0.0035), (0.0045, 0.0078, 0.0078), glow("Eye", (0.85, 0.72, 0.4), 0.1), detail=12))
    fish.append(ball((s * 0.0158, -0.0422, 0.0035), (0.0028, 0.0052, 0.0052), gloss("Ink", INK), detail=10))


def web(root, tips, mat=fin, wide=0.0006):
    """A fin: a thin skin between fanned out rays, from the roots to the tips."""
    parts, points, faces = [], [], []
    for a, tip in zip(root, tips):
        a, tip = Vector(a), Vector(tip)
        mid = (a + tip) / 2
        points += [tuple(a), tuple(mid), tuple(tip)]
        parts.append(rope([a, mid, tip], [wide * 1.6, wide * 1.2, wide * 0.4], back, 4, 1))
    n = len(points)
    points += points[:]
    for i in range(len(root) - 1):
        k = i * 3
        faces += [[k, k + 1, k + 4, k + 3], [k + 1, k + 2, k + 5, k + 4], [n + k + 3, n + k + 4, n + k + 1, n + k], [n + k + 4, n + k + 5, n + k + 2, n + k + 1]]
    parts.append(shapes._mesh(points, faces, mat, crisp=180))
    return parts


for s in (-1, 1):
    fish += web([(0, 0.05, 0.004 + 0.001 * i) for i in range(7)], [(s * (0.004 + 0.0025 * i), 0.083 + 0.007 * math.sin(i * 0.9), 0.034 - i * 0.0095) for i in range(7)])
    fish += web([(s * 0.0165, -0.02, -0.0095)] * 5, [(s * (0.031 + 0.002 * i), -0.003 + i * 0.0025, -0.0055 - i * 0.0058) for i in range(5)])
    fish += web([(s * 0.006, 0.0, -0.0265)] * 4, [(s * 0.011, 0.012 + i * 0.005, -0.043 + i * 0.0035) for i in range(4)])
fish += web([(0, -0.012 + i * 0.0062, 0.0275 - i * 0.0018) for i in range(8)], [(0, 0.002 + i * 0.0072, 0.05 - i * 0.0033) for i in range(8)])
fish.append(ring((0, -0.056, -0.0035), 0.0034, 0.0013, belly, (78, 0, 0), around=12, sides=5))
turned(join(fish), F, (0, -6, 62))
for i, (x, z) in enumerate(((0.052, 0.128), (0.055, 0.143), (0.0525, 0.156), (0.056, 0.1665))):
    ball((x, -0.054, z), 0.0022 + 0.0006 * i, glass("Bubbles", (0.9, 1.0, 1.0), 0.35), detail=8)

# A sign stuck in the gravel.
rope([(0.05, -0.066, 0.03), (0.051, -0.064, 0.079)], [0.0018, 0.0018], plank, 6)
turned(join([board((0, 0, 0), [(-0.024, -0.0095), (0.0235, -0.0105), (0.025, 0.0), (0.024, 0.0095), (-0.0235, 0.0105)], 0.003, plank, 0.0006, rounds=1),
             letters((0, -0.0017, 0), "NO FISHING", 0.0068, ink)]), (0.0505, -0.0675, 0.068), (4, 6, 18))


def bend(p):
    """The fish is far too big for his flat."""
    near = ease(0.1, 0.075, (p.x ** 2 + (p.y + 0.02) ** 2) ** 0.5) if math.hypot(p.x, p.y + 0.02) > 0.075 else 1
    return grow(p, (-0.004, -0.02, 0.115), 0.22 * near * ease(0.066, 0.082, p.z) * (1 if p.z < 0.17 else 0))


finish(bend)
