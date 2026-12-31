"""The owl that sleeps on the zipline: Body, Lids (asleep), Eyes (awake), WingL, WingR and Cap, for gameplay/line_owl.gd.

It faces -Y, and its toes hold a cable that runs along X through the origin.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
rng = random.Random(4)
brown = material("Owl", (0.5, 0.34, 0.22), 0.9)
dark = material("OwlDark", (0.33, 0.21, 0.15), 0.9)
cream = material("OwlCream", (0.93, 0.8, 0.6), 0.9)
beak = material("OwlBeak", (0.95, 0.62, 0.18), 0.45)
white = material("EyeWhite", (1, 1, 1), 0.15)
ink = material("Ink", (0.03, 0.025, 0.035), 0.3)
amber = material("Amber", (0.98, 0.68, 0.12), 0.2)
cap = material("CapBlue", (0.3, 0.42, 0.74), 0.9)
stripe = material("CapCream", (0.97, 0.92, 0.8), 0.9)


def scales(rows, mat, wide, deep, middle, start, step, spread, size):
    """Rows of small round feathers around the body, each a little crooked."""
    made = []
    for row in range(rows):
        z = start + row * step
        count = 5 + row % 2
        for i in range(count):
            a = (i - (count - 1) / 2) * spread
            k = math.sqrt(max(0.05, 1 - ((z - middle) / 0.165) ** 2))
            at = (math.sin(a) * wide * k, -math.cos(a) * deep * k, z)
            made.append(ball(at, (size, 0.009, size * 1.25), mat, (rng.uniform(-14, -4), rng.uniform(-9, 9), math.degrees(a)), 10))
    return made


body = melt([ball((0, 0, 0.17), (0.125, 0.11, 0.145)), ball((0, -0.012, 0.285), (0.122, 0.1, 0.09)),
             tube([(0, 0.07, 0.1), (0, 0.13, 0.0), (0, 0.15, -0.075)], [0.05, 0.045, 0.028])], brown, 0.008, 6, 0.4)
parts = [body]
parts.append(ball((0, -0.045, 0.155), (0.092, 0.075, 0.105), cream))
parts += scales(4, dark, 0.094, 0.121, 0.155, 0.085, 0.036, 0.3, 0.013)
for side in (1, -1):  # ear tufts, face, toes
    parts.append(tube([(side * 0.07, -0.03, 0.335), (side * 0.105, -0.035, 0.385), (side * 0.13, -0.02, 0.425)], [0.03, 0.02, 0.004], dark, 12))
    parts.append(ball((side * 0.05, -0.085, 0.278), (0.06, 0.028, 0.062), cream))
    parts.append(ring((side * 0.05, -0.094, 0.278), 0.056, 0.006, dark, (90, 0, 0)))
    for toe in (-0.022, 0.0, 0.022):
        x = side * 0.05 + toe
        parts.append(tube([(x, -0.002, 0.05), (x, -0.03, 0.02), (x, -0.026, -0.012), (x, -0.006, -0.026)], [0.011, 0.012, 0.01, 0.004], beak, 10))
parts.append(tube([(0, -0.1, 0.268), (0, -0.135, 0.25), (0, -0.128, 0.222)], [0.02, 0.015, 0.003], beak, 12))
for i in range(3):
    parts.append(ball(((i - 1) * 0.03, 0.155, -0.075), (0.02, 0.01, 0.045), dark, (18, 0, 0), 10))
join(parts, "Body")

lids, eyes = [], []
for side in (1, -1):
    lids.append(ball((side * 0.05, -0.105, 0.28), (0.04, 0.018, 0.038), brown))
    lids.append(tube([(side * 0.05 - 0.032, -0.119, 0.272), (side * 0.05, -0.127, 0.258), (side * 0.05 + 0.032, -0.119, 0.272)], [0.004, 0.005, 0.004], ink, 8))
    eyes.append(ball((side * 0.05, -0.1, 0.28), (0.046, 0.026, 0.046), amber))
    eyes.append(ball((side * 0.046, -0.12, 0.28), (0.022, 0.009, 0.022), ink))
    eyes.append(ball((side * 0.046 + 0.009, -0.129, 0.29), (0.006, 0.003, 0.006), white, detail=10))
join(lids, "Lids")
join(eyes, "Eyes")

for side, name in ((1, "WingL"), (-1, "WingR")):
    wing = [ball((side * 0.122, 0.012, 0.165), (0.024, 0.074, 0.1), brown, (0, side * 7, 0))]
    for row, (z, count, mat) in enumerate(((0.2, 3, dark), (0.16, 4, brown), (0.115, 4, dark), (0.075, 3, brown))):
        for i in range(count):
            y = 0.012 + (i - (count - 1) / 2) * 0.034
            wing.append(ball((side * (0.142 - row * 0.004), y + row * 0.006, z), (0.01, 0.021, 0.034), mat, (rng.uniform(-8, 8), side * 10, 0), 10))
    made = join(wing, name)
    pivot(made, (side * 0.105, 0.0, 0.23))

hat = tube([(0, -0.012, 0.345), (0.012, 0.0, 0.4), (0.055, 0.02, 0.44), (0.12, 0.035, 0.42), (0.15, 0.035, 0.36)], [0.088, 0.066, 0.045, 0.026, 0.012], cap, 20)
stripes(hat, stripe, 0.036, 0, (0, 0, -0.7))
join([hat, ring((0, -0.012, 0.345), 0.086, 0.016, stripe), ball((0.153, 0.035, 0.34), 0.026, stripe, detail=14)], "Cap")

export(OUT)
bpy.data.objects["Eyes"].hide_render = True
preview(PICTURE, (0, 0, 0.18), 1.5, 24, 0.25)
