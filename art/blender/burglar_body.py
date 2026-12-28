"""The burglar's bean: how big the head is, and the round body that jumpers and straps lie on."""
from mathutils import Matrix, Vector

from people import *

NECK = (0, 0, 0.965)
HIP, KNEE, ANKLE = 0.46, 0.28, 0.1
FOOT = 0.115
BIG = Matrix.Translation(NECK) @ Matrix.Scale(1.1, 4) @ Matrix.Translation((0, 0, -1.135))
# Things on the back are modeled for a taller body.
BACK = Vector((0, 0.045, -0.14))


def jumper(mat, triangles):
    """A pear with narrow shoulders and a proud belly."""
    s = Sculpt((-0.33, -0.31, 0.42), (0.33, 0.31, 1.0), 0.0075)
    s.add(s.ellipse((0, 0.005, 0.8), (0.165, 0.142, 0.17)))
    s.add(s.line([(0, 0.006, 0.88), (0.12, 0.004, 0.872)], [0.074, 0.078], True), 0.05)
    s.add(s.ellipse((0, -0.012, 0.605), (0.236, 0.2, 0.165)), 0.12)
    s.add(s.ellipse((0, -0.07, 0.6), (0.17, 0.165, 0.12)), 0.06)
    for w in (1, -1):
        s.fold([(w * 0.235, 0.02, 0.56), (w * 0.17, -0.16, 0.53), (w * 0.03, -0.235, 0.545)], 0.013, 0.016)
        s.fold([(w * 0.225, 0.03, 0.66 + w * 0.02), (w * 0.19, -0.13, 0.605 + w * 0.02), (w * 0.09, -0.22, 0.6)], 0.012, 0.016)
        s.fold([(w * 0.16, -0.06, 0.82), (w * 0.12, -0.14, 0.755), (w * 0.04, -0.17, 0.735)], 0.01, 0.016)
        s.fold([(w * 0.22, 0.04, 0.55), (w * 0.14, 0.17, 0.53), (0, 0.19, 0.54)], 0.013, 0.016)
        s.fold([(w * 0.15, 0.09, 0.78), (w * 0.09, 0.14, 0.71), (0, 0.16, 0.69)], 0.01, 0.016)
    return s.mesh(mat, triangles)


def strap(on, lift=0.012):
    """Over their left shoulder, across the belly and round the right hip to the back."""
    spots = [on.out((0, 0, z), (x, y, h), lift) for x, y, h, z in ((0.45, 1, 0.35, 0.82), (0.75, 0.35, 0.8, 0.82), (0.75, -0.3, 0.8, 0.82), (0.6, -1, 0.35, 0.8))]
    spots += [on.front(x, z, lift) for x, z in ((0.055, 0.8), (-0.02, 0.71), (-0.11, 0.62))]
    return spots + [on.out((0, 0, z), (x, y, 0), lift) for x, y, z in ((-1, -0.45, 0.56), (-1, 0.25, 0.54), (-0.6, 1, 0.56))]

