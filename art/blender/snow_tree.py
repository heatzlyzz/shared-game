"""The Christmas tree in the middle of Mitten Peak, hung with everything a burglar likes, and the ice goose that had to move for it.

Built from boughs: every layer is a ring of fat drooping paws with snow on their backs, a string of bulbs goes from paw to paw,
and something hangs from most of the tips.
"""
from snow_town import heap
from street_kit import *

COLORS.update({
    "Fir": ((0.1, 0.37, 0.25), 0.9), "FirDark": ((0.045, 0.19, 0.15), 0.95), "FirTip": ((0.25, 0.55, 0.32), 0.9), "FirSoft": ((0.13, 0.43, 0.28), 0.9), "SnowFir": ((0.93, 0.96, 1.0), 0.8),
    "Wire": ((0.03, 0.1, 0.07), 0.7), "BulbAmber": ((1.0, 0.68, 0.22), 0.4), "BulbRed": ((1.0, 0.2, 0.16), 0.4), "BulbTeal": ((0.2, 0.95, 0.8), 0.4), "BulbPink": ((1.0, 0.42, 0.75), 0.4), "BulbBlue": ((0.35, 0.55, 1.0), 0.4),
    "GiftRed": ((0.84, 0.17, 0.2), 0.6), "GiftTeal": ((0.1, 0.55, 0.55), 0.6), "GiftPlum": ((0.42, 0.18, 0.58), 0.6), "GiftCream": ((0.97, 0.9, 0.74), 0.7), "GiftBlue": ((0.24, 0.42, 0.8), 0.6), "GiftGold": ((1.0, 0.75, 0.22), 0.5),
    "Sack": ((0.8, 0.62, 0.38), 0.95), "SackInk": ((0.2, 0.36, 0.2), 0.8), "MaskBlack": ((0.07, 0.06, 0.1), 0.6), "LampStar": ((1.0, 0.76, 0.24), 0.35, 0, 1.0), "LampStarSide": ((1.0, 0.5, 0.1), 0.35, 0, 0.6),
    "WoodTub": ((0.55, 0.32, 0.17), 0.8), "WoodTub2": ((0.63, 0.39, 0.21), 0.8), "WoodTub3": ((0.47, 0.26, 0.14), 0.8), "StoneRing": ((0.6, 0.59, 0.62), 0.95), "StoneRing2": ((0.7, 0.67, 0.68), 0.95),
})
LAYERS = 7
BALLS = ("GiftRed", "GiftGold", "GiftTeal", "GiftPlum", "GiftBlue", "GiftCream")
BULBS = ("BulbAmber", "BulbRed", "BulbTeal", "BulbAmber", "BulbPink", "BulbBlue")


def lean(z):
    """Nobody measured whether it stands straight."""
    k = max(0.0, z - 1.0) / 7.0
    return Vector((0.2 * k * k, 0.05 * math.sin(k * 5.0), 0))


def layer(i):
    """Height at the trunk, reach, droop and number of paws of one layer, from the bottom."""
    t = i / (LAYERS - 1)
    reach = 2.02 * (1 - t) ** 0.92 + 0.5
    return 2.55 + 4.95 * t ** 0.97, reach, 0.2 + 0.31 * reach, round(9.4 - 4.6 * t)


def spine(i, a, reach, u):
    z, _, droop, _ = layer(i)
    along = reach * u
    return lean(z) + Vector((math.cos(a) * along, math.sin(a) * along, z + 0.16 * reach * math.sin(math.pi * min(1, u * 1.1)) - droop * u ** 1.9 + 0.5 * max(0, u - 0.86)))


def rope(points, radii, mat, sides=6, wide=0.0):
    """A thin strand with few corners; wide makes a ribbon of it (along y)."""
    points, verts, faces = [Vector(p) for p in points], [], []
    for k, at in enumerate(points):
        way = (points[min(k + 1, len(points) - 1)] - points[max(k - 1, 0)]).normalized()
        side = way.cross(Vector((0, 1, 0.01)) if abs(way.y) < 0.9 else Vector((1, 0, 0))).normalized()
        other = way.cross(side)
        for j in range(sides):
            a = math.tau * j / sides
            verts.append(at + (side * math.cos(a) + other * math.sin(a) * (1 + wide * 40)) * radii[k])
    faces = [(k * sides + j, k * sides + (j + 1) % sides, (k + 1) * sides + (j + 1) % sides, (k + 1) * sides + j) for k in range(len(points) - 1) for j in range(sides)]
    faces += [tuple(range(sides)), tuple(range((len(points) - 1) * sides, len(points) * sides))]
    return solid(verts, faces, mat, outward=True)


