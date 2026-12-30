"""What stands about on the pavement of every town: cars that are asleep, a kiosk, a hot dog cart, the bus, and toys for waiting burglars.

Loaded by street.py. Cars point to +X and show their side to -Y. Words are added in Godot: see world/street/street_corner.gd.
"""
from street_kit import *
import street_shops as town
from street_shops import put, crate, cat_sitting, umbrella, sock

COLORS.update({
    "CarPeach": ((0.95, 0.55, 0.36), 0.25), "CarMint": ((0.45, 0.78, 0.66), 0.25), "CarCream": ((0.96, 0.89, 0.72), 0.25), "CarPickle": ((0.36, 0.58, 0.2), 0.3), "CarPickle2": ((0.52, 0.72, 0.3), 0.3), "BusTeal": ((0.13, 0.5, 0.55), 0.3),
    "Sausage": ((0.78, 0.33, 0.2), 0.35), "Bun": ((0.93, 0.68, 0.36), 0.7), "Chrome": ((0.8, 0.83, 0.87), 0.25, 0.7), "ClothNight": ((0.3, 0.42, 0.72), 0.95), "ClothPink": ((0.93, 0.6, 0.68), 0.95), "ClothMint": ((0.55, 0.8, 0.68), 0.95), "ClothSun": ((0.96, 0.74, 0.28), 0.95),
    "TailGlow": ((1, 0.16, 0.08), 0.4, 0, 1.5), "Snowy": ((0.88, 0.93, 1.0), 0.9),
})


def use(lent):
    globals().update({name: lent[name] for name in ("gable", "window")})


def tyres(xs, y, r=0.3, hub="Chrome"):
    out = []
    for x in xs:
        for s in (-1, 1):
            out += [ring((x, s * y, r), r * 0.72, r * 0.29, M("Rubber"), (90, 0, 0)), ball((x, s * (y + 0.05), r), (r * 0.5, 0.07, r * 0.5), M(hub), detail=16), ball((x, s * (y + 0.12), r), 0.04, M("RedPaint"), detail=8)]
    return out


def shell_of(parts, mat, voxel=0.045):
    return melt(parts, M(mat), voxel, 6, 0.45)


def bump(at, size, turn=(0, 0, 0)):
    return block(at, size, "TrimWhite", min(size) * 0.42, turn)


def nightcap(k=1.0, mats=("ClothNight", "ClothWhite")):
    """Droops to +X. Brim at z = 0."""
    knots = [(0, 0.0, 0.27), (0.02, 0.2, 0.235), (0.14, 0.4, 0.16), (0.34, 0.43, 0.09), (0.5, 0.26, 0.045)]

    def along(t):
        """A smooth line through the knots: x, height and radius at t, 0 to 4."""
        i = min(int(t), 3)
        p = [knots[max(0, min(4, i + k))] for k in (-1, 0, 1, 2)]
        u = t - i
        return [0.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3) for a, b, c, d in zip(*p)]

    def piece(t0, t1, fat, mat, n):
        line = [along(t0 + (t1 - t0) * k / n) for k in range(n + 1)]
        return tube([(x, 0, z) for x, z, _ in line], [r * fat for *_, r in line], M(mat), 24)

    out = [piece(0, 4, 1.0, mats[0], 18), ring((0, 0, 0.02), 0.26, 0.075, M(mats[1])), ball((0.52, 0, 0.18), 0.085, M(mats[1]), detail=24)]
    out += [piece(t, t + 0.3, 1.035, mats[1], 3) for t in (0.75, 1.5, 2.25)]
    obj = put(out, 0, 0, 0)[0]
    obj.scale = (k, k, k)
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]


def outline(w, h, soft=0.35, n=10):
    """A rounded rectangle, half as wide as w and half as high as h, counter-clockwise."""
    r, pts = soft, []
    for cx, cy, a0 in ((1 - r, 1 - r, 0), (r - 1, 1 - r, 90), (r - 1, r - 1, 180), (1 - r, r - 1, 270)):
        pts += [((cx + r * math.cos(math.radians(a0 + 90 * k / n))) * w, (cy + r * math.sin(math.radians(a0 + 90 * k / n))) * h) for k in range(n + 1)]
    # long sides get points in between, so that they can follow a curve
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:] + pts[:1]):
        steps = max(1, math.ceil(max(abs(x1 - x0) / w, abs(y1 - y0) / h) / 0.14))
        out += [(x0 + (x1 - x0) * k / steps, y0 + (y1 - y0) * k / steps) for k in range(steps)]
    return out


def on_skin(skin, middle, u, v, off=0.0):
    """A point on a curved surface, lifted a little off it. `middle` is inside."""
    p, e = Vector(skin(u, v)), 0.01
    normal = (Vector(skin(u + e, v)) - Vector(skin(u - e, v))).cross(Vector(skin(u, v + e)) - Vector(skin(u, v - e))).normalized()
    return p + normal * (off if normal.dot(p - Vector(middle)) > 0 else -off)


def patch(skin, middle, at, size, mat, rim=None, soft=0.35, off=0.01, skew=0.0, thick=0.017):
    """A window or a sticker that follows a curved surface, with a rim round it."""
    line = [(at[0] + x + skew * y, at[1] + y) for x, y in outline(size[0], size[1], soft)]
    n, rings = len(line), 8
    verts = [on_skin(skin, middle, at[0], at[1], off)]
    for k in range(1, rings + 1):
        verts += [on_skin(skin, middle, at[0] + (u - at[0]) * k / rings, at[1] + (v - at[1]) * k / rings, off) for u, v in line]
    faces = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
    faces += [(1 + (k - 1) * n + i, 1 + k * n + i, 1 + k * n + (i + 1) % n, 1 + (k - 1) * n + (i + 1) % n) for k in range(1, rings) for i in range(n)]
    out = solid(verts, faces, mat)
    normal = out.data.polygons[0].normal
    if normal.dot(verts[0] - Vector(middle)) < 0:
        out.data.flip_normals()
    return [out] + ([tube([*verts[-n:], verts[-n]], [thick] * (n + 1), M(rim), 6)] if rim else [])


def wheel(x, y, r=0.31, hub="Chrome", wall="TrimWhite"):
    """Rubber with a white wall, a painted rim and a shiny cap. Faces +Y or -Y, whichever side it is on."""
    s = 1 if y > 0 else -1
    parts = [lathe((0, 0, 0), [(r * 0.5, -0.09), (r * 0.86, -0.095), (r * 0.97, -0.075), (r, -0.04), (r, 0.04), (r * 0.97, 0.075), (r * 0.9, 0.092), (r * 0.64, 0.096), (r * 0.6, 0.08)], "Rubber", 26), lathe((0, 0, 0), [(r * 0.66, 0.098), (r * 0.7, 0.103), (r * 0.8, 0.101), (r * 0.84, 0.095)], wall, 26),
             lathe((0, 0, 0), [(r * 0.62, 0.09), (r * 0.6, 0.1), (r * 0.52, 0.07), (r * 0.34, 0.062), (0, 0.06)], "CarCream", 26), lathe((0, 0, 0), [(r * 0.36, 0.06), (r * 0.34, 0.095), (r * 0.2, 0.125), (0, 0.133)], hub, 26)]
    parts += [ball((math.cos(a) * r * 0.45, math.sin(a) * r * 0.45, 0.068), 0.014, M("Iron"), detail=6) for a in [math.tau * k / 8 for k in range(8)]]
    obj = join(parts)
    pivot(obj, (0, 0, 0))
    obj.rotation_euler = (math.radians(-90 * s), 0, 0)
    obj.location = (x, y - s * 0.1, r)
    select(obj)
    bpy.ops.object.transform_apply()
    return obj


