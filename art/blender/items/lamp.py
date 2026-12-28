"""A glowing bedside lamp with a pleated shade and a fringe."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
brass = metal()
jade = glaze("Jade", (0.05, 0.5, 0.45))
trim = plush("Trim", (0.8, 0.32, 0.18))
shade = glow("Shade", (1.0, 0.9, 0.7), 0.85)

lathe([(0, 0), (0.092, 0), (0.098, 0.008), (0.09, 0.018), (0.06, 0.026), (0.05, 0.034)], brass, sides=28, steps=2)
lathe([(0.042, 0.03), (0.076, 0.06), (0.09, 0.1), (0.072, 0.148), (0.035, 0.176), (0.03, 0.192), (0.04, 0.206), (0.02, 0.224)], jade, sides=50, steps=2, ridges=10, depth=0.045)
ring((0, 0, 0.178), 0.037, 0.0065, brass, around=20)
rope([(0, 0, 0.21), (0, 0, 0.42)], [0.011, 0.008], brass, 8)
# The shade is one thin pleated sheet that glows, bright near the bulb.
lathe([(0.129, 0.246), (0.118, 0.285), (0.1, 0.335), (0.087, 0.38), (0.078, 0.42)], shade, sides=96, steps=1, ridges=24, depth=0.03)
ball((0, 0, 0.31), (0.028, 0.028, 0.036), glow("Bulb", (1.0, 0.92, 0.7), 2.5), detail=10)
ring((0, 0, 0.245), 0.1285, 0.0065, trim, around=36)
ring((0, 0, 0.421), 0.078, 0.0055, trim)
for i in range(20):
    a = math.tau * i / 20
    ball((math.sin(a) * 0.1285, -math.cos(a) * 0.1285, 0.232), (0.0075, 0.0075, 0.011), trim, detail=6)
for turn in (0, 60, 120):
    a = math.radians(turn)
    rope([(math.cos(a) * 0.077, math.sin(a) * 0.077, 0.42), (-math.cos(a) * 0.077, -math.sin(a) * 0.077, 0.42)], [0.002, 0.002], brass, 5)
lathe([(0.004, 0.418), (0.013, 0.428), (0.012, 0.44), (0, 0.45)], brass, sides=12, steps=3)
for i in range(7):
    ball((0.05, -0.06, 0.25 - i * 0.0105), 0.004, brass, detail=6)
ball((0.05, -0.06, 0.172), (0.009, 0.009, 0.013), brass, detail=10)
finish()