def paw(i, a, reach, wide):
    """One bough: a drooping leaf with toothed edges, thick in the middle, and a lump of snow on its back."""
    across = Vector((-math.sin(a), math.cos(a), 0))
    up = Vector((0, 0, 1))
    half = lambda u: wide * 1.72 * u ** 0.62 * max(0.0, 1.02 - u) ** 0.46
    rows, teeth = [], 9 if i < 2 else 7 if i < 4 else 5
    for k in range(teeth):
        u0, u1 = 0.1 + 0.9 * k / teeth, 0.1 + 0.9 * (k + 1) / teeth
        rows += [(u0, 0.7, 0.0), (u0 + (u1 - u0) * 0.72, 1.12, 0.05)]
    rows.append((1.0, 0.0, 0.03))
    verts, faces, names = [], [], []
    cut = (-1.0, -0.5, 0.0, 0.5, 1.0)
    twist = rng.uniform(-0.1, 0.1)
    for u, out, ahead in rows:
        w = half(u) * out
        for v in cut:
            at = spine(i, a, reach, min(1.0, u + ahead * abs(v))) + across * (v * w)
            verts.append(at + up * (0.17 * (1 - abs(v) ** 1.4) * (1 - 0.55 * u) - 0.3 * w * v * v + twist * v * w))
    under = len(verts)
    for u, out, ahead in rows:
        verts.append(spine(i, a, reach, u) - up * (0.1 * (1 - u) + 0.02))
    n = len(cut)
    for r in range(len(rows) - 1):
        for c in range(n - 1):
            faces.append((r * n + c, (r + 1) * n + c, (r + 1) * n + c + 1, r * n + c + 1))
            names.append("FirTip" if c in (0, n - 2) and r % 2 == 0 or r > len(rows) - 4 else "FirSoft" if r % 4 < 2 else "Fir")
        for edge, flip in ((0, False), (n - 1, True)):
            face = (r * n + edge, under + r, under + r + 1, (r + 1) * n + edge)
            faces.append(face[::-1] if flip else face)
            names.append("FirDark")
    out = [solid(verts, faces, names)]
    # snow: starts under the next layer, ends before the tip, with a wavy edge that hangs over a little
    top, low, steps, sides = [], [], 9, (-1.0, -0.72, 0.0, 0.72, 1.0)
    wave, start, stop = rng.uniform(0, 6), rng.uniform(0.36, 0.56), rng.uniform(0.8, 0.93)
    for k in range(steps):
        t = k / (steps - 1)
        u = start + (stop - start) * t
        round_ = max(0.0, 1 - abs(2 * t - 1) ** 5) ** 0.5
        w = half(u) * (0.5 + 0.12 * math.sin(k * 2.3 + wave)) * round_
        for v in sides:
            at = spine(i, a, reach, u) + across * (v * w)
            base = 0.17 * (1 - abs(v * 0.7) ** 1.4) * (1 - 0.55 * u) - 0.3 * w * v * v + twist * v * w
            thick = (0.17 if abs(v) < 0.1 else 0.13 if abs(v) < 0.9 else -0.02) * round_ - 0.03 * (1 - round_)
            top.append(at + up * (base + thick))
    m = len(sides)
    out.append(solid(top, [(r * m + c, (r + 1) * m + c, (r + 1) * m + c + 1, r * m + c + 1) for r in range(steps - 1) for c in range(m - 1)], "SnowFir"))
    return out


def put(objects, at, yaw=0.0, size=1.0, tip=0.0):
    """Moves something built round the origin to its place."""
    move = Matrix.Translation(at) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(tip, 4, "Y") @ Matrix.Scale(size, 4)
    for obj in objects:
        obj.data.transform(move @ obj.matrix_world)
        obj.matrix_world = Matrix()
    return objects


# What hangs on the tree. The top is at the origin, the front looks at -Y, and everything is about 30 cm tall.
def hook():
    return [lathe((0, 0, -0.05), [(0.0, -0.01), (0.034, -0.01), (0.034, 0.02), (0.012, 0.035), (0.0, 0.05)], "Gold", 8)]


