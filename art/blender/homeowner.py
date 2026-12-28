"""The sleepy homeowner: striped pajamas, nightcap, slippers and a flashlight."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
blue = material("Pajamas", (0.42, 0.6, 0.9), 0.9)
white = material("Stripes", (0.95, 0.95, 1.0), 0.9)
skin = material("Skin", (0.96, 0.75, 0.62), 0.55)
blush = material("Nose", (0.95, 0.58, 0.5), 0.5)
hair = material("Moustache", (0.78, 0.75, 0.72), 0.8)
eye = material("Eye", (1, 1, 1), 0.2)
dark = material("Dark", (0.06, 0.05, 0.06), 0.2)
pink = material("Slippers", (0.92, 0.45, 0.62), 0.95)
gold = material("Buttons", (0.96, 0.78, 0.3), 0.35)
red = material("Flashlight", (0.85, 0.18, 0.16), 0.35)
glass = material("Glass", (1, 0.92, 0.65), 0.2, emission=4.0)
BAND = 0.055

# pear-shaped pajama top with a round belly
top = melt([ball((0, 0, 0.8), (0.27, 0.25, 0.24)), ball((0, -0.05, 0.84), (0.24, 0.24, 0.2)),
            ball((0, 0, 1.05), (0.21, 0.17, 0.2)), ball((0.17, 0, 1.13), 0.09), ball((-0.17, 0, 1.13), 0.09)], blue, 0.012, 10, 0.5)
stripes(top, white, BAND)
body = [top, ring((0, -0.005, 1.22), 0.085, 0.032, white)]
body += [ball((0, -y, z), 0.019, gold) for y, z in ((0.292, 0.8), (0.285, 0.9), (0.215, 1.02))]

# head: chubby cheeks, big nose, sleepy eyes, bushy moustache
body.append(melt([ball((0, 0, 1.4), (0.185, 0.175, 0.195)), ball((0.08, -0.07, 1.34), 0.1), ball((-0.08, -0.07, 1.34), 0.1),
                  ball((0, -0.05, 1.27), (0.1, 0.09, 0.07)), ball((0.185, 0.01, 1.39), (0.03, 0.045, 0.06)),
                  ball((-0.185, 0.01, 1.39), (0.03, 0.045, 0.06))], skin, 0.01, 6, 0.4))
body.append(ball((0, -0.205, 1.375), (0.052, 0.055, 0.047), blush))
for s in (-1, 1):
    body += [ball((s * 0.072, -0.148, 1.44), (0.044, 0.04, 0.046), eye), ball((s * 0.068, -0.182, 1.432), 0.02, dark),
             ball((s * 0.072, -0.146, 1.463), (0.05, 0.05, 0.036), skin, (18, 0, s * -8)),
             tube([(s * 0.005, -0.205, 1.335), (s * 0.07, -0.205, 1.325), (s * 0.135, -0.165, 1.35)], [0.026, 0.034, 0.008], hair),
             tube([(s * 0.03, -0.17, 1.512), (s * 0.075, -0.17, 1.528), (s * 0.12, -0.145, 1.51)], [0.01, 0.015, 0.007], hair)]

# floppy nightcap
cap = tube([(0, 0.02, 1.5), (0.01, 0.03, 1.62), (0.07, 0.04, 1.74), (0.19, 0.05, 1.73), (0.27, 0.05, 1.61)],
           [0.178, 0.155, 0.1, 0.06, 0.025], blue, 28)
stripes(cap, white, 0.06, slant=(0.9, 0, 0))
body += [cap, ring((0, 0.015, 1.52), 0.168, 0.036, white, (4, 0, 0)), ball((0.275, 0.05, 1.575), 0.05, white)]
pivot(join(body, "Body"), (0, 0, 0))

for s, name in ((1, "LegL"), (-1, "LegR")):
    leg = tube([(s * 0.115, 0, 0.72), (s * 0.12, 0, 0.4), (s * 0.12, 0, 0.1)], [0.115, 0.1, 0.108], blue)
    stripes(leg, white, BAND)
    shoe = melt([ball((s * 0.12, -0.05, 0.05), (0.085, 0.14, 0.055)), ball((s * 0.12, -0.13, 0.06), (0.08, 0.07, 0.06))], pink, 0.01, 5, 0.5)
    ears = [ball((s * 0.12 + e * 0.035, -0.12, 0.145), (0.018, 0.014, 0.05), pink, (0, e * 14, 0)) for e in (-1, 1)]
    face = [ball((s * 0.12 + e * 0.03, -0.192, 0.078), 0.009, dark) for e in (-1, 1)] + [ball((s * 0.12, -0.203, 0.058), 0.011, white)]
    pivot(join([leg, shoe] + ears + face, name), (s * 0.115, 0, 0.62))

# free arm hangs, the other holds the flashlight out in front
free = tube([(0.19, 0, 1.13), (0.27, 0, 0.98), (0.3, -0.03, 0.8)], [0.075, 0.066, 0.075], blue)
stripes(free, white, BAND)
hand = melt([ball((0.303, -0.04, 0.745), (0.045, 0.05, 0.055)), ball((0.27, -0.075, 0.755), (0.018, 0.022, 0.032))], skin, 0.008, 4, 0.6)
pivot(join([free, hand], "ArmL"), (0.2, 0, 1.12))
hold = tube([(-0.19, 0, 1.13), (-0.27, -0.08, 1.02), (-0.25, -0.3, 1.04)], [0.075, 0.066, 0.072], blue)
stripes(hold, white, BAND, axis=1)
grip = melt([ball((-0.25, -0.36, 1.04), (0.05, 0.055, 0.052)), ball((-0.25, -0.375, 1.075), (0.022, 0.04, 0.02))], skin, 0.008, 4, 0.6)
torch = [tube([(-0.25, -0.3, 1.045), (-0.25, -0.46, 1.045)], [0.027, 0.027], red),
         tube([(-0.25, -0.45, 1.045), (-0.25, -0.5, 1.045)], [0.03, 0.05], red), ball((-0.25, -0.5, 1.045), (0.043, 0.014, 0.043), glass)]
pivot(join([hold, grip] + torch, "ArmR"), (-0.2, 0, 1.12))

export(OUT)
preview(PICTURE, (0, 0, 0.92), 4.6, 28, 0.35)