CAR_LONG = 1.5


def car_side(x, a):
    """Skin of the lower body: x along the car, a the angle round it (0 is the left side, 90 the top)."""
    end = max(0.0, 1 - abs(x / CAR_LONG) ** 4.5) ** (1 / 3.2)
    wide = (0.705 - 0.035 * (x / CAR_LONG) ** 2) * (0.35 + 0.65 * end) * min(1, end * 9)
    # round wings over the wheels
    wings = 0.062 * sum(math.exp(-((x - k) / 0.5) ** 4) for k in (-0.9, 0.9))
    # bonnet and boot fall away softly, the bonnet a little longer
    top = 0.36 - 0.07 * max(0, x / CAR_LONG) ** 2.2 - 0.05 * max(0, -x / CAR_LONG) ** 2.2
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    y = math.copysign(abs(c) ** (0.55 if s > 0 else 0.4), c) * (wide + wings * end * max(0.0, 1 - max(0.0, s) ** 1.6 * 1.35))
    z = 0.62 + math.copysign(abs(s) ** (0.72 if s > 0 else 0.4), s) * (top if s > 0 else 0.3) * (0.25 + 0.75 * end) * min(1, end * 9)
    return (x, y, z)


def car_cabin(a, v):
    """Skin of the cabin: a the angle round it (0 is ahead, 90 the left), v goes up the wall to 1 and over the roof to 2."""
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    up = min(v, 1.0)
    long_, wide = 0.99 - 0.36 * up ** 1.25, 0.655 - 0.125 * up ** 1.5
    z = 0.88 + 0.54 * up
    if v > 1:
        k = math.radians(90 * (v - 1))
        long_, wide, z = long_ * math.cos(k) ** 0.62, wide * math.cos(k) ** 0.62, z + 0.135 * math.sin(k)
    return (-0.17 - 0.05 * up + math.copysign(abs(c) ** 0.55, c) * long_, math.copysign(abs(s) ** 0.55, s) * wide, z)


def skinned(skin, us, vs, mat, caps=False):
    """Closed the short way round (u or v runs over 360 degrees first)."""
    n = len(us)
    verts = [skin(u, v) for v in vs for u in us]
    faces = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(vs) - 1) for i in range(n)]
    if caps:
        faces += [tuple(range(n))[::-1], tuple(range((len(vs) - 1) * n, len(vs) * n))]
    return solid(verts, faces, mat, outward=True)


