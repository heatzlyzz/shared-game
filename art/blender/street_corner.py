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
    out = [tube([(0, 0, 0.0), (0.02, 0, 0.2), (0.14, 0, 0.42), (0.36, 0, 0.44), (0.5, 0, 0.26)], [0.27, 0.23, 0.15, 0.08, 0.04], M(mats[0]), 14), ring((0, 0, 0.02), 0.26, 0.075, M(mats[1])), ball((0.52, 0, 0.18), 0.085, M(mats[1]), detail=12)]
    for i in range(3):
        out.append(ring((0.02 + 0.05 * i * i, 0, 0.14 + 0.1 * i), 0.225 - 0.045 * i, 0.03, M(mats[1]), (0, 18 * i, 0)))
    obj = put(out, 0, 0, 0)[0]
    obj.scale = (k, k, k)
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]


def car(paint_, roof, bumper="Chrome"):
    """Small, round and fast asleep. The lids over the lamps are pieces of their own: car_lid."""
    out = [shell_of([bump((0, 0, 0.62), (2.75, 1.36, 0.5)), ball((0.98, 0, 0.72), (0.52, 0.6, 0.36)), ball((-1.0, 0, 0.7), (0.5, 0.62, 0.38))] + [ball((x, s * 0.56, 0.5), (0.47, 0.22, 0.4)) for x in (-0.87, 0.87) for s in (-1, 1)], paint_)]
    out += [shell_of([bump((-0.18, 0, 1.12), (1.42, 1.1, 0.62), (0, 0, 0)), ball((-0.18, 0, 1.2), (0.85, 0.58, 0.36))], "WindowDark", 0.05), shell_of([ball((-0.2, 0, 1.47), (0.76, 0.57, 0.13)), bump((-0.2, 0, 1.45), (1.05, 0.95, 0.1))], roof, 0.035)]
    for s in (-1, 1):  # pillars, handles, a strip of chrome, mirrors
        out += [tube([(x0, s * 0.62, 0.86), (x1, s * 0.52, 1.44)], [0.05, 0.045], M(paint_), 8) for x0, x1 in ((0.68, 0.42), (-0.2, -0.2), (-1.02, -0.78))]
        out += [tube([(-1.3, s * 0.7, 0.72), (0, s * 0.735, 0.74), (1.3, s * 0.68, 0.72)], [0.022] * 3, M(bumper), 6), block((-0.02, s * 0.73, 0.84), (0.17, 0.05, 0.035), bumper, 0.012), tube([(0.62, s * 0.62, 0.95), (0.62, s * 0.8, 1.02)], [0.018, 0.018], M(bumper), 6), ball((0.6, s * 0.86, 1.04), (0.04, 0.1, 0.08), M(paint_), detail=12), tube([(-0.2, s * 0.722, 0.4), (-0.2, s * 0.722, 0.85)], [0.008, 0.008], M("Rubber"), 4)]
        # headlamps: ribbed glass in a chrome rim, which a lid covers, and an orange indicator below
        out += [ball((1.3, s * 0.4, 0.82), (0.125, 0.185, 0.185), M("Zinc"), detail=22), ring((1.365, s * 0.4, 0.82), 0.15, 0.024, M(bumper), (0, 90, 0)), ball((1.355, s * 0.4, 0.82), (0.07, 0.142, 0.142), M("WindowGlow"), detail=20)]
        out += [tube([(1.4 + 0.018 * math.cos(k * 0.8), s * 0.4 + k * 0.045, 0.82 - 0.115 * math.cos(k * 0.5)), (1.424 - 0.012 * abs(k), s * 0.4 + k * 0.045, 0.82), (1.4 + 0.018 * math.cos(k * 0.8), s * 0.4 + k * 0.045, 0.82 + 0.115 * math.cos(k * 0.5))], [0.006] * 3, M("TrimWhite"), 5) for k in (-2, -1, 0, 1, 2)]
        out += [ball((1.4, s * 0.55, 0.56), (0.04, 0.075, 0.045), M("Orange"), detail=12), ball((-1.45, s * 0.46, 0.72), (0.05, 0.1, 0.1), M("TailGlow"), detail=12)]
    out += [tube([(1.42, -0.66, 0.36), (1.56, -0.3, 0.36), (1.56, 0.3, 0.36), (1.42, 0.66, 0.36)], [0.06] * 4, M(bumper), 10), tube([(-1.42, -0.66, 0.36), (-1.54, -0.3, 0.36), (-1.54, 0.3, 0.36), (-1.42, 0.66, 0.36)], [0.06] * 4, M(bumper), 10)]
    out += [*[tube([(1.47, -0.2, 0.52 + 0.045 * k), (1.505, 0, 0.52 + 0.045 * k), (1.47, 0.2, 0.52 + 0.045 * k)], [0.014] * 3, M(bumper), 6) for k in range(4)], block((1.6, 0, 0.36), (0.03, 0.42, 0.13), "PaperCream", 0.01), tube([(-1.52, 0.35, 0.28), (-1.72, 0.35, 0.27)], [0.05, 0.055], M("Zinc"), 10)]
    return out + tyres((-0.87, 0.87), 0.6)