def bauble(mat, band):
    out = hook() + [lathe((0, 0, -0.33), [(0.0, 0), (0.075, 0.018), (0.13, 0.07), (0.15, 0.13)], mat, 12), lathe((0, 0, -0.33), [(0.15, 0.13), (0.153, 0.16), (0.15, 0.19)], band, 12), lathe((0, 0, -0.33), [(0.15, 0.19), (0.118, 0.248), (0.06, 0.285), (0.03, 0.29)], mat, 12)]
    return out


def drop(mat, band):
    """A long one, turned on a lathe."""
    return hook() + [lathe((0, 0, -0.45), [(0.0, 0), (0.018, 0.05), (0.05, 0.1)], "Gold", 10), lathe((0, 0, -0.45), [(0.05, 0.1), (0.1, 0.17), (0.115, 0.23)], mat, 10), lathe((0, 0, -0.45), [(0.115, 0.23), (0.108, 0.28)], band, 10), lathe((0, 0, -0.45), [(0.108, 0.28), (0.07, 0.35), (0.03, 0.4)], mat, 10)]


def money_sack():
    out = [lathe((0, 0, -0.38), [(0.0, 0), (0.11, 0.0), (0.158, 0.06), (0.155, 0.13), (0.1, 0.22), (0.05, 0.265), (0.085, 0.325), (0.075, 0.33), (0.0, 0.29)], "Sack", 12), ring((0, 0, -0.117), 0.052, 0.018, M("TrimRed"))]
    # a dollar: an S of five strokes and a line through it
    for x, z, w, h in ((0.0, -0.205, 0.085, 0.02), (0.0, -0.252, 0.085, 0.02), (0.0, -0.3, 0.085, 0.02), (-0.034, -0.228, 0.02, 0.06), (0.034, -0.276, 0.02, 0.06), (0.0, -0.252, 0.017, 0.15)):
        out.append(block((x, -0.153 + 0.35 * abs(z + 0.27) ** 1.4, z), (w, 0.02, h), "SackInk", 0))
    return out


def house_key():
    out = [ring((0, 0, -0.09), 0.066, 0.023, M("Gold"), (90, 0, 0)), block((0, 0, -0.26), (0.042, 0.04, 0.23), "Gold", 0.01), ring((0, 0, -0.165), 0.028, 0.012, M("Gold"))]
    return out + [block((0.045, 0, z), (0.07, 0.034, 0.036), "Gold", 0.006) for z in (-0.3, -0.35)]


def moving_box():
    """Cardboard, taped by somebody in a hurry."""
    return hook() + [block((0, 0, -0.2), (0.27, 0.22, 0.22), "Cardboard", 0.012), block((0, 0, -0.195), (0.05, 0.226, 0.224), "CrustPale", 0), block((-0.065, -0.112, -0.24), (0.075, 0.008, 0.05), "TrimRed", 0, (0, 8, 0)),
                     block((0.09, -0.112, -0.2), (0.012, 0.008, 0.07), "Wood", 0), block((0.09, -0.112, -0.17), (0.04, 0.008, 0.012), "Wood", 0, (0, 45, 0))]