def car(paint_, roof, bumper="Chrome"):
    """A small round town car: real doors, windows with rubber round them, chrome, and wheels in their arches."""
    axles, low, inside = (-0.9, 0.9), (0, 0, 0.6), (-0.2, 0, 1.1)
    xs = [CAR_LONG * math.sin(math.pi / 2 * (i / 24 - 1)) for i in range(49)]
    body = skinned(lambda a, x: car_side(x, a), [360 * i / 72 for i in range(72)], xs, paint_, caps=True)
    for x in axles:  # the arches are cut out, and dark inside
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=0.385, depth=2.2, location=(x, 0, 0.33), rotation=(math.pi / 2, 0, 0))
        cut = bpy.context.object
        cut.data.materials.append(M("Rubber"))
        mod = body.modifiers.new("arch", "BOOLEAN")
        mod.operation, mod.object, mod.solver = "DIFFERENCE", cut, "EXACT"
        select(body)
        bpy.ops.object.modifier_apply(modifier="arch")
        bpy.data.objects.remove(cut)
    bpy.ops.object.shade_auto_smooth()
    out = [body, block((0, 0, 0.5), (2.5, 0.98, 0.34), "Rubber", 0.03), skinned(car_cabin, [360 * i / 72 for i in range(72)], [i / 10 for i in range(11)], paint_), skinned(car_cabin, [360 * i / 72 for i in range(72)], [0.985 + 0.0] + [1 + i / 9 * 0.995 for i in range(10)], roof)]
    skin = lambda a, v: car_cabin(a, v)
    # gutter where the roof begins, glass in every opening, two bright streaks on it
    out.append(tube([on_skin(skin, inside, 360 * i / 60, 1.0, 0.006) for i in range(61)], [0.02] * 61, M(bumper), 7))
    for a, half, skew in ((0, 40, 0), (180, 36, 0)):
        out += patch(skin, inside, (a, 0.53), (half, 0.34), "WindowDark", "Rubber", 0.3)
    out += [p for a in (16, 25) for p in patch(skin, inside, (a, 0.55), (2.6 if a == 16 else 1.2, 0.25), "PaperBlue", None, 0.6, 0.014, 14)]
    for s in (-1, 1):
        out += patch(skin, inside, (s * 73, 0.53), (13.5, 0.32), "WindowDark", "Rubber", 0.35) + patch(skin, inside, (s * 105, 0.53), (13.5, 0.32), "WindowDark", "Rubber", 0.35)
        out += [p for a in (70, 74) for p in patch(skin, inside, (s * a, 0.54), (1.3 if a == 70 else 0.6, 0.22), "PaperBlue", None, 0.6, 0.014, s * -5)]
        # wing mirror on a stalk, wipers
        out += [tube([(0.56, s * 0.58, 0.9), (0.6, s * 0.74, 1.0)], [0.024, 0.02], M(bumper), 8), ball((0.6, s * 0.79, 1.03), (0.055, 0.1, 0.075), M(paint_), detail=28), ball((0.565, s * 0.79, 1.03), (0.03, 0.082, 0.06), M("Zinc"), detail=24)]
        out.append(tube([on_skin(skin, inside, s * 6 - 3, 0.1, 0.02), on_skin(skin, inside, s * 6 + 17, 0.27, 0.024)], [0.011, 0.008], M("Rubber"), 6))
    side = lambda x, a: car_side(x, a)
    for s in (-1, 1):
        flip = (lambda a: a) if s > 0 else (lambda a: 180 - a)
        # the door: a seam all the way round, a handle, a chrome strip along the whole side
        seam = [(x, a) for x, a in [(0.47, 52), (0.475, 20), (0.45, -8), (0.38, -24), (0.2, -30), (-0.2, -30), (-0.33, -27), (-0.4, -10), (-0.42, 20), (-0.42, 52)]]
        out.append(tube([on_skin(side, low, x, flip(a), 0.0) for x, a in seam], [0.0085] * len(seam), M("Rubber"), 6))
        strip = [on_skin(side, low, -1.22 + 2.44 * i / 20, flip(8), 0.004) for i in range(21)]
        out.append(tube(strip, [0.006] + [0.017] * 19 + [0.006], M(bumper), 7))
        h = on_skin(side, low, -0.27, flip(27), 0.03)
        out += [tube([h + Vector((-0.075, 0, 0)), h + Vector((0, s * 0.012, 0.004)), h + Vector((0.075, 0, 0))], [0.015, 0.019, 0.015], M(bumper), 8), ball(on_skin(side, low, -0.27, flip(27), 0.0), (0.075, 0.012, 0.03), M("Rubber"), detail=12)]
        for x in axles:  # a soft lip round each arch, exactly on the skin
            lip = []
            for a in range(0, 181, 10):
                px, pz = x + math.cos(math.radians(a)) * 0.39, 0.335 + math.sin(math.radians(a)) * 0.39
                on = min((car_side(px, k * 0.5 - 85) for k in range(330)), key=lambda p: abs(p[2] - pz))
                lip.append((px, s * (abs(on[1]) - 0.008), pz))
            out.append(tube(lip, [0.026] * len(lip), M(paint_), 9))
            out.append(wheel(x, s * 0.7, 0.31, bumper))
        out.append(tube([(-0.5, s * 0.69, 0.35), (0.5, s * 0.69, 0.35)], [0.03, 0.03], M(bumper), 8))  # sill
        # round lamps in chrome rings, indicators, tail lamps in a ring
        out += [tube([(0.95, s * 0.44, 0.76), (1.15, s * 0.44, 0.755), (1.36, s * 0.44, 0.75), (1.46, s * 0.44, 0.75)], [0.09, 0.15, 0.172, 0.168], M(paint_), 36), tube([(1.44, s * 0.44, 0.75), (1.485, s * 0.44, 0.75)], [0.17, 0.158], M(bumper), 40), ball((1.47, s * 0.44, 0.75), (0.055, 0.137, 0.137), M("TrimWhite"), detail=32)]
        out += [tube([(1.519 - 0.002 * k * k, s * 0.44 + 0.035 * k, 0.75 - 0.09 * math.cos(k * 0.45)), (1.529 - 0.002 * k * k, s * 0.44 + 0.035 * k, 0.75), (1.519 - 0.002 * k * k, s * 0.44 + 0.035 * k, 0.75 + 0.09 * math.cos(k * 0.45))], [0.004] * 3, M("Zinc"), 5) for k in (-2, -1, 0, 1, 2)]
        out += [ball((1.4, s * 0.46, 0.52), (0.05, 0.065, 0.038), M("Orange"), detail=16), tube([(-1.3, s * 0.47, 0.68), (-1.43, s * 0.47, 0.68)], [0.085, 0.08], M(bumper), 22), ball((-1.43, s * 0.47, 0.68), (0.035, 0.066, 0.066), M("TailGlow"), detail=18)]
    # bonnet seam and badge, a wide grille, bumpers with horns, plate, exhaust
    out += [tube([on_skin(side, low, 0.86 + 0.5 * math.sin(math.pi * i / 16) ** 0.35, 40 + 100 * i / 16, 0.0) for i in range(17)], [0.0075] * 17, M("Rubber"), 6), tube([on_skin(side, low, 0.8 + 0.6 * i / 8, 90, 0.004) for i in range(9)], [0.012] * 8 + [0.02], M(bumper), 7)]
    out += [tube([(1.52, y, 0.6), (1.53, y, 0.72)], [0.011, 0.011], M(bumper), 7) for y in [-0.17 + 0.0425 * k for k in range(9)]] + [tube([(1.46, -0.21, z), (1.535, -0.13, z), (1.535, 0.13, z), (1.46, 0.21, z)], [0.017] * 4, M(bumper), 8) for z in (0.59, 0.73)] + [block((1.485, 0, 0.66), (0.06, 0.37, 0.13), "Rubber", 0.01)]
    for way in (-1, 1):
        bar = [(way * (1.2 if abs(y) > 0.7 else 1.62 - 0.36 * abs(y) ** 2.4), y, 0.38) for y in (-0.74, -0.66, -0.5, -0.3, 0, 0.3, 0.5, 0.66, 0.74)]
        out += [tube(bar, [0.045] + [0.055] * 7 + [0.045], M(bumper), 14)] + [tube([(way * 1.63, s * 0.33, 0.29), (way * 1.655, s * 0.33, 0.39), (way * 1.63, s * 0.33, 0.5)], [0.02, 0.036, 0.02], M(bumper), 12) for s in (-1, 1)]
    out += [block((1.665, 0, 0.36), (0.02, 0.44, 0.135), "PaperCream", 0.008), block((-1.665, 0, 0.36), (0.02, 0.44, 0.135), "PaperCream", 0.008), tube([(-1.35, 0.4, 0.25), (-1.66, 0.4, 0.24)], [0.04, 0.045], M("Zinc"), 14), ball((-1.66, 0.4, 0.24), (0.006, 0.034, 0.034), M("Rubber"), detail=12)]
    # aerial, back lid with a handle
    return out + [tube([(0.72, 0.5, 0.9), (0.6, 0.52, 1.75)], [0.01, 0.005], M("Iron"), 6), ball((0.6, 0.52, 1.76), 0.018, M("RedPaint"), detail=10), tube([on_skin(side, low, -0.92 - 0.42 * math.sin(math.pi * i / 16) ** 0.35, 40 + 100 * i / 16, 0.0) for i in range(17)], [0.0075] * 17, M("Rubber"), 6), tube([(-1.47, -0.09, 0.72), (-1.5, 0, 0.72), (-1.47, 0.09, 0.72)], [0.015, 0.02, 0.015], M(bumper), 8)]


def car_snooze():
    """Parked at nine, in bed by ten past: a nightcap, and a parking ticket for the fourth night."""
    out = car("CarPeach", "CarCream") + put(nightcap(1.0), -0.22, 0, 1.53, 0, -4)
    return out + [block((0.62 - 0.015 * i, -0.12 + 0.075 * i, 1.03 + 0.02 * i), (0.19, 0.12, 0.008), ("PaperCream", "PaperPink", "PaperCream", "PaperBlue")[i], 0, (0, 47, 12 * i - 16)) for i in range(4)]


def pickle_skin(x, a):
    """x along the van, a the angle round it (0 is the left side, 90 the top)."""
    t = min(abs(x / 1.65), 1.0)
    r = (0.81 - 0.05 * x / 1.65) * (1 - t ** 3.0) ** (1 / 2.1)
    return (x, math.cos(math.radians(a)) * r, 1.08 + math.sin(math.radians(a)) * r)