def car_snooze():
    """Parked at nine, in bed by ten past: a nightcap, a pillow on the bonnet, a parking ticket for the fourth night."""
    out = car("CarPeach", "CarCream") + put(nightcap(1.25), -0.25, 0, 1.56, 0, -6)
    out += [ball((0.95, 0.05, 1.12), (0.3, 0.42, 0.1), M("ClothPillow"), (0, 10, 12), 18)] + [ball((0.95 + a * 0.24, 0.05 + b * 0.36, 1.1 - a * 0.05), (0.07, 0.07, 0.04), M("ClothPillow"), detail=8) for a in (-1, 1) for b in (-1, 1)]
    return out + [block((0.6, -0.25 + 0.07 * i, 1.12 + 0.02 * i), (0.2, 0.12, 0.012), ("PaperCream", "PaperPink", "PaperCream", "PaperBlue")[i], 0, (0, 35, 15 * i - 20)) for i in range(4)]


def car_lid():
    """Covers one lamp of a sleeping car; turned up it is awake. Hinge at the origin."""
    n, verts, faces = 12, [], []
    for j in range(7):
        b = math.pi / 2 * j / 6 * 1.12
        for i in range(n + 1):
            a = math.pi * (i / n - 0.5)
            verts.append((math.cos(b) * math.cos(a) * 0.17, math.sin(a) * 0.205 * math.cos(b) ** 0.6 if j < 6 else 0, 0.205 * math.sin(b) - 0.04))
    faces = [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(6) for i in range(n)]
    out = [solid(verts, faces + [f[::-1] for f in faces], "CarPeach")]
    return out + [tube([(math.cos(a) * 0.172, math.sin(a) * 0.207, -0.045) for a in [math.pi * (i / 8 - 0.5) for i in range(9)]], [0.014] * 9, M("Rubber"), 6)]


