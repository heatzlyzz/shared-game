"""A goose shaped night light with its pull chain in its beak."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *

reset()
milk = glow("Milk", (0.93, 0.86, 0.72), 0.16)
orange = plastic("Orange", (0.72, 0.38, 0.12))
oak = wood("Oak", (0.52, 0.36, 0.2))
brass = metal()
ink = gloss("Ink", INK)
flex = matte("Flex", (0.35, 0.12, 0.1))

lathe([(0, 0), (0.086, 0), (0.089, 0.003), (0.089, 0.016), (0.085, 0.021), (0.081, 0.022), (0, 0.022)], oak, sides=44, steps=1, stretch=(1.35, 1, 1), crisp=30)
# Built facing -Y, then turned to the side.
goose = [loft([(0.138, 0.232, 0.002, 0.003), (0.122, 0.222, 0.015, 0.009), (0.09, 0.2, 0.0345, 0.0265), (0.045, 0.168, 0.0545, 0.053), (-0.01, 0.148, 0.061, 0.0635), (-0.055, 0.157, 0.05, 0.053), (-0.083, 0.185, 0.034, 0.0355), (-0.093, 0.225, 0.0235, 0.025), (-0.09, 0.27, 0.0185, 0.0195), (-0.082, 0.315, 0.0165, 0.0175), (-0.078, 0.355, 0.017, 0.0185), (-0.085, 0.389, 0.0205, 0.022), (-0.102, 0.405, 0.0215, 0.0235), (-0.121, 0.4, 0.0165, 0.018), (-0.131, 0.3955, 0.0115, 0.012), (-0.134, 0.394, 0.004, 0.004)], milk, 40, 6)]
goose.append(loft([(-0.122, 0.399, 0.0125, 0.0125), (-0.136, 0.3965, 0.0105, 0.0088), (-0.154, 0.392, 0.0088, 0.0056), (-0.166, 0.389, 0.0065, 0.0038), (-0.17, 0.388, 0.002, 0.0015)], orange, 22, 5))
goose.append(loft([(-0.126, 0.389, 0.0098, 0.005), (-0.145, 0.3835, 0.0078, 0.0028), (-0.161, 0.3805, 0.005, 0.002), (-0.164, 0.38, 0.0015, 0.001)], orange, 18, 4))
goose.append(ball((0, -0.137, 0.4045), (0.0058, 0.0085, 0.0036), orange, (18, 0, 0), 12))
for s in (-1, 1):
    goose.append(ball((s * 0.0192, -0.1105, 0.4085), (0.003, 0.0062, 0.0062), ink, detail=12))
    goose.append(ball((s * 0.0042, -0.147, 0.3985), (0.0011, 0.0024, 0.0009), ink, detail=8))
    # A folded wing with three rows of overlapping feathers.
    wing = [loft([(-0.045, 0.176, 0.006, 0.014), (-0.02, 0.175, 0.0095, 0.0335), (0.03, 0.182, 0.0085, 0.033), (0.075, 0.2, 0.005, 0.021), (0.118, 0.219, 0.0015, 0.005)], milk, 24, 6)]
    for row in range(3):
        for i in range(5 - row):
            y, z = 0.0 + i * 0.019 + row * 0.012, 0.196 - row * 0.019 + i * 0.0065
            f = max(0.0, (y + 0.03) / 0.138)
            wing.append(ball((s * 0.0085 * (1 - f ** 2) ** 0.8, y + 0.014, z - 0.003), (0.0026, 0.0235, 0.0098), milk, (14, s * -8, s * -4), 16))
    goose.append(turned(join(wing), (s * 0.0535, 0, 0), (0, s * -4, s * -13)))
    # Legs and webbed feet.
    goose.append(rope([(s * 0.024, 0.006, 0.1), (s * 0.026, 0.004, 0.06), (s * 0.027, 0.0, 0.03)], [0.0125, 0.0085, 0.0085], orange, 12, 4))
    goose.append(turned(board((0, 0, 0), [(-0.006, 0.014), (0.006, 0.014), (0.0235, -0.034), (0.0115, -0.029), (0.0, -0.041), (-0.0115, -0.029), (-0.0235, -0.034)], 0.0052, orange, 0.0018, (90, 0, 0)), (s * 0.027, 0, 0.0252), (0, 0, s * 6)))
    for toe in (-1, 0, 1):
        goose.append(rope([(s * 0.027, 0.004, 0.0285), (s * 0.027 + toe * 0.0205, -0.034 - (0.005 if toe == 0 else 0), 0.0275)], [0.005, 0.0032], orange, 8))
    # Heavy lids: he has seen what you did.
    goose.append(ball((s * 0.0192, -0.1115, 0.4145), (0.0042, 0.0098, 0.0034), milk, (24, 0, 0), 14))
# A striped scarf, knitted by somebody who loves him.
red, cream = plush("Scarf", (0.55, 0.09, 0.08)), plush("Scarf light", (0.8, 0.68, 0.42))
for i in range(4):
    goose.append(ring((0, -0.0915 + i * 0.0006, 0.2345 + i * 0.0088), 0.0262 - i * 0.0012, 0.0062, (red, cream)[i % 2], (8, 0, 0), around=30, sides=8))
# Its end hangs over his shoulder, on the side away from the chain.
side = math.radians(-50)
def drape(middle, out, z):
    return Vector((math.sin(side) * out, middle - math.cos(side) * out, z))


fall = [Vector(p) for p in curve_through([tuple(drape(*p)) for p in ((-0.091, 0.027, 0.246), (-0.0915, 0.0305, 0.228), (-0.087, 0.0335, 0.204), (-0.075, 0.0435, 0.178), (-0.05, 0.0565, 0.153))], 4)]
for i, (p, q) in enumerate(zip(fall, fall[1:])):
    out = Vector((math.sin(side), -math.cos(side), 0))
    goose.append(slab((p + q) / 2, (0.0195, 0.0062, (q - p).length * 1.12), 0.0024, (red, cream)[i // 2 % 2], (-math.degrees(math.atan2((q - p).dot(out), p.z - q.z)), 0, math.degrees(side)), 2))
along = Vector((math.cos(side), math.sin(side), 0))
for i in range(5):
    goose.append(rope([fall[-1] + along * (i - 2) * 0.0038, fall[-1] + along * (i - 2) * 0.0042 + Vector((-0.002, -0.002, -0.012))], [0.0013, 0.001], (red, cream)[i % 2], 5, 1))
turned(join(goose), (-0.008, 0, 0), (0, 0, 58))

# A bead chain hangs from the beak, with a small wooden acorn on the end.
a = math.radians(58)
tip = Vector((0.156 * math.sin(a) - 0.008, -0.156 * math.cos(a), 0.383))
for i in range(22):
    ball(tip - Vector((0, 0, i * 0.0062)), 0.0031, brass, detail=6)
lathe([(0, 0), (0.0055, 0.003), (0.0075, 0.011), (0.007, 0.0165), (0.0088, 0.0168), (0.0075, 0.0205), (0, 0.0225)], oak, tip - Vector((0, 0, 0.156)), 14, 2)
# Cloth covered flex and a brass plate.
rope([(-0.07, 0.05, 0.026), (-0.095, 0.055, 0.029), (-0.105, 0.06, 0.018), (-0.108, 0.062, 0.004), (-0.09, 0.083, 0.0035), (-0.04, 0.095, 0.0035)], [0.003] * 6, flex, 8, 5)
lathe([(0.0075, 0), (0.0065, 0.004), (0.003, 0.0055)], brass, (-0.07, 0.05, 0.0215), 14, 1)
plate((0.0, -0.0888, 0.0115), (0.064, 0.0125), [("GOOSE, LIT", 0.0062, 0)], brass, matte("Ink", INK))


def bend(p):
    chain = p.x > 0.111 and p.y < -0.05
    head = 1.0 if chain else ease(0.335, 0.39, p.z)
    far = grow(p, (0.055, -0.04, 0.35), 0.38 * head)
    return Vector((far.x, far.y, p.z + (far.z - p.z) * (ease(0.335, 0.39, p.z))))


finish(bend)
