"""A small, proud upright piano in teal, with a smile full of keys. Takes two to carry."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
teal = wood("Teal", (0.13, 0.5, 0.52))
dark = wood("Dark teal", (0.07, 0.3, 0.34))
oak = wood("Oak", (0.72, 0.43, 0.2))
brass = metal()
ivory = gloss("Ivory", (0.97, 0.94, 0.86))
black = gloss("Black", (0.05, 0.05, 0.06))
red = plush("Red", (0.8, 0.17, 0.18))
paper = matte("Paper", (0.96, 0.92, 0.8))
ink = matte("Ink", INK)
rubber = matte("Rubber", (0.1, 0.09, 0.1))

# The case leans back a little and has a scrolled top.
slab((0, 0.11, 0.55), (1.1, 0.27, 0.92), 0.03, teal, rounds=3)
slab((0, 0.09, 1.025), (1.2, 0.34, 0.055), 0.024, oak, rounds=3)
crown = [(-0.4, 0), (0.4, 0)] + arc(0.3, 0, 0.1, 0.05, 0, 90, 5)[1:] + arc(0, 0.045, 0.16, 0.035, 0, 180, 10) + arc(-0.3, 0, 0.1, 0.05, 90, 180, 5)[:-1]
board((0, 0.08, 1.05), [(-0.36, 0), (0.36, 0), (0.3, 0.012), (0.16, 0.014), (0.08, 0.028), (0, 0.032), (-0.08, 0.028), (-0.16, 0.014), (-0.3, 0.012)], 0.05, oak, 0.004)
slab((0, 0.0, 0.1), (1.16, 0.46, 0.07), 0.025, dark, rounds=3)
# Panels in the front: three above, one below, each with a brass line.
for x, w in ((-0.36, 0.26), (0, 0.38), (0.36, 0.26)):
    slab((x, -0.026, 0.85), (w, 0.02, 0.2), 0.012, dark)
    for z in (0.765, 0.935):
        rope([(x - w / 2 + 0.03, -0.037, z), (x + w / 2 - 0.03, -0.037, z)], [0.004, 0.004], brass, 8)
slab((0, -0.026, 0.34), (0.94, 0.02, 0.32), 0.014, dark)
for x in (-0.3, 0.3):
    daisy((x, -0.04, 0.34), 0.075, oak, (0, 0, 0), 8)
    ball((x, -0.047, 0.34), (0.02, 0.012, 0.02), brass, detail=14)
# Sides with cheeks, front legs and the shelf for the keys.
for s in (-1, 1):
    slab((s * 0.55, -0.12, 0.655), (0.07, 0.25, 0.16), 0.03, teal, rounds=3)
    lathe([(0, 0.13), (0.03, 0.13), (0.036, 0.16), (0.022, 0.2), (0.034, 0.32), (0.042, 0.44), (0.026, 0.52), (0.036, 0.57), (0, 0.575)], oak, (s * 0.55, -0.19, 0), 22)
    ring((s * 0.55, -0.19, 0.21), 0.027, 0.007, brass)
slab((0, -0.12, 0.6), (1.06, 0.25, 0.045), 0.014, teal, rounds=2)
slab((0, -0.004, 0.67), (1.03, 0.012, 0.024), 0.004, red)
# Big keys. One is missing, and one never came back up.
count = 19
step = 1.02 / count
for i in range(count):
    x = -0.51 + step * (i + 0.5)
    if i == 13:
        slab((x, -0.12, 0.627), (step * 0.9, 0.2, 0.01), 0.002, rubber)
        continue
    slab((x, -0.13, 0.64 if i != 5 else 0.631), (step - 0.004, 0.215, 0.026), 0.006, ivory, (0, 0, 0) if i != 5 else (4, 0, 0))
    if i % 7 in (0, 1, 3, 4, 5) and i < count - 1 and i not in (12, 13):
        slab((x + step / 2, -0.085, 0.665), (step * 0.52, 0.12, 0.03), 0.007, black)
# Sheet music with a tune nobody finished.
slab((0, -0.05, 0.75), (0.4, 0.045, 0.014), 0.005, oak)
for s in (-1, 1):
    slab((s * 0.085, -0.055, 0.858), (0.165, 0.006, 0.205), 0.002, paper, (-9, 0, s * 4))
    for i in range(4):
        slab((s * 0.085, -0.0625 + i * 0.006, 0.8 + i * 0.038), (0.13, 0.003, 0.003), 0.0008, ink, (-9, 0, s * 4), rounds=1)
        ball((s * 0.085 + 0.045 * math.sin(i * 2.4 + s), -0.066 + i * 0.006, 0.807 + i * 0.038), (0.009, 0.004, 0.007), ink, detail=8)
# Candle arms, pedals and four wheels that all want to go somewhere else.
for s in (-1, 1):
    rope([(s * 0.53, -0.03, 0.83), (s * 0.535, -0.09, 0.81), (s * 0.535, -0.13, 0.84)], [0.008, 0.007, 0.007], brass, 10)
    lathe([(0, 0), (0.012, 0), (0.034, 0.012), (0.03, 0.016), (0.014, 0.01), (0, 0.01)], brass, (s * 0.535, -0.13, 0.84), 22, 2)
    lathe([(0, 0.008), (0.014, 0.008), (0.0145, 0.075), (0.008, 0.08), (0, 0.079)], paper, (s * 0.535, -0.13, 0.84), 16, 1)
for x in (-0.07, 0.07):
    rope([(x, -0.02, 0.15), (x, -0.12, 0.145), (x, -0.2, 0.152)], [0.01, 0.014, 0.022], brass, 12)
for i, (x, y) in enumerate(((-0.5, -0.17), (0.5, -0.17), (-0.5, 0.17), (0.5, 0.17))):
    turn = (20, -35, 60, 5)[i]
    turned(lathe([(0, -0.014), (0.024, -0.014), (0.032, -0.008), (0.032, 0.008), (0.024, 0.014), (0, 0.014)], rubber, sides=22, steps=1, rotation=(0, 90, 0)), (x, y, 0.032), (0, 0, turn))
    lathe([(0, 0), (0.018, 0), (0.026, 0.02), (0, 0.022)], brass, (x, y, 0.05), 16, 1)


finish()