def car_pickle():
    """Delivery van of a pickle company that lost its best pickle."""
    prof = [(0, 0), (0.42, 0.05), (0.66, 0.3), (0.78, 0.8), (0.8, 1.6), (0.76, 2.4), (0.62, 2.95), (0.36, 3.25), (0, 3.3)]
    body = lathe((0, 0, 0), prof, "CarPickle", 40)
    body.rotation_euler = (0, math.radians(90), 0)
    body.location = (-1.65, 0, 1.08)
    select(body)
    bpy.ops.object.transform_apply()
    paint(body, M("CarPickle2"), lambda x, y, z: int((math.atan2(z - 1.08, y) + math.pi) / math.tau * 40) % 8 == 0 and abs(x) < 1.35)
    out = [body] + [ball((x, math.cos(a) * 0.79, 1.08 + math.sin(a) * 0.79), rng.uniform(0.04, 0.085), M("CarPickle2"), detail=8) for x, a in [(rng.uniform(-1.3, 0.7), rng.uniform(0.2, 2.9)) for _ in range(70)]]
    out += [shell_of([ball((1.02, 0, 1.3), (0.5, 0.67, 0.36))], "WindowDark", 0.04), tube([(1.44, 0, 0.98), (1.36, 0, 1.4), (0.85, 0, 1.75)], [0.035] * 3, M("CarPickle"), 8), block((0, 0, 0.42), (2.7, 1.1, 0.2), "Iron", 0.05)]
    for s in (-1, 1):
        out += [ball((1.36, s * 0.36, 0.86), (0.13, 0.15, 0.15), M("Chrome"), detail=16), ball((1.44, s * 0.37, 0.86), (0.08, 0.11, 0.11), M("LampGlow"), detail=14), ball((-1.55, s * 0.36, 0.95), (0.08, 0.09, 0.09), M("TailGlow"), detail=12)]
        out += [plate((-0.25, s * 0.83, 1.2), [(x * 0.8, z * 0.42) for x, z in arc(1, 0, 345, 23)], 0.05, "TrimWhite"), plate((-0.25, s * 0.815, 1.2), [(x * 0.86, z * 0.48) for x, z in arc(1, 0, 345, 23)], 0.05, "RedPaint"), ball((0.62, s * 0.8, 0.52), (0.42, 0.14, 0.2), M("CarPickle"), detail=14), ball((-1.0, s * 0.74, 0.52), (0.42, 0.14, 0.2), M("CarPickle"), detail=14)]
    out += [tube([(1.36, -0.6, 0.42), (1.6, 0, 0.42), (1.36, 0.6, 0.42)], [0.065] * 3, M("Chrome"), 10), block((1.67, 0, 0.42), (0.03, 0.46, 0.14), "PaperCream", 0.01), tube([(1.56, -0.2, 0.68), (1.6, 0, 0.62), (1.56, 0.2, 0.68)], [0.02] * 3, M("Rubber"), 6)]
    # a fork through the roof as an aerial, a bent toothpick flag
    out += put([tube([(0, 0, -0.3), (0, 0, 0.75)], [0.035, 0.03], M("Chrome"), 8), block((0, 0, 0.8), (0.3, 0.04, 0.08), "Chrome", 0.015)] + [tube([(x, 0, 0.8), (x, 0, 1.12)], [0.02, 0.012], M("Chrome"), 6) for x in (-0.12, -0.04, 0.04, 0.12)], -0.7, 0.1, 1.85, 0, -16)
    return out + tyres((-1.0, 0.62), 0.68, 0.32)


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
    return [shell_of([ball((-0.25, 0, 1.56), (0.78, 0.6, 0.14)), ball((1.0, 0, 1.03), (0.4, 0.5, 0.1)), ball((-1.12, 0, 1.03), (0.36, 0.52, 0.12))], "Snowy", 0.05)]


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
    for s in (-1, 1):  # face on the left end, looking to -Y and up
        x = -0.72 + s * 0.075
        out += [tube([(x - 0.045, -0.13, 1.44), (x, -0.142, 1.425), (x + 0.045, -0.13, 1.44)], [0.012] * 3, M("Rubber"), 6)]
    out += [ball((-0.72, -0.145, 1.375), (0.03, 0.02, 0.022), M("Rubber"), detail=8)] + put(nightcap(0.62, ("ClothMint", "ClothWhite")), -0.86, 0, 1.54, 0, -24)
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


PIECES = {f.__name__: f for f in (car_snooze, car_lid, car_pickle, car_bed, car_mound, car_snow, kiosk, hotdog, bus, road_block, bell_post, bell, hoop, ball_toy, washing, sentry, watch_cap)}
