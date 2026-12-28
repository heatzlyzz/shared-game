"""Biscuit, a chubby long-bodied dog with floppy ears and a red collar."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
fur = material("Fur", (0.82, 0.52, 0.26), 0.9)
cream = material("Cream", (0.98, 0.91, 0.78), 0.9)
brown = material("Ears", (0.5, 0.29, 0.14), 0.9)
dark = material("Dark", (0.07, 0.05, 0.05), 0.15)
shine = material("Shine", (1, 1, 1), 0.2, emission=0.6)
pink = material("Tongue", (1, 0.46, 0.52), 0.4)
red = material("Collar", (0.85, 0.12, 0.17), 0.5)
gold = material("Tag", (0.98, 0.78, 0.25), 0.3, 0.8)

body = melt([ball((0, 0.13, 0.27), (0.13, 0.15, 0.125)), ball((0, 0, 0.255), (0.12, 0.2, 0.11)),
             ball((0, -0.13, 0.28), (0.125, 0.13, 0.13)), ball((0, -0.2, 0.35), (0.085, 0.085, 0.1))], fur, 0.007, 10, 0.8)
paint(body, cream, lambda x, y, z: (z < 0.215 and abs(x) < 0.09) or (y < -0.19 and abs(x) < 0.062 and z < 0.35))
pivot(join([body, ring((0, -0.215, 0.375), 0.082, 0.017, red, (28, 0, 0)), ball((0, -0.3, 0.325), (0.023, 0.009, 0.025), gold)], "Body"), (0, 0, 0))

head = melt([ball((0, -0.27, 0.47), (0.125, 0.115, 0.115)), ball((0.055, -0.33, 0.435), 0.062), ball((-0.055, -0.33, 0.435), 0.062),
             ball((0, -0.385, 0.435), (0.06, 0.075, 0.05))], fur, 0.006, 9, 0.8)
paint(head, cream, lambda x, y, z: (y < -0.345 and z < 0.475) or (abs(x) < 0.02 and y < -0.3 and z >= 0.47))
parts = [head, ball((0, -0.458, 0.462), (0.03, 0.022, 0.022), dark), ball((0.01, -0.476, 0.471), 0.005, shine),
         ball((0, -0.42, 0.388), (0.024, 0.04, 0.01), pink, (18, 0, 0))]
for s in (-1, 1):
    parts += [ball((s * 0.055, -0.358, 0.505), (0.023, 0.019, 0.027), dark), ball((s * 0.049, -0.376, 0.514), 0.007, shine),
              ball((s * 0.055, -0.35, 0.542), (0.019, 0.01, 0.009), cream, (0, s * -14, 0)),
              tube([(s * 0.085, -0.255, 0.555), (s * 0.145, -0.265, 0.5), (s * 0.152, -0.28, 0.395)], [0.02, 0.043, 0.036], brown),
              ball((s * 0.152, -0.281, 0.392), (0.036, 0.036, 0.03), brown)]
pivot(join(parts, "Head"), (0, -0.22, 0.42))

for s, side in ((1, "L"), (-1, "R")):
    for y, end in ((-0.14, "Front"), (0.16, "Back")):
        leg = melt([tube([(s * 0.075, y, 0.24), (s * 0.08, y, 0.13), (s * 0.08, y - 0.005, 0.04)], [0.055, 0.04, 0.037]),
                    ball((s * 0.08, y - 0.02, 0.033), (0.046, 0.058, 0.033))], fur, 0.008, 5, 0.5)
        paint(leg, cream, lambda x, yy, z: z < 0.075)
        pivot(join([leg], "Leg" + end + side), (s * 0.075, y, 0.2))
tail = join([tube([(0, 0.25, 0.32), (0, 0.32, 0.38), (0, 0.33, 0.48)], [0.036, 0.03, 0.018], fur), ball((0, 0.33, 0.481), 0.018, fur)])
paint(tail, cream, lambda x, y, z: z > 0.44)
pivot(join([tail], "Tail"), (0, 0.25, 0.32))

export(OUT)
preview(PICTURE, (0, -0.05, 0.3), 2.1, 38, 0.3)