def car_pickle():
    """Delivery van of a pickle company that lost its best pickle."""
    inside = (0, 0, 1.08)
    out = [skinned(lambda a, x: pickle_skin(x, a), [360 * i / 96 for i in range(96)], [1.6499 * math.sin(math.pi / 2 * (i / 32 - 1)) for i in range(65)], "CarPickle", caps=True)]
    warts = []
    while len(warts) < 34:
        x, a = rng.uniform(-1.4, 0.42), rng.uniform(40, 140)
        if all(math.hypot(x - u, (a - b) / 72) > 0.17 for u, b, _ in warts):
            warts.append((x, a, rng.uniform(0.05, 0.085)))
    out += [ball(on_skin(pickle_skin, inside, x, a, -0.012), (k * 1.2, k, k * 0.72), M("CarPickle2"), detail=20) for x, a, k in warts]
    # cab: a windscreen and a window in each door
    out += patch(pickle_skin, inside, (1.02, 90), (0.26, 46), "WindowDark", "Rubber", 0.45, 0.012, 0, 0.026) + [tube([on_skin(pickle_skin, inside, 0.72 + 0.56 * i / 6, 90, 0.018) for i in range(7)], [0.016] * 7, M("Rubber"), 10)]
    out += patch(pickle_skin, inside, (1.0, 66), (0.035, 11), "PaperBlue", None, 0.6, 0.02, 0.004) + [block((0, 0, 0.42), (2.7, 1.1, 0.2), "Iron", 0.05)]
    for s in (-1, 1):
        flip = (lambda a: a) if s > 0 else (lambda a: 180 - a)
        out += patch(pickle_skin, inside, (0.78, flip(13)), (0.2, 15), "WindowDark", "Rubber", 0.35, 0.012, 0, 0.018)
        seam = [(0.54, -5), (0.53, -20), (0.56, -38), (0.97, -38), (1.02, -20), (1.02, -5)]
        out += [tube([on_skin(pickle_skin, inside, x, flip(a), 0.002) for x, a in seam], [0.011] * 6, M("Rubber"), 6), tube([on_skin(pickle_skin, inside, 0.58, flip(-12), 0.03), on_skin(pickle_skin, inside, 0.72, flip(-12), 0.03)], [0.018, 0.018], M("Chrome"), 8)]
        # lamps on stalks beside the nose, tail lamps, the oval sign, mudguards
        out += [tube([(1.2, s * 0.42, 0.72), (1.42, s * 0.44, 0.74)], [0.13, 0.145], M("CarPickle"), 24), ring((1.425, s * 0.44, 0.74), 0.135, 0.022, M("Chrome"), (0, 90, 0)), ball((1.41, s * 0.44, 0.74), (0.05, 0.12, 0.12), M("LampGlow"), detail=20), ball((-1.55, s * 0.36, 0.95), (0.08, 0.09, 0.09), M("TailGlow"), detail=14)]
        out += patch(pickle_skin, inside, (-0.42, flip(8)), (0.74, 27), "TrimWhite", "RedPaint", 1.0, 0.016, 0, 0.034)
        for x in (-1.0, 0.72):
            guard = [(x + math.cos(math.radians(a)) * 0.4, s * 0.7, 0.34 + math.sin(math.radians(a)) * 0.4) for a in range(0, 181, 6)]
            out += [tube(guard, [0.03, 0.075, 0.105] + [0.12] * (len(guard) - 6) + [0.105, 0.075, 0.03], M("CarPickle"), 20), wheel(x, s * 0.7, 0.32)]
        out.append(tube([(1.66 - 0.1, s * 0.3, 0.32), (1.68, s * 0.3, 0.42), (1.66 - 0.1, s * 0.3, 0.54)], [0.02, 0.032, 0.02], M("Chrome"), 10))
    out += [tube([(1.36, -0.7, 0.42), (1.58, -0.45, 0.42), (1.62, 0, 0.42), (1.58, 0.45, 0.42), (1.36, 0.7, 0.42)], [0.055] * 5, M("Chrome"), 14), block((1.68, 0, 0.42), (0.02, 0.46, 0.14), "PaperCream", 0.008)] + [tube([(1.555, y, 0.58), (1.575, y, 0.78)], [0.013, 0.013], M("Chrome"), 7) for y in [-0.2 + 0.05 * k for k in range(9)]] + [block((1.48, 0, 0.68), (0.14, 0.5, 0.24), "Rubber", 0.05)]
    # a fork through the roof as an aerial
    out += put([tube([(0, 0, -0.3), (0, 0, 0.75)], [0.035, 0.03], M("Chrome"), 12), tube([(-0.13, 0, 0.84), (-0.09, 0, 0.77), (0, 0, 0.74), (0.09, 0, 0.77), (0.13, 0, 0.84)], [0.024] * 5, M("Chrome"), 10)] + [tube([(x, 0, 0.8), (x, 0, 1.12)], [0.02, 0.01], M("Chrome"), 8) for x in (-0.125, -0.042, 0.042, 0.125)], -0.7, 0.1, 1.85, 0, -16)
    return out


def car_bed():
    """A four-poster with a number plate. Street legal until midnight."""
    w, l = 1.3, 2.7
    out = [block((0, 0, 0.5), (l, w, 0.18), "Wood", 0.04), block((0, 0, 0.72), (l - 0.12, w - 0.08, 0.28), "ClothWhite", 0.1)]
    out += [shell_of([bump((0.32, 0, 0.92), (1.85, w + 0.06, 0.2))] + [ball((0.32 + 0.4 * (i - 2), rng.uniform(-0.3, 0.3), 1.0), (0.3, 0.42, 0.07)) for i in range(5)] + [ball((0.5, 0.0, 1.05), (0.75, 0.25, 0.16))], "ClothNight", 0.04)]
    for i in range(5):  # patchwork
        for s in (-1, 1):
            out.append(block((-0.35 + i * 0.36, s * (w / 2 + 0.035), 0.82), (0.3, 0.03, 0.3), ("ClothSun", "ClothRed", "ClothMint", "ClothPink", "ClothWhite")[(i + s) % 5], 0.01, (0, 0, 0)))
    out += [ball((-0.98, s * 0.3, 1.0), (0.26, 0.32, 0.12), M("ClothPillow"), (0, -18, 0), 16) for s in (-1, 1)] + [block((-0.6, 0, 0.94), (0.24, w + 0.08, 0.1), "ClothWhite", 0.04)]
    for x, h in ((-l / 2 + 0.04, 2.1), (l / 2 - 0.04, 1.95)):
        for s in (-1, 1):
            out += [lathe((x, s * (w / 2 - 0.04), 0.35), [(0.06, 0), (0.07, 0.3), (0.045, 0.45), (0.065, 0.6), (0.04, 0.75), (0.05, h - 0.5), (0.03, h - 0.4)], "Wood", 12), ball((x, s * (w / 2 - 0.04), h + 0.02), 0.07, M("Gold"), detail=12)]
        out += [plate((x, 0, 0.55), [(-w / 2, 0), (w / 2, 0), (w / 2, 0.5)] + [(math.cos(math.radians(a)) * w / 2, 0.5 + math.sin(math.radians(a)) * (0.45 if x < 0 else 0.15)) for a in range(15, 180, 15)] + [(-w / 2, 0.5)], 0.08, "Wood", (0, 0, 90))]
    # striped canopy that sags
    n = 14
    for i in range(n):
        x0, x1 = -l / 2 - 0.1 + i * (l + 0.2) / n, -l / 2 - 0.1 + (i + 1) * (l + 0.2) / n
        def z(x, y): return 2.02 - 0.05 * x + 0.28 * (1 - (2 * y / w) ** 2) - 0.12 * (1 - (2 * x / l) ** 2)
        verts, m = [], 9
        for x in (x0, x1):
            verts += [(x, (j / (m - 1) - 0.5) * (w + 0.1), z(x, (j / (m - 1) - 0.5) * w)) for j in range(m)]
        verts += [((x0 + x1) / 2, s * (w / 2 + 0.06), z(x0, w / 2) - 0.24) for s in (-1, 1)]
        faces = [(j, j + 1, m + j + 1, m + j) for j in range(m - 1)] + [(0, m, 2 * m), (m - 1, 2 * m - 1, 2 * m + 1)]
        out.append(solid(verts, faces + [f[::-1] for f in faces], "ClothSun" if i % 2 else "ClothWhite", smooth=False))
    out += [ball((l / 2 + 0.12, s * 0.45, 0.78), (0.1, 0.13, 0.13), M("Chrome"), detail=14) for s in (-1, 1)] + [ball((l / 2 + 0.18, s * 0.45, 0.78), (0.06, 0.1, 0.1), M("LampGlow"), detail=12) for s in (-1, 1)] + [ball((-l / 2 - 0.06, s * 0.45, 0.62), (0.04, 0.08, 0.08), M("TailGlow"), detail=10) for s in (-1, 1)]
    out += [block((l / 2 + 0.1, 0, 0.5), (0.03, 0.46, 0.14), "PaperCream", 0.01), tube([(-0.25, -0.25, 0.95), (-0.42, -0.25, 1.3)], [0.03, 0.03], M("Iron"), 7), ring((-0.44, -0.25, 1.32), 0.2, 0.03, M("Rubber"), (0, -65, 0))]
    teddy = [ball((-0.92, 0.3, 1.2), (0.13, 0.13, 0.14), M("Bun"), detail=12), ball((-0.94, 0.3, 1.42), (0.12, 0.13, 0.12), M("Bun"), detail=12), ball((-0.83, 0.3, 1.39), (0.05, 0.06, 0.045), M("CarCream"), detail=8), ball((-0.785, 0.3, 1.41), 0.016, M("Rubber"), detail=6)] + [ball((-0.96, 0.3 + s * 0.11, 1.52), 0.05, M("Bun"), detail=8) for s in (-1, 1)] + [ball((-0.835, 0.3 + s * 0.05, 1.45), 0.014, M("Rubber"), detail=6) for s in (-1, 1)]
    return out + teddy + tyres((-0.95, 0.95), 0.62, 0.3, "Gold")