def burglar_mask():
    """Only the mask: two holes with nobody behind them."""
    n, outline = 28, []
    for k in range(n):
        a = math.tau * k / n
        x, z = math.cos(a), math.sin(a)
        outline.append((0.21 * abs(x) ** 0.8 * (1 if x > 0 else -1), 0.092 * abs(z) ** 0.75 * (1 if z > 0 else -1) - (0.034 if abs(x) < 0.25 and z < 0 else 0) * -1 + 0.03 * abs(x)))
    verts, faces = [], []
    for depth in (0.0, 0.03):
        verts += [(x, -0.02 + depth + 0.9 * x * x, z - 0.2) for x, z in outline]
    for s in (-1, 1):
        for depth in (0.0, 0.03):
            for k in range(10):
                a = math.tau * k / 10
                x = s * 0.09 + 0.046 * math.cos(a)
                verts.append((x, -0.02 + depth + 0.9 * x * x, -0.187 + 0.033 * math.sin(a)))
    mesh = bpy.data.meshes.new("mask")
    bm = bmesh.new()
    points = [bm.verts.new(v) for v in verts]
    loops = [list(range(n)), list(range(2 * n, 2 * n + 10)), list(range(2 * n + 20, 2 * n + 30))]
    step = {n: n, 10: 10}
    for back in (0, 1):
        edges = []
        for loop in loops:
            ids = [k + back * step[len(loop)] for k in loop]
            edges += [bm.edges.new((points[ids[k]], points[ids[(k + 1) % len(ids)]])) for k in range(len(ids))]
        bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=edges)
    for loop in loops:
        k = len(loop)
        for j in range(k):
            bm.faces.new((points[loop[j]], points[loop[(j + 1) % k]], points[loop[(j + 1) % k] + k], points[loop[j] + k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("mask", mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(M("MaskBlack"))
    return [obj, rope([(-0.2, 0.02, -0.18), (0, 0.02, 0.0), (0.2, 0.02, -0.18)], [0.01] * 3, "TrimRed", 3)]


def candy_cane():
    path = [Vector((0.0, 0, -0.42))] + [Vector((0.0, 0, -0.42 + 0.27 * k / 5)) for k in range(1, 6)] + [Vector((0.075 - 0.075 * math.cos(a), 0, -0.15 + 0.085 * math.sin(a))) for a in [math.pi * k / 6 * 1.08 for k in range(1, 7)]]
    sides, verts, faces, names = 8, [], [], []
    for k, at in enumerate(path):
        way = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
        side = way.cross(Vector((0, 1, 0))).normalized()
        for j in range(sides):
            a = math.tau * (j / sides + 0.125 * k)
            verts.append(at + (side * math.cos(a) + Vector((0, 1, 0)) * math.sin(a)) * 0.033)
    for k in range(len(path) - 1):
        for j in range(sides):
            faces.append((k * sides + j, k * sides + (j + 1) % sides, (k + 1) * sides + (j + 1) % sides, (k + 1) * sides + j))
            names.append("TrimCandy" if j % 4 < 2 else "TrimWhite")
    for k in (0, len(path) - 1):
        faces.append(tuple(k * sides + j for j in range(sides)))
        names.append("TrimWhite")
    return [solid(verts, faces, names, outward=True)] + [block((0.0, 0, -0.17), (0.09, 0.08, 0.035), "TrimGreen", 0.01)]


def bow(mat, size=1.0):
    """Two loops, a knot and two ends that got away."""
    out = [ball((0, 0, 0.035), (0.045, 0.045, 0.035), M(mat), detail=8)]
    for s in (-1, 1):
        out.append(rope([(s * 0.02, 0, 0.03), (s * 0.12, 0.02, 0.13), (s * 0.2, 0, 0.09), (s * 0.13, -0.02, 0.03), (s * 0.02, 0, 0.025)], [0.02, 0.034, 0.036, 0.03, 0.02], mat, 6, 0.02))
        out.append(block((s * 0.1, -0.075, 0.012), (0.05, 0.16, 0.014), mat, 0.004, (6, 0, s * 38)))
    return put(out, (0, 0, 0), size=size)


def present(w, d, h, paper, ribbon, lid=False, dots=None, stripes_=None):
    out = [block((0, 0, h / 2), (w, d, h), paper, 0.018)]
    if lid:
        out.append(block((0, 0, h * 0.88), (w + 0.045, d + 0.045, h * 0.24 + 0.02), paper, 0.015))
    grow = 0.055 if lid else 0.012
    out += [block((0, 0, h / 2 + grow / 3), (0.085, d + grow, h + grow), ribbon, 0.006), block((0, 0, h / 2 + grow / 3), (w + grow, 0.085, h + grow), ribbon, 0.006)]
    if dots:
        for x in range(int(w / 0.15)):
            for z in range(int(h / 0.15)):
                at = (-w / 2 + 0.1 + x * 0.15 + 0.07 * (z % 2), z * 0.14 + 0.09)
                if abs(at[0]) > 0.075 and abs(at[0]) < w / 2 - 0.04 and at[1] < h - 0.05:
                    for s in (-1, 1):
                        out.append(rope([(at[0], s * (d / 2 - 0.01), at[1]), (at[0], s * (d / 2 + 0.006), at[1])], [0.03, 0.03], dots, 8))
    if stripes_:
        k = 0
        while k * 0.14 < w - 0.08:
            x = -w / 2 + 0.08 + k * 0.14
            if abs(x) > 0.07:
                out.append(block((x, 0, h / 2), (0.05, d + 0.008, h + 0.006), stripes_, 0))
            k += 1
    return out + put(bow(ribbon, min(1.5, 0.75 + w * 0.8)), (0, 0, h + grow * 0.8))


def wrapped_vase():
    """Everybody can see what this is. Nobody says it."""
    out = [lathe((0, 0, 0), [(0.0, 0), (0.12, 0), (0.13, 0.05), (0.24, 0.24), (0.21, 0.4), (0.09, 0.54), (0.075, 0.6), (0.16, 0.7), (0.19, 0.78), (0.0, 0.7)], "GiftGold", 11)]
    return out + [ring((0, 0, 0.57), 0.085, 0.028, M("GiftRed"))] + put(bow("GiftRed", 0.9), (0, -0.1, 0.55), tip=0.0)


def star():
    """Beaten out of a frying pan, by the look of it."""
    verts, faces, names = [(0, -0.17, 0), (0, 0.17, 0)], [], []
    for k in range(10):
        a = math.pi / 2 + math.tau * k / 10
        r = (0.62 if k % 2 == 0 else 0.27) * (1.12 if k == 0 else 1.0 + 0.05 * math.sin(k * 7.0))
        verts.append((math.cos(a) * r, 0, math.sin(a) * r))
    for k in range(10):
        faces += [(0, 2 + k, 2 + (k + 1) % 10), (1, 2 + (k + 1) % 10, 2 + k)]
        names += ["LampStar" if k % 2 else "LampStarSide"] * 2
    out = [solid(verts, faces, names, smooth=False, outward=True)]
    return out + [lathe((0, 0, -0.62), [(0.0, 0.0), (0.075, 0), (0.05, 0.2), (0.06, 0.4), (0.0, 0.42)], "Gold", 10)]


def tub():
    """Half a barrel full of snow, on an island of stones."""
    out, staves = [], 18
    for k in range(staves):
        a = math.tau * k / staves
        w0, w1 = 0.66, 0.8
        tall = 0.92 + rng.uniform(-0.025, 0.03)
        b, verts = math.pi / staves * 0.95, []
        for z, r in ((0.0, w0), (tall * 0.55, w1 - 0.015), (tall, w1)):
            for rr in (r, r - 0.07):
                verts += [(math.cos(a - b) * rr, math.sin(a - b) * rr, z), (math.cos(a) * (rr + 0.012), math.sin(a) * (rr + 0.012), z), (math.cos(a + b) * rr, math.sin(a + b) * rr, z)]
        faces = []
        for q in range(2):
            n = q * 6
            faces += [(n, n + 1, n + 7, n + 6), (n + 1, n + 2, n + 8, n + 7), (n + 4, n + 3, n + 9, n + 10), (n + 5, n + 4, n + 10, n + 11), (n, n + 6, n + 9, n + 3), (n + 2, n + 5, n + 11, n + 8)]
        faces += [(12, 13, 16, 15), (13, 14, 17, 16)]
        out.append(solid(verts, faces, ("WoodTub", "WoodTub2", "WoodTub3", "WoodTub")[rng.randrange(4)], outward=True))
    for z, r in ((0.2, 0.712), (0.7, 0.81)):
        out.append(lathe((0, 0, z), [(r - 0.03, 0), (r + 0.012, 0), (r + 0.02, 0.1), (r - 0.03, 0.1)], "Iron", 30))
        out += [ball((math.cos(a) * (r + 0.018), math.sin(a) * (r + 0.018), z + 0.05), 0.022, M("Zinc"), detail=6) for a in (-1.2, -1.32)]
    out.append(lathe((0, 0, 0.72), [(0.75, 0), (0.7, 0.13), (0.45, 0.2), (0.2, 0.28), (0.0, 0.3)], "SnowFir", 20))
    for s in (-1, 1):  # rope handles
        out.append(tube([(s * 0.79, -0.13, 0.62), (s * 0.93, -0.09, 0.5), (s * 0.93, 0.09, 0.5), (s * 0.79, 0.13, 0.62)], [0.03] * 4, M("Rope"), 6))
    return put(out, (0, 0, 0.24))


def island():
    out, stones = [], 19
    for k in range(stones):
        a = math.tau * (k + rng.uniform(-0.12, 0.12)) / stones
        out.append(block((math.cos(a) * 1.58, math.sin(a) * 1.58, 0.17), (0.3, 0.49, 0.36 + rng.uniform(-0.05, 0.05)), ("StoneRing", "StoneRing2")[k % 3 == 0], 0.07, (rng.uniform(-4, 4), rng.uniform(-4, 4), math.degrees(a) + rng.uniform(-6, 6))))
        if rng.random() < 0.7:
            out.append(ball((math.cos(a) * 1.57, math.sin(a) * 1.57, 0.35), (0.15, 0.22, 0.075), M("SnowFir"), (0, 0, math.degrees(a)), 8))
    out.append(lathe((0, 0, 0.0), [(1.5, 0.05), (1.46, 0.27), (1.1, 0.31), (0.6, 0.33), (0.0, 0.33)], "SnowFir", 26))
    return out


def gifts():
    """The biggest one stands in front. Its label is written in the game."""
    out = []
    front = -math.pi / 2
    things = [(present(0.86, 0.46, 0.58, "GiftCream", "GiftRed", lid=False), front + 0.06, 1.17, -2), (present(0.44, 0.42, 0.42, "GiftTeal", "GiftGold", dots="GiftCream"), front + 0.78, 1.17, 14), (present(0.4, 0.38, 0.62, "GiftPlum", "GiftCream", lid=True), front - 0.72, 1.16, -10),
              (wrapped_vase(), front - 1.25, 1.14, 0), (present(0.62, 0.42, 0.34, "GiftRed", "GiftCream", stripes_="GiftCream"), front + 1.42, 1.15, 5), (present(0.46, 0.46, 0.5, "GiftBlue", "GiftGold", lid=True, dots="GiftCream"), front + 2.15, 1.14, 8),
              (present(0.7, 0.42, 0.4, "GiftTeal", "GiftRed", stripes_="GiftGold"), front + 2.95, 1.14, -8), (present(0.42, 0.42, 0.68, "GiftGold", "GiftPlum"), front - 1.95, 1.14, 12), (present(0.52, 0.4, 0.3, "GiftCream", "GiftTeal", dots="GiftRed"), front - 2.65, 1.17, -6)]
    for thing, a, far, turn in things:
        out += put(thing, (math.cos(a) * far, math.sin(a) * far, 0.29), a + math.pi / 2 + math.radians(turn))
    # a big paper label, tied on in front of the ribbon
    tag = [block((0, 0, 0), (0.62, 0.014, 0.27), "PaperCream", 0.005, (0, -3, 0)), ring((-0.27, -0.01, 0.09), 0.018, 0.008, M("Iron"), (90, 0, 0)), rope([(-0.27, -0.02, 0.09), (-0.2, 0.0, 0.2), (0.0, 0.06, 0.3)], [0.008] * 3, "Rope", 4)]
    out += put(tag, (math.cos(front + 0.06) * 1.435, math.sin(front + 0.06) * 1.435, 0.56), 0.06 - math.radians(2))
    out += put(present(0.3, 0.28, 0.2, "GiftRed", "GiftGold"), (0.86, -0.92, 0.72), 0.5)  # on top of the dotted one
    return out


def xmas_tree():
    out = island() + tub() + gifts() + [tube([(0, 0, 1.0), (0.03, 0, 1.9), (0, 0, 2.6)], [0.24, 0.2, 0.17], M("Bark"), 12)]
    kinds = [money_sack, house_key, moving_box, burglar_mask, candy_cane]
    bulb, hung = 0, 0
    for i in range(LAYERS):
        z, reach, droop, count = layer(i)
        mid = lean(z)
        out.append(put([drum((0, 0, 0), reach * 0.6, 0.95, "FirDark", 0.1, 12)], mid + Vector((0, 0, z - 0.42)))[0])
        tips = []
        for k in range(count):
            a = math.tau * (k + 0.5 * (i % 2) + rng.uniform(-0.12, 0.12)) / count + i * 0.21
            far = reach * rng.uniform(0.92, 1.07)
            out += paw(i, a, far, math.pi * reach / count * 0.93)
            tips.append((a, far))
        for k, (a, far) in enumerate(tips):
            # the string of bulbs lies on one paw and sags to the next
            b, next_far = tips[(k + 1) % count]
            b += math.tau if b < a else 0
            string = []
            for t in (0.0, 0.25, 0.5, 0.75, 1.0):
                way = a + (b - a) * t
                on = spine(i, way, far + (next_far - far) * t, 0.74)
                string.append(on + Vector((0, 0, 0.3 - 0.13 * i / LAYERS - (0.17 + 0.035 * reach) * math.sin(math.pi * t))) + Vector((math.cos(way), math.sin(way), 0)) * 0.07)
            out.append(rope(string, [0.014] * 5, "Wire", 3))
            size = 1.0 if i < 5 else 0.8
            spots = (0, 1, 2, 3) if i < 4 else (0, 2) if i < 7 else (0,)
            for q in spots:
                glass = lathe((0, 0, -0.15), [(0.0, 0), (0.042, 0.022), (0.06, 0.065), (0.045, 0.105), (0.024, 0.13)], BULBS[bulb % len(BULBS)], 10 if i < 2 else 6)
                out += put([glass], string[q] + Vector((0, 0, 0.01)), 0, 1.35 * size, rng.uniform(-0.25, 0.25))
                bulb += 1
            # something hangs from most tips, never the same twice in a row
            if (k + i) % 5 != 4 and i < 7:
                at = spine(i, a, far, 0.97) + Vector((0, 0, -0.03))
                if (k * 2 + i) % 3 == 0 or i == 6:
                    thing = (drop if (k + i) % 4 == 1 else bauble)(BALLS[hung % 6], BALLS[(hung + 2) % 6])
                else:
                    thing = kinds[hung % len(kinds)]()
                out += put(thing, at, a + math.pi / 2 + rng.uniform(-0.3, 0.3), 1.5 - 0.09 * i, rng.uniform(-0.12, 0.12))
                hung += 1
    top = lean(7.6)
    out += [lathe(top + Vector((0, 0, 7.35)), [(0.42, 0.0), (0.24, 0.28), (0.15, 0.55), (0.06, 0.82)], "Fir", 9), lathe(top + Vector((0, 0, 7.5)), [(0.3, 0.0), (0.27, 0.13), (0.16, 0.36), (0.1, 0.42)], "SnowFir", 9)]
    return out + put(star(), top + Vector((0.03, 0, 8.72)), 0.12, 1.0, 0.2)


def shade(obj):
    """Darker near the trunk and under the boughs, brighter at the tips: painted into the corners that gather() has colored."""
    greens = {name: [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in COLORS[name][0]] for name in ("Fir", "FirSoft", "FirTip", "SnowFir")}
    paint = obj.data.color_attributes["Color"]
    for corner in obj.data.loops:
        at = obj.data.vertices[corner.vertex_index].co
        color = paint.data[corner.index].color
        kind = next((n for n, c in greens.items() if all(abs(color[k] - c[k]) < 0.004 for k in range(3))), None)
        if kind is None or at.z < 1.4:
            continue
        reach = 2.75 * (1 - max(0.0, min(1.0, (at.z - 1.6) / 6.6))) + 0.35
        k = max(0.0, min(1.0, (at.xy - lean(at.z).xy).length / reach))
        k = k * k * (3 - 2 * k)
        dark = Vector((0.33, 0.45, 0.72)) if kind == "SnowFir" else Vector((0.3, 0.38, 0.5))
        tint = dark.lerp(Vector((1, 1, 1)) if kind == "SnowFir" else Vector((1.35, 1.2, 1.0)), 0.12 + 0.88 * k)
        paint.data[corner.index].color = (color[0] * tint.x, color[1] * tint.y, color[2] * tint.z, 1.0)


def ice_goose():
    """It stood in the middle of the pond until the tree came. It has not forgiven anybody."""
    return [lathe((0, 0, 0.0), [(0.75, 0), (0.75, 0.3), (0.62, 0.36), (0.6, 0.72), (0.7, 0.8), (0, 0.8)], "IceDark", 8)] + goose((0, 0.1, 0.78), 1.5, "Ice", brows=False) + heap((-0.6, -0.3, 0), 0.45) + heap((0.65, 0.2, 0), 0.5)


PIECES = dict(xmas_tree=xmas_tree)
