"""The quilt over whoever sleeps in the bed, in two parts: Top moves with the sleeper, Legs stays on the bed."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import furn
from furn import *

HIP = -0.17
# Along the bed (y, the feet are at -0.95): how high the quilt has to be there.
HEIGHTS = [(-1.0, 0.60), (-0.93, 0.70), (-0.86, 0.98), (-0.76, 1.13), (-0.64, 1.07), (-0.45, 1.07), (-0.2, 1.15), (0.0, 1.175), (0.2, 1.10), (0.34, 1.04)]
COLORS = ["sky", "cream", "teal", "mustard", "red"]


def smooth(a, b, t):
    t = max(0, min(1, (t - a) / (b - a)))
    return t * t * (3 - 2 * t)


def high(y):
    for (a, h), (b, k) in zip(HEIGHTS, HEIGHTS[1:]):
        if y <= b:
            return 0.6 + (h + (k - h) * smooth(a, b, y) - 0.6) * 0.8
    return HEIGHTS[-1][1]


def point(x, y, lift=0.0):
    side = smooth(0.54, 0.17, abs(x))
    z = 0.625 + (high(y) - 0.625) * side
    # Soft folds that run from the belly to the edges, and a dip between the legs.
    z += 0.014 * math.sin(x * 11 + y * 5) * (1 - side * 0.5) + 0.012 * math.sin(y * 13 - x * 6)
    z -= 0.035 * math.exp(-(x / 0.07) ** 2) * smooth(-0.3, -0.5, y) * smooth(-0.92, -0.8, y)
    # Each patch is a little cushion.
    z += 0.017 * abs(math.sin((x + 0.6) * math.pi / 0.15) * math.sin((y + 1.0) * math.pi / 0.15)) ** 0.6
    if x < -0.45:  # over the edge of the mattress
        over = -0.45 - x
        return Vector((-0.45 - 0.055 * math.sin(min(1, over / 0.06) * math.pi / 2) - 0.01 * math.sin(y * 15), y, z - max(0, over - 0.02) + lift))
    return Vector((x, y, z + lift))


def cover(y0, y1, name_cuff):
    n, m = 60, round((y1 - y0) / 0.0214)
    grid = [[point(-0.66 + 1.28 * i / n, y0 + (y1 - y0) * j / m) for i in range(n + 1)] for j in range(m + 1)]
    under = [[p - Vector((0, 0, 0.022)) for p in row] for row in grid]
    w, base = n + 1, (n + 1) * (m + 1)
    faces, tags = [], []
    for j in range(m):
        for i in range(n):
            a = j * w + i
            faces.append((a, a + 1, a + 1 + w, a + w))
            pi, pj = int((-0.66 + 1.28 * (i + 0.5) / n + 0.75) / 0.15), int((y0 + (y1 - y0) * (j + 0.5) / m + 1.0) / 0.15)
            tags.append((pi * 2 + pj * 3 + (pi * pj) % 3) % len(COLORS))
            faces.append((base + a, base + a + w, base + a + 1 + w, base + a + 1))
            tags.append(1)
    rim = list(range(w)) + [j * w + n for j in range(1, m + 1)] + [m * w + i for i in range(n - 1, -1, -1)] + [j * w for j in range(m - 1, 0, -1)]
    for a, b in zip(rim, rim[1:] + rim[:1]):
        faces.append((a, base + a, base + b, b))
        tags.append(1)
    obj = mesh([p for row in grid for p in row] + [p for row in under for p in row], faces, COLORS[0], fix=False)
    for c in COLORS[1:]:
        obj.data.materials.append(M(c))
    for face, tag in zip(obj.data.polygons, tags):
        face.material_index = tag
    out = [obj, rope([grid[j][n] + Vector((0, 0, -0.01)) for j in range(m + 1)], 0.014, "red", 6), rope([grid[j][0] + Vector((0, 0, -0.01)) for j in range(m + 1)], 0.014, "red", 6)]
    # Running stitches along the seams
    for k in range(9):
        x = -0.45 + 0.12 * k + 0.03 * k
        if x > 0.6:
            break
        y = y0 + 0.02
        while y < y1 - 0.03:
            out.append(rope([point(x, y, 0.003), point(x, y + 0.018, 0.003)], 0.0028, "white", 4))
            y += 0.036
    if name_cuff:  # the sheet, folded back over the edge under the chin
        edge = [point(-0.52 + 1.12 * i / 26, y1 - 0.02, 0.02) for i in range(27)]
        out += [rope(edge, [0.03] + [0.046 + 0.006 * math.sin(i * 1.7) for i in range(25)] + [0.03], "white", 12)]
        flap = [[point(-0.52 + 1.12 * i / 26, y1 - 0.03 - 0.13 * j / 5, 0.024 - 0.012 * (j / 5) + 0.004 * math.sin(i * 1.3 + j)) for i in range(27)] for j in range(6)]
        out.append(mesh([p for row in flap for p in row], [(j * 27 + i, (j + 1) * 27 + i, (j + 1) * 27 + i + 1, j * 27 + i + 1) for j in range(5) for i in range(26)], "white", fix=False))
        out.append(rope([p + Vector((0, 0, 0.002)) for p in flap[4]], 0.004, "sky", 5))
    else:
        out.append(rope([grid[0][i] for i in range(n + 1)], 0.016, "red", 6))
    return out


out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
top, legs = merge(cover(HIP - 0.04, 0.33, True), "Top"), merge(cover(-0.98, HIP + 0.04, False), "Legs")
pivot(top, (0, HIP, 0.74))
pivot(legs, (0, HIP, 0.6))
clay.export(out)
furn._shoot(bounds([top, legs]), picture, 40)