def car_mound():
    """Somebody parked here in November."""
    core = shell_of([ball((0, 0, 0.35), (1.75, 1.05, 0.75)), ball((-0.2, 0, 0.95), (1.0, 0.75, 0.62)), ball((1.5, 0.3, 0.1), (0.8, 0.8, 0.4)), ball((-1.5, -0.3, 0.1), (0.8, 0.7, 0.45))], "Snowy", 0.08)
    out = [core, ball((1.55, -0.38, 0.62), (0.14, 0.17, 0.17), M("LampGlow"), detail=14), ball((1.56, 0.4, 0.6), (0.14, 0.17, 0.17), M("TrimWhite"), detail=14), tube([(-0.9, 0.4, 1.2), (-1.0, 0.42, 2.1), (-1.05, 0.44, 2.5)], [0.02, 0.014, 0.01], M("Iron"), 6), block((-1.03, 0.56, 2.42), (0.02, 0.3, 0.2), "RedPaint", 0.004)]
    out += [tube([(0.55, -0.35, 1.2), (0.8, -0.15, 1.75)], [0.02, 0.02], M("Rubber"), 6), block((0.84, -0.12, 1.85), (0.03, 0.42, 0.28), "Cardboard", 0.008, (8, 0, 0))]
    out += [ball((0.1, s * 1.08, 0.95), (0.05, 0.12, 0.1), M("CarMint"), detail=12) for s in (-1, 1)] + [block((-0.3, -0.97, 0.7), (0.9, 0.12, 0.34), "CarMint", 0.05, (-12, 0, 0)), block((-0.05, -1.05, 0.72), (0.17, 0.05, 0.035), "Chrome", 0.01), ring((0.87, -1.0, 0.3), 0.21, 0.085, M("Rubber"), (90, 0, 0)), ball((0.87, -1.04, 0.3), (0.15, 0.05, 0.15), M("Chrome"), detail=12)]
    return out + [block((1.05 + 0.07 * i, -0.7, 0.84 - 0.05 * i), (0.14, 0.02, 0.1), ("PaperCream", "PaperPink")[i % 2], 0, (-50, 10 * i, 0)) for i in range(3)]


def car_snow():
    """Lies on the roof, the bonnet and the boot of car_snooze."""
    return [shell_of([ball((-0.22, 0, 1.52), (0.62, 0.5, 0.11)), ball((1.0, 0, 0.94), (0.34, 0.46, 0.08)), ball((-1.18, 0, 0.92), (0.2, 0.46, 0.09))], "Snowy", 0.05)]


def kiosk():
    """Open at dawn. The cat reads everything first."""
    n, r = 6, 1.15
    out = [lathe((0, 0, 0), [(r + 0.14, 0), (r + 0.14, 0.14), (r + 0.02, 0.18)], "Stone", 6)]
    for i in range(n):
        a = math.tau * (i + 0.5) / n - math.pi / 2
        deg = math.degrees(a) + 90
        c, s = math.cos(a), math.sin(a)
        half = r * math.cos(math.pi / n)
        wide = 2 * r * math.sin(math.pi / n)
        front_ = i in (5, 0)
        out += [block((c * half, s * half, 0.62), (wide, 0.1, 0.95), "TrimGreen", 0.02, (0, 0, deg))] + [block((c * (half + 0.05), s * (half + 0.05), 0.62), (wide * 0.66, 0.05, 0.6), "Teal", 0.05, (0, 0, deg))]
        if front_:
            out += [pane(0, 0, 1.6, wide - 0.12, 0.95, kind=1)]
            out[-1].rotation_euler.z = math.radians(deg)
            out[-1].location = (c * (half - 0.25), s * (half - 0.25), 0)
            select(out[-1])
            bpy.ops.object.transform_apply()
            out += [block((c * (half + 0.12), s * (half + 0.12), 1.12), (wide + 0.1, 0.4, 0.06), "Wood", 0.015, (0, 0, deg))]
            for k in range(4):
                q = Matrix.Rotation(math.radians(deg), 3, "Z") @ Vector((-0.4 + 0.27 * k, -half - 0.1, 0))
                out += [block((q.x, q.y, 1.16 + 0.015 * j), (0.23, 0.3, 0.016), rng.choice(("PaperCream", "PaperPink", "PaperBlue")), 0, (0, 0, deg + rng.uniform(-8, 8))) for j in range(rng.randint(3, 8))]
        else:
            out += [block((c * half, s * half, 1.6), (wide, 0.08, 1.05), "TrimGreen", 0.02, (0, 0, deg))]
            for j in range(2):
                for k in range(2):
                    q = Matrix.Rotation(math.radians(deg), 3, "Z") @ Vector((-0.25 + 0.5 * k, -half - 0.07, 0))
                    out += [block((q.x, q.y, 1.4 + 0.44 * j), (0.38, 0.02, 0.36), ("PaperCream", "PaperPink", "PaperBlue")[(i + j + k) % 3], 0, (0, rng.uniform(-4, 4), deg)), block((q.x * 1.012, q.y * 1.012, 1.47 + 0.44 * j), (0.28, 0.02, 0.1), "Shadowy", 0, (0, 0, deg))]
        b = math.tau * i / n - math.pi / 2
        out.append(tube([(math.cos(b) * r, math.sin(b) * r, 0.15), (math.cos(b) * r, math.sin(b) * r, 2.25)], [0.07, 0.06], M("Gold"), 8))
    out += [lathe((0, 0, 2.2), [(r + 0.02, 0), (r + 0.42, 0.02), (r + 0.4, 0.1), (r * 0.8, 0.35), (r * 0.5, 0.75), (0.2, 1.0), (0.16, 1.1), (0, 1.12)], "RedPaint", 12)] + [ball((math.cos(math.tau * i / 24) * (r + 0.4), math.sin(math.tau * i / 24) * (r + 0.4), 2.17), 0.07, M("Mustard" if i % 2 else "TrimWhite"), detail=8) for i in range(24)]
    out += put([tube([(-0.62, 0, 0), (0.62, 0, 0)], [0.17, 0.17], M("PaperCream"), 16), ring((-0.2, 0, 0), 0.175, 0.03, M("RedPaint"), (0, 90, 0)), ball((0.62, 0, 0), (0.02, 0.1, 0.1), M("Cardboard"), detail=10)], 0, 0, 3.45, 0, -9)
    out += [block((0, -r - 0.3, 2.42), (1.5, 0.07, 0.36), "TrimWhite", 0.03, (-14, 0, 0))]
    # the reader, his glasses, a pile that never got unpacked
    cat = put(cat_sitting("Ginger"), 0.5, -1.02, 1.15, 0)
    out += cat + [ring((0.5 + s * 0.04, -1.15, 1.585), 0.032, 0.007, M("Iron"), (90, 0, 0)) for s in (-1, 1)] + [block((0.5, -1.27, 1.4), (0.42, 0.012, 0.3), "PaperCream", 0, (-14, 0, 0))]
    for i in range(7):
        out.append(block((-1.35 + rng.uniform(-0.03, 0.03), -0.85, 0.05 + i * 0.09), (0.42, 0.3, 0.085), "PaperCream", 0.01, (0, 0, rng.uniform(-9, 9))))
    return out + [block((-1.35, -0.85, 0.36), (0.44, 0.03, 0.66), "Rope", 0), block((-1.35, -0.85, 0.36), (0.03, 0.32, 0.66), "Rope", 0)]


