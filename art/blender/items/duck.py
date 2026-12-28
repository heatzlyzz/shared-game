"""A rubber duck in a burglar mask."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
yellow = plastic("Yellow", (1.0, 0.8, 0.05))
deep = plastic("Wing", (1.0, 0.7, 0.03))
orange = plastic("Bill", (1.0, 0.42, 0.04))
mouth = plastic("Mouth", (0.72, 0.16, 0.05))
black = matte("Mask", (0.07, 0.07, 0.1))

body = lathe([(0, 0), (0.065, 0), (0.092, 0.028), (0.102, 0.065), (0.09, 0.108), (0.05, 0.138), (0, 0.145)], yellow, (0, 0.012, 0), 28, 4, stretch=(1, 1.13, 1))
head = [ball((0, -0.03, 0.212), (0.078, 0.074, 0.076)), ball((0, -0.02, 0.145), (0.052, 0.05, 0.04))]
tail = rope([(0, 0.06, 0.08), (0, 0.108, 0.115), (0, 0.128, 0.162)], [0.06, 0.036, 0.008], yellow, 16)
tuft = rope([(0, -0.022, 0.275), (0, -0.01, 0.294), (0, 0.012, 0.296)], [0.014, 0.01, 0.004], yellow, 10)
fuse([body, tail, tuft] + head, yellow, 2000, 0.004, 9)

for s in (-1, 1):
    # Three feathers that sweep back and up from the shoulder.
    fuse([rope([(s * 0.086, -0.045, 0.088), (s * 0.098, 0.0, 0.094), (s * 0.092, 0.05, 0.106), (s * 0.079, 0.082, 0.121)], [0.013, 0.021, 0.016, 0.006], deep),
          rope([(s * 0.09, -0.035, 0.074), (s * 0.101, 0.01, 0.074), (s * 0.094, 0.055, 0.088), (s * 0.083, 0.08, 0.096)], [0.012, 0.02, 0.014, 0.006], deep),
          rope([(s * 0.092, -0.02, 0.06), (s * 0.099, 0.012, 0.057), (s * 0.094, 0.05, 0.068), (s * 0.09, 0.066, 0.078)], [0.011, 0.017, 0.012, 0.006], deep)], deep, 330, 0.0035, 3)

# The upper bill curls up at the tip. The lower one hangs open a little.
upper = [ball((0, -0.098, 0.2), (0.036, 0.024, 0.012)), ball((0, -0.118, 0.199), (0.029, 0.018, 0.008), None, (-12, 0, 0)), ball((0, -0.097, 0.207), (0.017, 0.02, 0.014))]
fuse(upper, orange, 320, 0.0025, 4)
ball((0, -0.102, 0.19), (0.024, 0.022, 0.006), mouth, detail=10)
ball((0, -0.099, 0.184), (0.026, 0.026, 0.007), orange, (10, 0, 0), 12)

band = [(math.cos(math.radians(a)), math.sin(math.radians(a))) for a in range(-1, 37, 6)]
lathe([(r * 0.081, h * 0.079) for r, h in band], black, (0, -0.03, 0.212), 32, 1, stretch=(1, 0.95, 1))
ball((0, 0.045, 0.232), 0.012, black, detail=8)
for s in (-1, 1):
    ball((s * 0.015, 0.053, 0.208), (0.009, 0.006, 0.026), black, (-14, s * -26, 0), 8)
    googly((s * 0.031, -0.0965, 0.234), 0.019, s * 22, 12)
finish()
