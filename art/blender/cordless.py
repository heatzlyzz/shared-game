"""The chunky cordless phone of every house, and the cradle it stands in.

"Handset" has its origin where a fist closes around it, with the keys to the front. "Cradle" stands on the ground.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "items")]
import clay
from shapes import *

reset()
shell = plastic("Cherry", (0.84, 0.19, 0.2))
dark = plastic("Dark", (0.2, 0.17, 0.22))
key = plastic("Key", (0.97, 0.95, 0.9))
teal = plastic("Teal", (0.16, 0.55, 0.52))
red = plastic("Yellow", (0.97, 0.76, 0.2))
face = glow("Face", (0.62, 0.9, 0.5), 0.5)
ink = matte("Ink", (0.16, 0.13, 0.17))

# A brick that is wider at both ends, like phones used to be.
body = turned(loft([(-0.128, 0, 0.012, 0.01), (-0.122, 0, 0.036, 0.026), (-0.075, 0, 0.041, 0.029), (0.0, 0.003, 0.034, 0.023), (0.07, 0, 0.039, 0.027), (0.115, -0.002, 0.041, 0.029), (0.13, 0, 0.036, 0.024), (0.135, 0, 0.012, 0.008)], shell, sides=32, power=3.4), (0, 0, 0), (90, 0, 0))
parts = [body]
parts.append(slab((0, -0.027, 0.099), (0.05, 0.008, 0.022), 0.004, dark, rounds=2))
for i in range(4):
    parts.append(slab((0, -0.0312, 0.0925 + i * 0.0043), (0.034, 0.002, 0.0016), 0.0006, shell, rounds=1))
parts.append(slab((0, -0.0225, 0.06), (0.05, 0.01, 0.026), 0.004, dark, rounds=2))
parts.append(slab((0, -0.0275, 0.06), (0.041, 0.002, 0.018), 0.001, face, rounds=1))
parts.append(letters((0, -0.0292, 0.06), "3:07", 0.011, ink))
for row in range(4):
    for col in range(3):
        at = ((col - 1) * 0.0185, -0.0245 - 0.0012 * row, 0.03 - row * 0.0205)
        parts.append(slab(at, (0.0148, 0.01, 0.0142), 0.0036, key, rounds=2))
        parts.append(letters((at[0], at[1] - 0.0052, at[2]), "123456789*0#"[row * 3 + col], 0.0082, ink))
parts.append(slab((-0.0135, -0.0285, -0.058), (0.021, 0.01, 0.013), 0.0036, teal, rounds=2))
parts.append(slab((0.0135, -0.0285, -0.058), (0.021, 0.01, 0.013), 0.0036, red, rounds=2))
for i in range(3):
    parts.append(slab((0, -0.0282, -0.085 - i * 0.0055), (0.02, 0.003, 0.002), 0.0007, dark, rounds=1))
# A stubby antenna on one shoulder.
parts.append(tube([(0.026, 0.004, 0.118), (0.026, 0.004, 0.16), (0.0265, 0.004, 0.2)], [0.0085, 0.0068, 0.006], dark))
parts.append(ball((0.0265, 0.004, 0.203), 0.0092, dark))
handset = join(parts, "Handset")
clay.pivot(handset, (0, 0, 0))

foot = [turned(loft([(-0.07, 0, 0.05, 0.004), (-0.066, 0, 0.066, 0.02), (0.0, 0, 0.07, 0.024), (0.06, 0, 0.066, 0.02), (0.064, 0, 0.05, 0.004)], shell, sides=36, power=3.6), (0, 0, 0.022), (0, 0, 0))]
foot.append(slab((0, 0.012, 0.047), (0.1, 0.075, 0.022), 0.009, dark, rounds=3))
foot.append(slab((0.038, -0.05, 0.043), (0.016, 0.012, 0.006), 0.0025, red, rounds=2))
foot.append(slab((-0.022, -0.05, 0.043), (0.05, 0.012, 0.005), 0.002, teal, rounds=2))
cradle = join(foot, "Cradle")
clay.pivot(cradle, (0, 0, 0))

out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
handset.location = (0, 0.008, 0.168)
clay.preview(picture, (0, 0, 0.17), 0.75, 28, 0.12)
handset.location = (0, 0, 0)
clay.export(out)