def hotdog():
    """The dog is hot, the cart is off, both are asleep."""
    out = [block((0, 0, 0.72), (1.5, 0.78, 0.62), "RedPaint", 0.07), block((0, 0, 1.06), (1.62, 0.9, 0.08), "Chrome", 0.025), block((0, -0.4, 0.72), (1.34, 0.04, 0.42), "TrimWhite", 0.03)]
    for s in (-1, 1):
        out += [ring((-0.35, s * 0.46, 0.38), 0.33, 0.045, M("Rubber"), (90, 0, 0)), ball((-0.35, s * 0.47, 0.38), 0.06, M("Gold"), detail=10)] + [tube([(-0.35 + math.cos(a) * 0.32, s * 0.46, 0.38 + math.sin(a) * 0.32), (-0.35 - math.cos(a) * 0.32, s * 0.46, 0.38 - math.sin(a) * 0.32)], [0.012, 0.012], M("Gold"), 5) for a in [math.pi * i / 5 for i in range(5)]]
        out += [tube([(0.62, s * 0.3, 0.45), (0.66, s * 0.3, 0.02)], [0.035, 0.03], M("Iron"), 7)]
    out += [tube([(0.72, -0.3, 0.95), (1.1, -0.3, 1.05), (1.1, 0.3, 1.05), (0.72, 0.3, 0.95)], [0.025] * 4, M("Chrome"), 8)]
    # parasol, half shut for the night
    out += [tube([(-0.55, 0.2, 1.05), (-0.5, 0.2, 3.0)], [0.03, 0.03], M("Wood"), 8)]
    for i in range(12):
        a0, a1 = math.tau * i / 12, math.tau * (i + 1) / 12
        line = [(0.02, 3.02), (0.5, 2.82), (0.95, 2.45), (0.98, 2.3)]
        verts = [(-0.5 + math.cos(a) * r, 0.2 + math.sin(a) * r, z) for r, z in line for a in (a0, a1)]
        faces = [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(3)]
        out.append(solid(verts, faces + [f[::-1] for f in faces], "ClothSun" if i % 2 else "ClothRed", smooth=False))
    # the sausage in bed: a bun, a blanket of mustard, a nightcap
    out += [shell_of([tube([(-0.62, s * 0.17, 1.24), (0, s * 0.2, 1.22), (0.62, s * 0.17, 1.24)], [0.16, 0.19, 0.16]) for s in (-1, 1)] + [bump((0, 0, 1.15), (1.2, 0.4, 0.12))], "Bun", 0.035)]
    out += [tube([(-0.92, 0, 1.42), (-0.5, 0, 1.36), (0.5, 0, 1.36), (0.92, 0, 1.42)], [0.12, 0.165, 0.165, 0.12], M("Sausage"), 18), tube([(-0.35 + 0.11 * i, 0.08 * (1 if i % 2 else -1), 1.515) for i in range(9)], [0.03] * 9, M("Mustard"), 8)]
    out += put(nightcap(0.62, ("ClothMint", "ClothWhite")), -0.86, 0, 1.54, 0, -24)
    for i, m in enumerate(("Mustard", "RedPaint")):  # bottles that lean on each other
        out += put([lathe((0, 0, 0), [(0.07, 0), (0.075, 0.2), (0.03, 0.27), (0.012, 0.36), (0, 0.36)], m, 12)], 0.52 + 0.14 * i, 0.28, 1.1, 0, (6, -8)[i])
    return out + [block((0.3, -0.45, 0.27), (0.74, 0.03, 0.24), "PaperCream", 0.01, (0, 5, 0)), tube([(0.0, -0.43, 0.55), (0.0, -0.45, 0.4)], [0.01, 0.01], M("Rope"), 5), tube([(0.6, -0.43, 0.55), (0.6, -0.45, 0.35)], [0.01, 0.01], M("Rope"), 5), lathe((0.95, 0.35, 0), [(0.2, 0), (0.23, 0.55), (0.24, 0.55)], "Zinc", 14)] + leaves([ball((0.95, 0.35, 0.55), (0.18, 0.18, 0.06), M("PaperCream"), detail=8)], 26, 0.13, ("PaperCream", "PaperPink"))


def bus():
    """Tall, tired and never quite here. Front at +X."""
    l, w, h = 6.4, 2.0, 2.9
    out = [shell_of([block((0, 0, 1.75), (l, w, 2.2), "TrimWhite", 0.32), block((-0.05, 0, 2.72), (l - 0.4, w - 0.2, 0.5), "TrimWhite", 0.24), ball((3.0, 0, 1.15), (0.5, 0.95, 0.55))], "BusTeal", 0.07), block((0, 0, 1.32), (l + 0.08, w + 0.06, 0.16), "CarCream", 0.03), block((0, 0, 0.62), (l - 0.2, w - 0.1, 0.2), "Iron", 0.03)]
    for s in (-1, 1):
        for i in range(5):
            x = -2.45 + i * 1.02
            out += [block((x, s * (w / 2 + 0.0), 2.05), (0.86, 0.05, 0.82), "CarCream", 0.05), block((x, s * (w / 2 + 0.025), 2.05), (0.74, 0.04, 0.7), "WindowGlow" if (i * 2 + s) % 5 else "WindowDark", 0.03)]
        out += [plate((-0.4 - s * 1.02, s * (w / 2 + 0.05), 1.76), [(-0.13, 0), (0.13, 0), (0.11, 0.2), (0.12, 0.3), (0.09, 0.42), (-0.09, 0.42), (-0.12, 0.3), (-0.11, 0.2)], 0.02, "Shadowy")]
        out += [ball((3.4, s * 0.62, 1.12), (0.12, 0.17, 0.17), M("LampGlow"), detail=16), ring((3.4, s * 0.62, 1.12), 0.18, 0.035, M("Chrome"), (0, 90, 0)), tube([(3.0, s * 0.95, 2.2), (3.2, s * 1.25, 2.3)], [0.02, 0.02], M("Iron"), 6), ball((3.2, s * 1.3, 2.15), (0.04, 0.1, 0.2), M("Iron"), detail=12)]
        out += [tube([(3.3, s * 0.35, 1.62 + 0.0), (3.32, s * 0.7, 1.72)], [0.03, 0.03], M("Rubber"), 6)]
    out += [block((3.2, 0, 2.02), (0.12, 1.6, 0.8), "WindowGlow", 0.04), block((3.27, 0, 2.02), (0.04, 0.05, 0.8), "BusTeal", 0.01), block((3.08, 0, 2.72), (0.3, 1.5, 0.36), "Rubber", 0.05), tube([(3.45, -0.5, 0.78), (3.52, 0, 0.72), (3.45, 0.5, 0.78)], [0.035] * 3, M("Rubber"), 8), tube([(3.42, -0.95, 0.55), (3.6, 0, 0.55), (3.42, 0.95, 0.55)], [0.08] * 3, M("Chrome"), 10)]
    out.append(block((-0.6, 0, 3.05), (2.4, 1.3, 0.06), "Iron", 0.01))
    for x, y, m, k in ((-1.2, 0.1, "DoorMustard", 0.5), (-0.4, -0.2, "TrimRed", 0.4), (0.25, 0.15, "Teal", 0.34)):
        out += [block((x, y, 3.08 + k / 2), (0.7, 0.55, k), m, 0.06), block((x, y, 3.08 + k / 2), (0.08, 0.57, k + 0.02), "Wood", 0.01)]
    return out + tyres((-2.1, 2.05), 0.92, 0.46)


