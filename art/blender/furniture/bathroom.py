"""Bathroom: claw-foot tub with duck, toilet and washstand."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from furn import *


def duck(x, y, z, k=1.0, turn=0):
    a = math.radians(turn)

    def at(fx, fz, side=0):  # fx: forward
        return (x + (math.cos(a) * fx - math.sin(a) * side) * k, y + (math.sin(a) * fx + math.cos(a) * side) * k, z + fz * k)
    return [ball(at(0, 0.036), (0.056 * k, 0.043 * k, 0.036 * k), "rubber", (0, 0, turn)), ball(at(-0.048, 0.055), (0.022 * k, 0.018 * k, 0.018 * k), "rubber", (0, 0, turn), 10),
            ball(at(0.028, 0.088), 0.033 * k, "rubber"), ball(at(0.062, 0.083), (0.018 * k, 0.017 * k, 0.007 * k), "orange", (0, 0, turn), 10)] + [
            ball(at(0.05, 0.098, s * 0.017), 0.0055 * k, "black", detail=8) for s in (-1, 1)]


def bathtub():
    def ring(a, b, z, power=2.6):
        return oval(a, b, z - (0.012 if z > 0.45 else 0), 48, power)
    p = [loft([ring(0.62, 0.24, 0.115), ring(0.70, 0.30, 0.14), ring(0.765, 0.352, 0.25), ring(0.80, 0.375, 0.50), ring(0.815, 0.385, 0.565)], "enamel_red", (True, False)),
         loft([ring(0.80, 0.372, 0.56), ring(0.845, 0.395, 0.563), ring(0.85, 0.40, 0.58), ring(0.84, 0.39, 0.597), ring(0.815, 0.365, 0.60), ring(0.79, 0.34, 0.594), ring(0.775, 0.325, 0.56), ring(0.735, 0.29, 0.28), ring(0.66, 0.235, 0.18), ring(0.50, 0.15, 0.162), ring(0.1, 0.03, 0.158)], "white", (False, True))]
    for x in (-0.52, 0.52):
        for s in (-1, 1):
            p += [rope([(x, s * 0.23, 0.17), (x * 1.04, s * 0.30, 0.13), (x * 1.05, s * 0.305, 0.07), (x * 1.06, s * 0.32, 0.035)], [0.045, 0.034, 0.022, 0.026], "brass", 10), ball((x * 1.06, s * 0.325, 0.03), (0.040, 0.042, 0.030), "brass", detail=12)]
            p += [ball((x * 1.06 + d, s * 0.355, 0.016), (0.012, 0.018, 0.016), "brass", detail=8) for d in (-0.024, 0, 0.024)]
    # Taps on the inner end wall, below the rim
    p += [cyl((0.755, 0, 0.47), 0.03, 0.01, "brass", 0.004, 16, (0, -90, 0)), rope(curve([(0.76, 0, 0.47), (0.70, 0, 0.475), (0.665, 0, 0.455), (0.66, 0, 0.42)], 4), 0.016, "brass", 10)]
    for s in (-1, 1):
        p += [rope([(0.765, s * 0.105, 0.49), (0.705, s * 0.105, 0.49)], 0.01, "brass", 8), rope([(0.708, s * 0.105 - 0.03, 0.49), (0.708, s * 0.105 + 0.03, 0.49)], 0.008, "white", 8), rope([(0.708, s * 0.105, 0.46), (0.708, s * 0.105, 0.52)], 0.008, "white", 8)]
    p += [cyl((0.42, 0, 0.162), 0.032, 0.006, "steel", 0.002, 16), cyl((0.42, 0, 0.1675), 0.02, 0.002, "black", 0.0005, 12)]
    p += duck(-0.25, -0.02, 0.163, 1.25, -40)
    # Bath mat over the front edge
    path = [(-0.325, 0.40), (-0.336, 0.50), (-0.343, 0.575), (-0.365, 0.609), (-0.392, 0.606), (-0.411, 0.585), (-0.402, 0.52), (-0.396, 0.36)]
    for k, mat in enumerate(("teal_light", "cream", "teal_light", "teal_light", "teal_light", "cream", "teal_light")):
        strip = ribbon(path, 0, 0.05, mat, 0.010)
        for v in strip.data.vertices:
            v.co = (-0.42 + v.co.y + 0.05 * k, v.co.x, v.co.z - 0.013)
        strip.data.flip_normals()
        p.append(strip)
    return p


def toilet():
    def ring(a, b, z, y, power=2.2):
        return oval(a, b, z, 36, power, (0, y))
    p = [loft([ring(0.125, 0.20, 0, 0.03, 2.8), ring(0.13, 0.205, 0.015, 0.03, 2.8), ring(0.105, 0.17, 0.06, 0.035, 2.6), ring(0.10, 0.165, 0.15, 0.03, 2.4), ring(0.135, 0.19, 0.25, -0.02), ring(0.18, 0.232, 0.345, -0.075), ring(0.188, 0.24, 0.375, -0.08), ring(0.185, 0.237, 0.392, -0.08)], "white"),
         box(-0.16, 0.16, 0.08, 0.30, 0.20, 0.385, "white", 0.03, 2),
         box(-0.20, 0.20, 0.125, 0.32, 0.37, 0.745, "white", 0.035, 3, shape=lambda x, y, z: (x * (1 + 0.12 * z), y, z)),
         box(-0.21, 0.21, 0.11, 0.325, 0.74, 0.785, "white", 0.018, 2), cyl((0.0, 0.215, 0.783), 0.026, 0.017, "brass", 0.005, 18)]
    # Wooden seat and lid
    p += [loft([ring(0.192, 0.243, 0.394, -0.08), ring(0.196, 0.247, 0.40, -0.08), ring(0.196, 0.247, 0.41, -0.08), ring(0.19, 0.241, 0.416, -0.08)], "wood"),
          loft([ring(0.188, 0.238, 0.419, -0.079), ring(0.194, 0.244, 0.425, -0.079), ring(0.194, 0.244, 0.436, -0.079), ring(0.18, 0.23, 0.446, -0.079), ring(0.10, 0.14, 0.450, -0.079)], "wood_light")]
    p += [cyl((s * 0.075 - 0.02, 0.125, 0.425), 0.013, 0.04, "brass", 0.003, 12, (0, 90, 0)) for s in (-1, 1)]
    # Lever, spare roll on the tank and a crooked seat bumper
    p += [cyl((-0.15, 0.127, 0.68), 0.016, 0.014, "brass", 0.004, 14, (90, 0, 0)), rope([(-0.15, 0.108, 0.68), (-0.10, 0.105, 0.676), (-0.075, 0.105, 0.667)], [0.006, 0.007, 0.009], "brass", 8)]
    p += [ball((s * 0.115, -0.03, 0.018), (0.012, 0.012, 0.010), "steel", detail=8) for s in (-1, 1)]
    return p


def basin():
    p = [box(-0.36, 0.36, -0.19, 0.23, 0, 0.08, "wood_dark", 0.006)] + carcass(-0.38, 0.38, -0.225, 0.24, 0.07, 0.645, "teal", "teal_light", 0.05)
    p += [box(s * 0.38, s * 0.35, -0.225, 0.24, 0.645, 0.74, "teal", 0.006) for s in (-1, 1)] + [box(-0.36, 0.36, 0.21, 0.24, 0.645, 0.74, "teal", 0.006), box(-0.36, 0.36, -0.225, -0.215, 0.645, 0.74, "teal", 0.004)]
    p += panel(-0.37, -0.004, 0.09, 0.61, -0.225, "teal", "teal_light", 0.05) + panel(0.004, 0.37, 0.09, 0.61, -0.225, "teal", "teal_light", 0.05)
    p += [box(-0.37, 0.37, -0.243, -0.22, 0.62, 0.73, "teal", 0.008)] + [knob(s * 0.03, -0.243, 0.50, r=0.014) for s in (-1, 1)]

    def square(a, b, z, r=0.0, n=48):
        pts = []
        for k in range(n):
            c, s = math.cos(2 * math.pi * k / n), math.sin(2 * math.pi * k / n)
            f = max(abs(c), abs(s))
            pts.append((a * c / f, b * s / f, z))
        return pts

    def hole(a, b, z):
        return oval(a, b, z, 48, 2.3, (0, -0.03))
    p.append(loft([square(0.39, 0.24, 0.735), square(0.40, 0.25, 0.742), square(0.40, 0.25, 0.775), square(0.393, 0.243, 0.782), hole(0.285, 0.172, 0.782), hole(0.28, 0.167, 0.79), hole(0.265, 0.152, 0.792), hole(0.25, 0.14, 0.782),
                   hole(0.225, 0.122, 0.72), hole(0.16, 0.085, 0.672), hole(0.05, 0.03, 0.664)], "white"))
    p += [cyl((0, -0.03, 0.663), 0.02, 0.004, "brass", 0.001, 14), box(-0.40, 0.40, 0.225, 0.25, 0.778, 0.835, "white", 0.008)]
    p += [cyl((0, 0.175, 0.78), 0.026, 0.012, "brass", 0.004, 16), rope(curve([(0, 0.175, 0.785), (0, 0.172, 0.86), (0, 0.13, 0.886), (0, 0.075, 0.873), (0, 0.062, 0.845)], 5), 0.012, "brass", 10)]
    for s in (-1, 1):
        p += [cyl((s * 0.09, 0.175, 0.78), 0.019, 0.035, "brass", 0.004, 14), rope([(s * 0.09 - 0.026, 0.175, 0.823), (s * 0.09 + 0.026, 0.175, 0.823)], 0.006, "white", 8), rope([(s * 0.09, 0.149, 0.823), (s * 0.09, 0.201, 0.823)], 0.006, "white", 8)]
    # Toothbrushes that clearly like each other, and a melting soap
    p += [lathe([(0.026, 0), (0.029, 0.003), (0.031, 0.062), (0.028, 0.062), (0.025, 0.008), (0, 0.006)], (-0.31, 0.165, 0.782), "glaze_gold", 18)]
    for x, tilt, mat in ((-0.318, 0.010, "red"), (-0.302, -0.010, "teal_dark")):
        p += [rope([(x - tilt, 0.165, 0.79), (x + tilt, 0.165, 0.885)], 0.0035, mat, 6), box(x + tilt - 0.004, x + tilt + 0.004, 0.150, 0.164, 0.866, 0.891, "cream", 0.002)]
    p += [loft([oval(0.045, 0.032, 0.782, 20, 2.2, (0.33, 0.165)), oval(0.05, 0.036, 0.79, 20, 2.2, (0.33, 0.165)), oval(0.042, 0.029, 0.789, 20, 2.2, (0.33, 0.165))], "sky"), box(0.303, 0.357, 0.148, 0.182, 0.787, 0.806, "pink", 0.009, 2)]
    return p


run({"bathtub": (1.7, 0.6, 0.8, bathtub), "toilet": (0.42, 0.8, 0.65, toilet), "bathroom_sink": (0.8, 0.9, 0.5, basin)})
