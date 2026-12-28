"""A trophy for a very average burglar."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
gold = metal()
pale = metal("Pale gold", (1.0, 0.9, 0.6))
mahogany = wood("Mahogany", (0.28, 0.13, 0.08))
ink = matte("Ink", (0.25, 0.12, 0.02))

slab((0, 0, 0.0145), (0.172, 0.172, 0.029), 0.007, mahogany)
slab((0, 0, 0.06), (0.144, 0.144, 0.068), 0.006, mahogany)
slab((0, -0.0725, 0.061), (0.13, 0.005, 0.046), 0.002, gold, rounds=1)
letters((0, -0.0755, 0.0695), "WORLD'S OKAYEST", 0.0085, ink)
letters((0, -0.0755, 0.0525), "BURGLAR", 0.013, ink)
lathe([(0.052, 0.092), (0.052, 0.1), (0.032, 0.111), (0.015, 0.132), (0.013, 0.148), (0.026, 0.158), (0.026, 0.164), (0.014, 0.173), (0.03, 0.187)], gold, sides=24, steps=2)
cup = (1, 0.78, 1)
lathe([(0.012, 0.18), (0.045, 0.189), (0.078, 0.224), (0.094, 0.28), (0.1, 0.345), (0.113, 0.37), (0.116, 0.378), (0.11, 0.382), (0.1, 0.38)], gold, sides=32, steps=2, stretch=cup)
lathe([(0.103, 0.379), (0.1, 0.386), (0.07, 0.391), (0.035, 0.399), (0.012, 0.402), (0.01, 0.407)], gold, sides=32, steps=2, stretch=cup)
ball((0, 0, 0.411), (0.013, 0.013, 0.011), gold, detail=12)
for s in (-1, 1):
    rope([(s * 0.095, 0, 0.35), (s * 0.13, 0, 0.363), (s * 0.15, 0, 0.33), (s * 0.13, 0, 0.275), (s * 0.08, 0, 0.235)], [0.008, 0.01, 0.011, 0.009, 0.007], gold, 8, 4)
    rope([(s * 0.13, 0, 0.275), (s * 0.147, 0, 0.268), (s * 0.147, 0, 0.255)], [0.006, 0.006, 0.007], gold, 8, 3)
# First place, in a contest nobody else entered.
points = star(5, 0.05, 0.023)
cutout((0, -0.072, 0.295), points, 0.012, plastic("Red", (0.85, 0.1, 0.16)), (8, 0, 0))
letters((0.001, -0.081, 0.293), "#1", 0.024, pale, (8, 0, 0))
finish()