def road_block():
    """Two trestles, a lamp and an excuse."""
    out = []
    for i in range(7):
        out.append(block((-1.2 + i * 0.4, -0.02, 0.92), (0.41, 0.06, 0.3), "RedPaint" if i % 2 else "TrimWhite", 0.012))
    for s in (-1, 1):
        out += [tube([(s * 1.1, e * 0.32, 0), (s * 1.1, 0, 1.1)], [0.04, 0.035], M("Wood"), 7) for e in (-1, 1)] + [lathe((s * 1.1, 0, 1.08), [(0.09, 0), (0.11, 0.1), (0.07, 0.2), (0, 0.22)], "LampGlow", 12)]
    return out + [block((0, -0.08, 0.5), (1.3, 0.04, 0.44), "Ghost Paint", 0.015, (0, -4, 0)), tube([(-0.4, -0.05, 0.72), (-0.4, -0.05, 0.8)], [0.012, 0.012], M("Rope"), 5), tube([(0.4, -0.05, 0.68), (0.4, -0.05, 0.8)], [0.012, 0.012], M("Rope"), 5)] + put(cat_sitting("FurDark"), 0.75, 0, 1.07, 0)


def bell_post():
    """Ring once for help, twice for cake. The bell itself is a piece of its own."""
    out = [lathe((0, 0, 0), [(0.34, 0), (0.34, 0.1), (0.2, 0.16), (0.16, 0.3)], "Stone", 14), tube([(0, 0, 0.2), (0.03, 0, 1.4), (0, 0, 2.55)], [0.09, 0.075, 0.07], M("Wood"), 10), tube([(0, 0, 2.3), (0.35, 0, 2.62), (0.62, 0, 2.58)], [0.05, 0.05, 0.04], M("Iron"), 8), tube([(0.02, 0, 1.75), (0.3, 0, 2.2), (0.42, 0, 2.58)], [0.025] * 3, M("Iron"), 6)]
    return out + [ball((0, 0, 2.62), (0.12, 0.12, 0.14), M("Gold"), detail=12), block((-0.02, -0.11, 1.35), (0.5, 0.05, 0.42), "Ghost Paint", 0.02, (0, -5, 0))] + put(umbrella(0.8, "ClothRed"), -0.12, -0.02, 2.2)


def bell():
    """Hangs from the origin."""
    return [lathe((0, 0, -0.5), [(0.27, 0), (0.29, 0.03), (0.22, 0.14), (0.17, 0.3), (0.12, 0.4), (0.04, 0.44), (0.03, 0.5)], "Gold", 26), lathe((0, 0, -0.5), [(0.25, 0.01), (0.19, 0.14), (0.1, 0.36), (0, 0.38)], "Iron", 20), ring((0, 0, -0.39), 0.225, 0.018, M("Gold")), ball((0, 0, -0.52), 0.06, M("Iron"), detail=12), tube([(0, 0, -0.55), (0.02, 0, -0.95), (0, 0, -1.35)], [0.014] * 3, M("Rope"), 6), ball((0, 0, -1.4), (0.05, 0.05, 0.07), M("RedPaint"), detail=10)]


def hoop():
    """A dustbin with ambitions. The ring is at (0, -0.55, 2.35)."""
    out = [tube([(0, 0.1, 0), (0, 0.1, 2.9)], [0.06, 0.05], M("TrimBlue"), 10), block((0, 0, 2.68), (1.2, 0.06, 0.85), "TrimWhite", 0.03), block((0, -0.035, 2.6), (0.46, 0.02, 0.34), "RedPaint", 0.005), block((0, -0.045, 2.6), (0.38, 0.02, 0.26), "TrimWhite", 0.005)]
    out += [ring((0, -0.55, 2.35), 0.36, 0.03, M("Orange")), block((0, -0.12, 2.35), (0.16, 0.2, 0.05), "Orange", 0.01)]
    for i in range(12):
        a, b = math.tau * i / 12, math.tau * (i + 1) / 12
        for u, v in ((a, b), (b, a)):
            out.append(tube([(math.cos(u) * 0.35, -0.55 + math.sin(u) * 0.35, 2.33), (math.cos((u + v) / 2) * 0.29, -0.55 + math.sin((u + v) / 2) * 0.29, 2.13), (math.cos(u) * 0.25, -0.55 + math.sin(u) * 0.25, 1.93)], [0.008] * 3, M("ClothWhite"), 4))
    # the bin below, wide open
    out += [lathe((0, -0.55, 0), [(0.36, 0), (0.43, 0.78), (0.46, 0.8), (0.44, 0.84), (0.4, 0.8), (0.33, 0.08), (0, 0.06)], "Zinc", 26)] + [block((math.cos(math.tau * i / 14) * 0.405, -0.55 + math.sin(math.tau * i / 14) * 0.405, 0.42), (0.03, 0.05, 0.62), "Zinc", 0.008, (0, 0, math.degrees(math.tau * i / 14))) for i in range(14)]
    return out + [ball((0.52, -0.2, 0.1), (0.16, 0.12, 0.1), M("PaperCream"), detail=7), ball((-0.6, -0.75, 0.07), (0.1, 0.1, 0.07), M("PaperPink"), detail=6), block((0, -0.05, 3.2), (0.8, 0.05, 0.26), "TrimBlue", 0.02)]


def patch_on_ball(r):
    """A sticking plaster that follows the ball."""
    out = []
    for tilt in (0.7, -0.7):
        verts = []
        for i in range(9):
            for j in (-1, 0, 1):
                u, v = (i - 4) / 4 * 0.27, j * 0.075
                a, b = 0.79 + u * math.cos(tilt) - v * math.sin(tilt), 0.45 + u * math.sin(tilt) + v * math.cos(tilt)
                k = r + (0.004 if tilt > 0 else 0.001)
                verts.append((math.cos(a) * math.cos(b) * k, math.sin(a) * math.cos(b) * k, math.sin(b) * k))
        out.append(solid(verts, [(i * 3 + j, i * 3 + 3 + j, i * 3 + 4 + j, i * 3 + 1 + j) for i in range(8) for j in range(2)], "PaperCream", outward=False))
    return out


def ball_toy():
    """Panels in four colors, one of them mended."""
    obj = ball((0, 0, 0), 0.27, M("CarCream"), detail=32)
    for i, mat in enumerate(("RedPaint", "TrimBlue", "Mustard")):
        paint(obj, M(mat), lambda x, y, z, i=i: abs(z) < 0.25 and int((math.atan2(y, x) + math.pi) / math.tau * 6) % 6 == i * 2)
    return [obj, ball((0, 0, 0.255), (0.07, 0.07, 0.025), M("RedPaint"), detail=12), *patch_on_ball(0.272)]


def washing():
    """Hangs across a lane, 7 m wide, 4.2 m up. Everything lost its partner."""
    def z(x): return 4.2 - 0.32 * (1 - (x / 3.5) ** 2)
    out = [tube([(x, 0, z(x)) for x in [-3.5 + 0.7 * i for i in range(11)]], [0.012] * 11, M("Rope"), 5)]
    x = -2.9
    for kind, mat in (("shirt", "ClothSun"), ("sock", "ClothRed"), ("johns", "ClothWhite"), ("sheet", "ClothPink"), ("sock", "ClothMint"), ("shorts", "ClothNight"), ("shirt", "ClothMint"), ("sock", "ClothSun")):
        shape = {"shirt": [(-0.28, 0), (-0.1, 0), (0, -0.07), (0.1, 0), (0.28, 0), (0.52, -0.3), (0.38, -0.42), (0.27, -0.28), (0.29, -0.8), (-0.29, -0.8), (-0.27, -0.28), (-0.38, -0.42), (-0.52, -0.3)],
                 "sock": [(-0.09, 0), (0.09, 0), (0.09, -0.34), (0.28, -0.42), (0.28, -0.54), (0.02, -0.56), (-0.09, -0.42)],
                 "johns": [(-0.25, 0), (0.25, 0), (0.27, -0.9), (0.08, -0.9), (0, -0.35), (-0.08, -0.9), (-0.27, -0.9)],
                 "sheet": [(-0.6, 0), (0.6, 0), (0.58, -1.15), (0.2, -1.2), (-0.2, -1.14), (-0.6, -1.2)],
                 "shorts": [(-0.34, 0), (0.34, 0), (0.4, -0.45), (0.06, -0.5), (0, -0.25), (-0.06, -0.5), (-0.4, -0.45)]}[kind]
        half = max(p[0] for p in shape)
        x += half
        out += [plate((x, 0, z(x)), shape, 0.03, mat, (0, rng.uniform(-2, 2), 0))] + [block((x + s * min(half * 0.8, 0.4), 0, z(x)), (0.035, 0.06, 0.11), "Wood", 0.006) for s in (-1, 1)]
        if kind == "shorts":
            out += [ball((x + rng.uniform(-0.28, 0.28), s * 0.016, z(x) - rng.uniform(0.08, 0.36)), (0.045, 0.012, 0.045), M("Petal"), detail=6) for _ in range(5) for s in (-1, 1)]
        x += half + 0.12
    return out


def sentry():
    """Box of the night watch, with everything needed to stay awake: a cushion."""
    out = [block((0, 0.42, 1.15), (1.05, 0.08, 2.3), "TrimBlue", 0.02), block((0, 0, 0.05), (1.15, 1.0, 0.1), "Wood", 0.02)]
    for s in (-1, 1):
        for i in range(6):
            out.append(block((s * 0.5, 0.0, 0.3 + i * 0.36), (0.08, 0.86, 0.36), "TrimBlue" if i % 2 else "TrimWhite", 0.015))
        out.append(ball((s * 0.52, -0.46, 2.32), 0.07, M("Gold"), detail=10))
    out += [lathe((0, 0, 2.3), [(0.82, 0), (0.8, 0.08), (0.5, 0.38), (0.16, 0.72), (0.08, 0.86), (0, 0.88)], "TrimRed", 4)]
    out[-1].rotation_euler.z = math.radians(45)
    return out + [ball((0, 0, 3.24), 0.09, M("Gold"), detail=12), block((0, -0.47, 2.16), (0.95, 0.05, 0.26), "TrimWhite", 0.02), block((0.3, 0.32, 0.95), (0.3, 0.16, 0.04), "Wood", 0.01), lathe((0.3, 0.3, 0.97), [(0.06, 0), (0.07, 0.13), (0.06, 0.13), (0.05, 0.03), (0, 0.03)], "RedPaint", 12)]


def watch_cap():
    """Sits on a head; brim at z = 0, front to -Y."""
    out = [lathe((0, 0, 0), [(0.2, 0), (0.203, 0.04), (0.205, 0.08), (0.222, 0.098), (0.25, 0.118), (0.268, 0.14), (0.272, 0.158), (0.262, 0.178), (0.235, 0.194), (0.18, 0.208), (0.1, 0.217), (0, 0.22)], "TrimBlue", 48), ring((0, 0, 0.15), 0.27, 0.008, M("Gold")),
           lathe((0, 0, 0.0), [(0.204, 0.0), (0.211, 0.006), (0.212, 0.044), (0.205, 0.05)], "Gold", 48), ball((0, 0, 0.222), (0.02, 0.02, 0.01), M("Gold"), detail=12)]
    verts, n = [], 21  # the peak: a curved, shiny half moon
    for low in (0, 0.012):
        for i in range(n):
            a = math.pi * (0.08 + 0.84 * i / (n - 1))
            for k in range(5):
                r = 0.198 + k / 4 * 0.125 * math.sin(a) ** 0.8
                verts.append((math.cos(a) * r, -math.sin(a) * r, 0.02 - low - 0.045 * (k / 4) ** 1.5 * math.sin(a)))
    faces = [(t * n * 5 + i * 5 + k, t * n * 5 + i * 5 + k + 1, t * n * 5 + i * 5 + k + 6, t * n * 5 + i * 5 + k + 5) for t in (0, 1) for i in range(n - 1) for k in range(4)]
    faces += [(i * 5 + 4, i * 5 + 9, n * 5 + i * 5 + 9, n * 5 + i * 5 + 4) for i in range(n - 1)]
    out.append(solid(verts, faces, "Rubber", outward=True))
    star = [(math.sin(math.tau * i / 10) * (0.034 if i % 2 == 0 else 0.016), math.cos(math.tau * i / 10) * (0.034 if i % 2 == 0 else 0.016)) for i in range(10)]
    return out + [plate((0, -0.247, 0.112), star, 0.014, "Gold", (-38, 0, 0)), tube([(math.cos(a) * 0.216, -math.sin(a) * 0.216, 0.03 + 0.018 * math.sin(a)) for a in [math.pi * i / 14 for i in range(15)]], [0.007] * 15, M("Rubber"), 6)] + [ball((s * 0.212, -0.01, 0.03), 0.014, M("Gold"), detail=12) for s in (-1, 1)]


PIECES = {f.__name__: f for f in (car_snooze, car_pickle, car_bed, car_mound, car_snow, kiosk, hotdog, bus, road_block, bell_post, bell, hoop, ball_toy, washing, sentry, watch_cap)}
