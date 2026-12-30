"""Soggy Bottom, the crooked harbor: three homes on the water, four shops, boats, piers and what the sea brought in.

Loaded by street.py. Homes and shops face -Y; z = 0 is the top of the pier, the water is one meter lower. Boats have their waterline at z = 0.
The words on signs are added in Godot: see world/street/harbor_decor.gd.
"""
from street_kit import *
import street_shops as town
import street_alps as alps
from street_shops import F, put, poster, drain, lamp_arm, side_door, crate, cat_sitting, umbrella, sock

COLORS.update({
    "WoodGrey": ((0.47, 0.43, 0.4), 0.9), "WoodWet": ((0.27, 0.22, 0.2), 0.7), "WoodTar": ((0.13, 0.12, 0.14), 0.7), "WoodSand": ((0.68, 0.55, 0.4), 0.85), "WoodSea": ((0.28, 0.5, 0.52), 0.8), "WoodRose": ((0.74, 0.36, 0.32), 0.8), "WoodSun": ((0.87, 0.66, 0.3), 0.8),
    "PickleSkin": ((0.35, 0.56, 0.2), 0.4), "PickleDark": ((0.22, 0.41, 0.15), 0.45), "PickleWart": ((0.5, 0.68, 0.28), 0.4), "PlasterPink": ((0.93, 0.7, 0.58), 0.8),
    "FishBlue": ((0.27, 0.5, 0.66), 0.35), "FishDeep": ((0.17, 0.35, 0.53), 0.35), "FishPale": ((0.86, 0.85, 0.76), 0.4), "FishFin": ((0.93, 0.5, 0.22), 0.5),
    "HullCream": ((0.95, 0.89, 0.76), 0.8), "HullBlue": ((0.2, 0.39, 0.53), 0.6), "HullBlue2": ((0.27, 0.48, 0.62), 0.6), "BandRed": ((0.8, 0.3, 0.24), 0.6),
    "Verdigris": ((0.4, 0.66, 0.58), 0.55), "VerdigrisPale": ((0.72, 0.88, 0.8), 0.5),
    "Barnacle": ((0.72, 0.7, 0.63), 0.95), "Weed": ((0.2, 0.36, 0.2), 0.8), "Rust": ((0.6, 0.29, 0.14), 0.9), "Octopus": ((0.83, 0.36, 0.45), 0.45), "Worm": ((0.93, 0.5, 0.5), 0.5), "Chips": ((0.97, 0.77, 0.3), 0.75), "IceWhite": ((0.8, 0.9, 0.96), 0.3),
})


def use(lent):
    globals().update({name: lent[name] for name in ("chimney", "window", "gable", "lantern")})


# --- how things are built down here ---

def hull(length, width, top, keel, mats, rise=0.5, blunt=5.0, strakes=8, inside="WoodSand"):
    """A boat of overlapping boards; the bow is at +X. mats go from the keel up."""
    out, n = [], 28

    def rim(t):
        return top + rise * t * t * (1.6 if t > 0 else 0.6)

    def spot(s, t, u, push=0.0):
        wide = width / 2 * (1 - abs(t) ** (2.3 if t > 0 else blunt)) + 0.04
        return (length / 2 * t * (0.85 + 0.15 * u), s * (wide * math.sin(max(u, 0.02) * math.pi / 2) ** 0.62 + push), keel + (rim(t) - keel) * u)
    for s in (-1, 1):
        for j in range(strakes):
            verts, faces = [], []
            for i in range(n + 1):
                t = i / n * 2 - 1
                verts += [spot(s, t, j / strakes, 0.0), spot(s, t, j / strakes, 0.055), spot(s, t, (j + 1) / strakes, 0.012)]
            for i in range(n):
                for k in (0, 1):
                    face = (i * 3 + k, i * 3 + 3 + k, i * 3 + 4 + k, i * 3 + 1 + k)
                    faces.append(face if s < 0 else face[::-1])
            out.append(solid(verts, faces, mats[j * len(mats) // strakes]))
        verts, faces = [], []
        for i in range(n + 1):
            t = i / n * 2 - 1
            verts += [spot(s, t, 1.0, -0.03), spot(s, t, 0.45, -0.1)]
        for i in range(n):
            face = (i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2)
            faces += [face, face[::-1]]
        out.append(solid(verts, faces, inside))
        line = [spot(s, i / 12 * 2 - 1, 1.0) for i in range(13)]
        out.append(tube(line, [0.075] * 13, M("WoodSand"), 8))
    out.append(block((-length / 2 + 0.05, 0, (rim(-1) + keel) / 2 + 0.1), (0.14, width * 0.4, rim(-1) - keel - 0.3), mats[-1], 0.03))
    out.append(tube([(length / 2 * 0.86, 0, keel + 0.05), (length / 2 * 0.95, 0, (rim(1) + keel) / 2), (length / 2 + 0.06, 0, rim(1) + 0.18)], [0.09, 0.1, 0.11], M("WoodSand"), 8))
    return out


def tyre(at, r=0.34, turn=(90, 0, 0)):
    """Hangs on a rope so that nothing scratches."""
    return [ring(at, r, r * 0.34, M("Rubber"), turn), tube([(at[0], at[1], at[2] + r), (at[0], at[1] * 0.98, at[2] + r + 0.55)], [0.018, 0.018], M("Rope"), 5)]


def buoy_ring(at, r=0.34):
    out = [ring(at, r, r * 0.27, M("TrimWhite"), (90, 0, 0))]
    return out + [block((at[0] + math.cos(math.radians(a)) * r, at[1], at[2] + math.sin(math.radians(a)) * r), (r * 0.36, r * 0.6, r * 0.6), "RedPaint", 0.05, (0, -a, 0)) for a in (45, 135, 225, 315)]


def boards(x, y, z, w, h, mats, step=0.3, side=0, gaps=0.02, crooked=0.6):
    """Upright boards on a wall, each cut by somebody else."""
    n = max(1, round(w / step))
    out = []
    for i in range(n):
        low, high = rng.uniform(0, 0.05), rng.uniform(-0.03, 0.03)
        out.append(block((-w / 2 + (i + 0.5) * w / n, 0, h / 2 + (high - low) / 2), (w / n - gaps, 0.07, h + low + high), rng.choice(mats), 0.012, (0, rng.uniform(-crooked, crooked), 0)))
    return put(out, x, y, z, side)


def tin_roof(w, d, z, rise, mats, over=0.35, y=0.0):
    """Curved corrugated sheets, patched."""
    out, n = [], round((w + 2 * over) / 0.75)
    for i in range(n):
        x0, wide = -w / 2 - over + i * (w + 2 * over) / n, (w + 2 * over) / n + 0.04
        lift, verts, faces, m, k = rng.uniform(0, 0.03), [], [], 16, 10
        for a in range(m + 1):
            t = a / m * 2 - 1
            for b in range(k + 1):
                verts.append((x0 + wide * b / k, y + t * (d / 2 + over), z + rise * math.cos(t * 1.25) - rise * 0.31 + lift + 0.022 * math.cos(b * math.pi)))
        for a in range(m):
            for b in range(k):
                face = (a * (k + 1) + b, a * (k + 1) + b + 1, (a + 1) * (k + 1) + b + 1, (a + 1) * (k + 1) + b)
                faces += [face, face[::-1]]
        out.append(solid(verts, faces, rng.choice(mats)))
    return out


def legs(xs, ys, low=-1.9, mat="WoodWet", top=0.0):
    """Posts under a house on the water, with weed and barnacles as high as the tide comes."""
    out = []
    for x in xs:
        for y in ys:
            out += [tube([(x + rng.uniform(-0.08, 0.08), y, low), (x, y, top)], [0.17, 0.15], M(mat), 10), drum((x, y, -1.02), 0.185, 0.3, "Weed", 0.165, 12)]
            out += [ball((x + math.cos(a) * 0.17, y + math.sin(a) * 0.17, rng.uniform(-0.95, -0.5)), (0.045, 0.045, 0.035), M("Barnacle"), detail=6) for a in [rng.random() * 6.28 for _ in range(7)]]
    return out


def fish(length, mats=("FishBlue", "FishPale"), at=(0, 0, 0), turn=0.0, tilt=0.0):
    """A small fish lying along X, surprised by all this."""
    r = length * 0.17
    out = [lathe((0, 0, 0), [(0, 0), (r * 0.26, length * 0.012), (r * 0.5, length * 0.045), (r * 0.76, length * 0.11), (r * 0.94, length * 0.2), (r, length * 0.3), (r * 0.96, length * 0.42), (r * 0.8, length * 0.55), (r * 0.52, length * 0.69), (r * 0.27, length * 0.8), (r * 0.2, length * 0.85)], mats[0], 14 if length < 0.7 else 26)]
    out[0].rotation_euler = (0, math.radians(90), 0)
    out[0].scale = (1.0, 0.62, 1.0)
    select(out[0])
    bpy.ops.object.transform_apply(location=False)
    paint(out[0], M(mats[1]), lambda x, y, z: z < -r * 0.25)
    out += [plate((length * 0.8, 0, 0), [(0, -0.03 * length), (length * 0.2, -0.15 * length), (length * 0.14, 0), (length * 0.2, 0.15 * length), (0, 0.03 * length)], r * 0.12, "FishFin"), plate((length * 0.36, 0, r * 0.8), [(-0.1 * length, 0), (0.14 * length, 0), (0.12 * length, 0.09 * length)], r * 0.12, "FishFin")]
    for s in (-1, 1):
        if length > 0.7:  # a big one has scales, gills, a mouth and fins at its sides
            for row in range(5):
                for k in range(5 - row % 2):
                    x, z = length * (0.34 + 0.075 * k + 0.037 * (row % 2)), r * (0.62 - 0.22 * row)
                    wide = r * (0.98 if x < length * 0.45 else 0.98 - (x / length - 0.45) * 1.75)
                    if abs(z) < wide * 0.9:
                        out.append(ball((x, s * 0.62 * math.sqrt(wide * wide - z * z), z), (length * 0.036, r * 0.05, r * 0.13), M("FishDeep" if z > -0.2 * r else mats[1]), (0, 0, s * -8), 10))
            out += [tube([(length * 0.235, s * r * 0.3, r * 0.8), (length * 0.262, s * r * 0.6, 0), (length * 0.235, s * r * 0.36, -r * 0.7)], [r * 0.035, r * 0.05, r * 0.03], M("FishDeep"), 6), tube([(0, 0, -r * 0.12), (length * 0.04, s * r * 0.27, -r * 0.16), (length * 0.075, s * r * 0.4, -r * 0.1)], [r * 0.04] * 3, M("FishDeep"), 6)]
            out.append(plate((length * 0.29, s * r * 0.68, -r * 0.3), [(0, -r * 0.1), (length * 0.14, -r * 0.5), (length * 0.16, -r * 0.18), (length * 0.13, r * 0.08), (0, r * 0.1)], r * 0.1, "FishFin", (0, 0, s * 22)))
        out += [ball((length * 0.13, s * r * 0.42, r * 0.3), (r * 0.24, r * 0.14, r * 0.24), M("Feather"), detail=8), ball((length * 0.12, s * r * 0.54, r * 0.3), (r * 0.11, r * 0.06, r * 0.11), M("Rubber"), detail=6)]
    return put(out, *at, turn / 90, tilt)


def net(points, step=0.24, sag=0.0, mat="Rope", r=0.009):
    """Net between four corners: a, b along the top, c, d below them."""
    a, b, c, d = [Vector(p) for p in points]
    nu, nv = max(2, round((b - a).length / step)), max(2, round((c - a).length / step))

    def at(u, v):
        p = a.lerp(b, u).lerp(c.lerp(d, u), v)
        return p + Vector((0, 0, -sag * 4 * u * (1 - u) * (0.4 + 0.6 * v))) + Vector((0, 0.05 * math.sin(u * 17 + v * 5), 0))
    out = []
    for i in range(nu + 1):
        out.append(tube([at(i / nu, k / 4) for k in range(5)], [r] * 5, M(mat), 4))
    for j in range(nv + 1):
        out.append(tube([at(k / 6, j / nv) for k in range(7)], [r * (2.2 if j in (0, nv) else 1)] * 7, M(mat), 4))
    return out + [ball(at((i + 0.5) / 5, 0), 0.07, M(("FishFin", "TrimWhite")[i % 2]), detail=10) for i in range(5)]


def gull(mat="Feather", wings=True, k=1.0):
    """Sits facing -Y and has already seen your sandwich."""
    out = [melt([ball((0, 0.06, 0.2), (0.13, 0.22, 0.13), rotation=(-12, 0, 0)), ball((0, -0.13, 0.36), (0.085, 0.09, 0.085)), tube([(0, -0.04, 0.24), (0, -0.12, 0.34)], [0.1, 0.075])], M(mat), 0.016, 4, 0.5)]
    out += [tube([(0, -0.2, 0.355), (0, -0.29, 0.35), (0, -0.335, 0.315)], [0.032, 0.026, 0.008], M("Mustard"), 8), ball((0, -0.315, 0.325), (0.012, 0.014, 0.012), M("RedPaint"), detail=6), plate((0, 0.32, 0.17), [(-0.07, -0.01), (0.07, -0.01), (0.05, 0.015), (-0.05, 0.015)], 0.2, "FurDark", (-10, 0, 0))]
    for s in (-1, 1):
        out += [ball((s * 0.055, -0.185, 0.385), (0.022, 0.016, 0.026), M("TrimWhite"), detail=8), ball((s * 0.06, -0.2, 0.383), 0.009, M("Rubber"), detail=6), block((s * 0.056, -0.19, 0.412), (0.05, 0.03, 0.012), "Fur", 0.003, (0, s * 22, 0))]
        if wings:  # folded: a shoulder, then rows of feathers that get longer and darker
            out += [ball((s * 0.108, 0.04, 0.235), (0.042, 0.13, 0.085), M("Fur"), (-14, s * -8, 0), 18)]
            for row in range(3):
                for q in range(4):
                    out.append(ball((s * (0.132 - 0.012 * q - 0.004 * row), 0.05 + 0.052 * q + 0.02 * row, 0.268 - 0.036 * row - 0.012 * q), (0.011, 0.062 + 0.012 * row, 0.024), M("Fur" if q + row < 5 else "FurDark"), (-16, 0, s * 12), 12))
            out += [ball((s * (0.07 - 0.008 * q), 0.29 + 0.022 * q, 0.205 - 0.012 * q), (0.011, 0.11, 0.018), M("FurDark"), (-8, 0, s * 14), 10) for q in range(3)]
            out += [tube([(s * 0.05, -0.0, 0.012), (s * 0.05 + t * 0.032, -0.082, 0.007)], [0.009, 0.006], M("Orange"), 5) for t in (-1, 0, 1)]
            out += [tube([(s * 0.05, 0.03, 0.1), (s * 0.05, 0.01, 0.0)], [0.012, 0.012], M("Orange"), 6), block((s * 0.05, -0.03, 0.006), (0.07, 0.1, 0.012), "Orange", 0.004)]
        else:
            out += [tube([(s * 0.05, 0.12, 0.1), (s * 0.05, 0.3, 0.07)], [0.012, 0.012], M("Orange"), 6)]
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.scale = (k, k, k)
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]


def gull_body():
    return gull(wings=False, k=1.25)


def gull_wing():
    """Spread wing along +X, hinged at the origin."""
    rows = [(0, -0.12, 0.16, 0), (0.25, -0.17, 0.14, 0.035), (0.5, -0.13, 0.13, 0.04), (0.78, -0.02, 0.15, 0.0), (1.02, 0.12, 0.2, -0.05)]
    verts, faces, names = [], [], []
    for x, y0, y1, z in rows:
        verts += [(x, y0, z), (x, (y0 + y1) / 2, z + 0.028), (x, y1, z - 0.008), (x, (y0 + y1) / 2, z - 0.004)]
    for i in range(4):
        for k in range(4):
            a, b = i * 4 + k, i * 4 + (k + 1) % 4
            faces.append((a, a + 4, b + 4, b))
            names.append("FurDark" if i == 3 else "Fur" if k < 2 else "Feather")
    out = [solid(verts, faces, names, outward=True)]
    return out + [plate((0.1 + i * 0.105, 0.13 + 0.012 * i, 0.02 - 0.004 * i), [(-0.05, 0), (0.05, 0), (0.04, 0.02), (-0.04, 0.02)], 0.16, "FurDark" if i > 6 else "Feather") for i in range(9)]


def gull_sit():
    return gull(k=1.25)


# --- the three homes ---

def houseboat():
    """Two crooked cabins on a hull that is mostly patches. A duck looks where it is going."""
    out = hull(11.0, 5.0, 0.12, -1.9, ("Rust", "Rust", "TrimWhite", "HullBlue", "HullBlue", "BandRed", "WoodSun"), 0.55, 6.0, 9)
    out += [block((-0.3, 0, 0.05), (9.4, 4.2, 0.12), "WoodGrey", 0.02)] + [block((-0.3, -2.05 + i * 0.3, 0.12), (9.3, 0.27, 0.05), rng.choice(("WoodGrey", "WoodSand")), 0.012) for i in range(14)]
    # lower cabin
    w, d, h, f = 7.0, 3.5, 2.75, -1.75
    out += [block((-0.6, 0, 0.14 + h / 2), (w - 0.1, d - 0.1, h), "HullCream", 0)]
    for s, y in ((0, f), (2, -f)):
        out += boards(-0.6, y, 0.14, w, h, ("HullCream", "HullCream", "White"), 0.29, s)
    for s in (-1, 1):
        out += boards(-0.6 + s * w / 2, 0, 0.14, d, h, ("HullCream", "HullCream", "White"), 0.29, s)
        out += [block((-0.6 + s * w / 2, e * d / 2, 0.14 + h / 2), (0.17, 0.17, h + 0.05), "Trim", 0.03) for e in (-1, 1)]
    out += [block((0, f - 0.05, 1.3), (1.35, 0.16, 2.4), "Trim", 0.03), block((0, f - 0.12, 1.25), (1.08, 0.1, 2.16), "DoorTeal", 0.03), ring((0, f - 0.18, 1.72), 0.27, 0.05, M("Gold"), (90, 0, 0)), ball((0, f - 0.165, 1.72), (0.26, 0.02, 0.26), M("WindowGlow"), detail=20), ball((0.4, f - 0.2, 1.15), 0.05, M("Gold"), detail=10)]
    out += [block((0, f - 0.5, 0.18), (1.1, 0.6, 0.05), "Rope", 0.015), block((0, -2.7, 0.03), (1.5, 1.7, 0.09), "WoodSand", 0.02, (2, 0, 1))] + [block((0, -2.2 - i * 0.26, 0.09 - i * 0.008), (1.4, 0.05, 0.04), "WoodWet", 0.01) for i in range(5)]
    for x in (-2.7, 1.75):
        out += window(x, f, 1.72, 1.0, 0.95, "DoorTeal", curtain="CurtainCream")
    out += window(-0.6 + w / 2, 0.1, 1.72, 0.9, 0.95, None, box=False, side=1, curtain="CurtainBlue") + window(-0.6 - w / 2, 0.1, 1.72, 0.9, 0.95, None, box=False, side=-1, curtain="CurtainRed")
    out += put(tin_roof(w, d, 0, 0.75, ("HullBlue", "HullBlue", "HullBlue2", "Zinc"), 0.32), -0.6, 0, 2.98)
    # the wheelhouse on top never quite lined up
    up = [block((0, 0, 0.95), (2.7, 2.1, 1.9), "WoodSun", 0)] + boards(0, -1.05, 0, 2.7, 1.9, ("WoodSun", "Cream"), 0.27) + boards(0, 1.05, 0, 2.7, 1.9, ("WoodSun", "Cream"), 0.27, 2)
    for s in (-1, 1):
        up += boards(s * 1.35, 0, 0, 2.1, 1.9, ("WoodSun", "Cream"), 0.27, s) + [block((s * 1.35, e * 1.05, 0.95), (0.14, 0.14, 1.95), "Trim", 0.02) for e in (-1, 1)]
        up += window(s * 1.35, 0, 1.05, 0.8, 0.8, None, box=False, side=s, curtain="CurtainCream")
    up += window(-0.62, -1.05, 1.08, 0.85, 0.85, None, curtain="CurtainRed") + window(0.62, -1.05, 1.08, 0.85, 0.85, None, curtain="CurtainRed")
    up += put(tin_roof(2.7, 2.1, 0, 0.55, ("Teal", "Teal", "Zinc"), 0.28), 0, 0, 2.08) + put(wheel(0.45), 0, -1.16, 2.05, 0, 14)
    out += put(up, -2.0, 0.1, 3.38, 0, -4)
    out += chimney(1.9, 0.5, 3.4, 1.25)
    # the mast with washing for a flag
    out += [tube([(3.65, 0.2, 0.1), (3.75, 0.2, 3.0), (3.95, 0.2, 6.2)], [0.1, 0.085, 0.05], M("WoodSand"), 10), tube([(3.92, 0.2, 5.6), (1.6, 0.15, 5.2), (-0.7, 0.1, 5.25)], [0.014] * 3, M("Rope"), 5), tube([(3.95, 0.2, 6.1), (5.3, 0, 1.15)], [0.014, 0.014], M("Rope"), 5), ball((3.96, 0.2, 6.25), 0.09, M("Gold"), detail=10)]
    out += put(longjohns("ClothRed"), 1.35, 0.15, 5.2) + put(sock(0.5, "Teal", "Mustard"), 2.45, 0.17, 5.33) + put(sock(0.5, "Teal", "Mustard"), 2.75, 0.17, 5.37) + put(longjohns("ClothWhite", 0.62), 0.25, 0.12, 5.2)
    # figurehead: a bath duck with a captain's hat
    out += put(duck(), 5.45, 0, 0.95, 1)
    for x in (-4.0, -2.2, 2.6):
        out += tyre((x, -2.62, -0.45))
    out += [block((x, -2.5, z), (k, 0.05, 0.34), m, 0.02, (0, t, 0)) for x, z, k, m, t in ((-3.1, -0.15, 0.7, "WoodSand", 5), (1.5, -0.2, 0.55, "Steel", -7), (3.3, 0.02, 0.6, "HullCream", 11))]
    out += buoy_ring((-3.75, f - 0.14, 2.35), 0.3) + put(lamp_arm(), 0.95, f - 0.05, 2.35)
    for x, m in ((-1.5, "Petal"), (1.0, "Violet")):  # tubs of flowers, a gnome on holiday
        out += [lathe((x, -1.75 - 0.42, 0.14), [(0.2, 0), (0.26, 0.3), (0.23, 0.3)], "Teal", 14)] + flower_heap((x, -2.17, 0.42), (0.45, 0.4, 0.2), 9, 0.08, (m, "Feather"))
    out += [lathe((3.3, -1.2, 0.14), [(0.2, 0), (0.21, 0.32), (0.14, 0.46)], "SignBlue", 14), ball((3.3, -1.2, 0.72), (0.15, 0.14, 0.15), M("Skin"), detail=14), lathe((3.3, -1.2, 0.82), [(0.17, 0), (0.1, 0.18), (0, 0.38)], "RedPaint", 12), ball((3.3, -1.31, 0.62), (0.13, 0.08, 0.14), M("Feather"), detail=12), block((3.3, -1.33, 0.75), (0.24, 0.08, 0.1), "Mustard", 0.03), block((3.3, -1.375, 0.75), (0.19, 0.02, 0.06), "Glass", 0.01), tube([(3.45, -1.28, 0.66), (3.49, -1.24, 0.85), (3.49, -1.22, 1.12)], [0.02] * 3, M("Orange"), 6)]
    return out


def wheel(r):
    out = [ring((0, 0, 0), r, r * 0.12, M("Wood"), (90, 0, 0)), ring((0, 0, 0), r * 0.3, r * 0.12, M("Gold"), (90, 0, 0))]
    for i in range(8):
        a = math.tau * i / 8
        out.append(tube([(math.cos(a) * k * r, 0, math.sin(a) * k * r) for k in (0.28, 1.0, 1.42)], [r * 0.06, r * 0.06, r * 0.09], M("Wood"), 7))
    return out


def longjohns(mat, k=0.8):
    """On the line since spring."""
    side = [(-0.24, 0), (0.24, 0), (0.3, -0.1), (0.52, -0.42), (0.42, -0.5), (0.25, -0.28), (0.24, -0.62), (0.3, -1.3), (0.12, -1.32), (0.02, -0.72), (-0.03, -0.72), (-0.16, -1.28), (-0.33, -1.24), (-0.24, -0.6), (-0.25, -0.28), (-0.44, -0.46), (-0.53, -0.38), (-0.3, -0.1)]
    return [plate((0, 0, 0), [(x * k, z * k) for x, z in side], 0.05, mat)] + [ball((0, -0.03, (-0.12 - 0.12 * i) * k), 0.02, M("Feather"), detail=6) for i in range(4)] + [block((s * 0.2 * k, 0, 0.03), (0.03, 0.05, 0.1), "WoodSand", 0.006) for s in (-1, 1)]


def duck():
    """Facing -Y."""
    out = [melt([ball((0, 0.05, 0.3), (0.42, 0.52, 0.33)), ball((0, -0.22, 0.78), (0.29, 0.29, 0.28)), ball((0, 0.52, 0.48), (0.16, 0.2, 0.12), rotation=(30, 0, 0))], M("Plastic Yellow"), 0.03, 5, 0.5)]
    out += [ball((0, -0.52, 0.72), (0.16, 0.15, 0.05), M("Orange"), detail=14), ball((0, -0.5, 0.67), (0.13, 0.12, 0.04), M("Orange"), detail=14)]
    for s in (-1, 1):
        out += [ball((s * 0.13, -0.45, 0.86), (0.055, 0.04, 0.07), M("Feather"), detail=10), ball((s * 0.125, -0.485, 0.855), (0.028, 0.02, 0.036), M("Rubber"), detail=8), ball((s * 0.4, 0.1, 0.36), (0.07, 0.28, 0.17), M("Plastic Yellow"), (-14, 0, 0), 14)]
    return out + [lathe((0, -0.18, 0.98), [(0.25, 0), (0.25, 0.09), (0.33, 0.16), (0.3, 0.22), (0, 0.24)], "SignBlue", 22), ball((0, -0.38, 0.99), (0.22, 0.13, 0.03), M("Rubber"), detail=14), ball((0, -0.43, 1.07), (0.05, 0.02, 0.05), M("Gold"), detail=8)]


def fishhouse():
    """A restaurant that is the dish of the day; the family lives in the belly."""
    w, h = 8.6, 5.3

    def dishes(x, wide):
        out = []
        for i in range(3):
            cx = x + (i - 1) * wide * 0.31
            out += [lathe((cx, F - 0.26, 0.62), [(0.02, 0), (0.26, 0.03), (0.3, 0.07), (0.24, 0.06), (0, 0.05)], "TrimWhite", 20)] + fish(0.5, at=(cx - 0.24, F - 0.27, 0.77), tilt=rng.uniform(-8, 8)) + [ball((cx + 0.15, F - 0.42, 0.72), (0.07, 0.04, 0.05), M("Mustard"), detail=8)]
        out += [tube([(x - wide * 0.4, F - 0.2, 2.25), (x, F - 0.2, 2.13), (x + wide * 0.4, F - 0.2, 2.25)], [0.012] * 3, M("Rope"), 5)]
        for i in range(4):  # dried fish, tail up
            out += fish(0.5, ("FishFin", "FishPale"), (x + (i - 1.5) * wide * 0.2, F - 0.2, 1.66), 0, -90)
        return out
    out = [block((0, 0, h / 2), (w - 0.08, 5.92, h), "WoodSea", 0)]
    for s in (-1, 1):
        out += boards(s * w / 2, 0, 0.05, 6.0, h - 0.1, ("WoodSea", "WoodSea", "Teal"), 0.33, s) + [block((s * (w / 2 + 0.01), e * 3.0, h / 2), (0.2, 0.2, h), "Trim", 0.03) for e in (-1, 1)]
    out += boards(0, 3.0, 0.05, w, h - 0.1, ("WoodSea", "WoodSea", "Teal"), 0.33, 2) + boards(0, F, 3.5, w, h - 3.55, ("WoodSea", "WoodSea", "Teal"), 0.33)
    out += town.front(w, "WoodRose", "TrimRed", "DoorBlue", (dishes, dishes)) + [block((0, -0.35, -0.12), (w + 0.9, 7.5, 0.22), "WoodWet", 0.03)] + legs((-4.0, -1.4, 1.4, 4.0), (-3.4, 0, 3.0))
    for i, x in enumerate((-3.0, 0, 3.0)):
        out += window(x, F, 4.5, 1.05, 1.05, "WoodRose", lit=i != 1, box=i != 1, curtain=("CurtainRed", None, "CurtainCream")[i])
    # the fish: nose to the left, scales like shingles
    z0, long = h - 0.25, 12.4

    def size(t):
        """Half width and height of the body, from the nose (0) to the root of the tail (1)."""
        k = math.sin(math.pi * min(1.0, t * 0.92 + 0.07) ** 0.72)
        return 0.35 + 3.3 * k ** 0.75, 0.25 + 2.75 * k ** 0.85

    def skin(t, a, up=0.0):
        half, tall = size(t)
        return Vector((-long / 2 - 0.2 + t * long, -math.cos(a) * (half + up), z0 + math.sin(a) * (tall + up) + 0.35 * t * t))
    n, m, verts, faces, names = 44, 26, [], [], []
    for i in range(n + 1):
        for j in range(m + 1):
            verts.append(skin(i / n, -0.12 + (math.pi + 0.24) * j / m))
    for i in range(n):
        for j in range(m):
            a = i * (m + 1) + j
            faces.append((a, a + 1, a + m + 2, a + m + 1)[::-1])
            names.append("FishBlue" if i < 13 else "FishDeep")
    out.append(solid(verts, faces, names))
    out.append(solid([skin(i / 20, a) for a in (0, math.pi) for i in range(21)], [f for i in range(20) for f in ((i, i + 1, i + 22, i + 21), (i + 21, i + 22, i + 1, i))], "WoodWet"))
    verts, faces, names, rows = [], [], [], 21
    for i in range(rows):
        t = 0.3 + 0.68 * i / rows
        around = 19
        for j in range(around + i % 2):
            a = math.pi * (j + 0.5 - (i % 2) * 0.5) / around
            c, along, up = skin(t, a, 0.05), skin(t + 0.055, a, 0.1), rng.uniform(0, 0.03)
            side = (skin(t, a + 0.09) - skin(t, a - 0.09)) * 0.5 * (math.pi / around / 0.09) * 0.96
            out_ = Vector((0, -math.cos(a), math.sin(a)))
            step, k = along - c, len(verts)
            verts += [c - side * 0.5, c + side * 0.5, c + side * 0.5 + step * 0.55 + out_ * up, c + side * 0.28 + step * 0.9 + out_ * up, c + step + out_ * up, c - side * 0.28 + step * 0.9 + out_ * up, c - side * 0.5 + step * 0.55 + out_ * up]
            faces.append((k, k + 6, k + 5, k + 4, k + 3, k + 2, k + 1)[::-1])
            names.append(rng.choice(("FishBlue", "FishBlue", "FishDeep", "Teal") if math.sin(a) > 0.5 else ("FishBlue", "FishPale", "FishPale")))
            verts += [v - out_ * 0.05 for v in verts[k + 2:k + 7]]
            for q in range(4):
                faces += [(k + 2 + q, k + 3 + q, k + 8 + q, k + 7 + q), (k + 7 + q, k + 8 + q, k + 3 + q, k + 2 + q)]
                names += [names[-1]] * 2
    out.append(solid(verts, faces, names, smooth=False))
    nose = -long / 2 - 0.2
    for s in (-1, 1):  # gill, eye, lips, fins
        gill = [skin(0.285 + 0.03 * math.sin(k / 8 * math.pi), (0.12 + 1.15 * k / 8) if s < 0 else math.pi - (0.12 + 1.15 * k / 8), 0.06) for k in range(9)]
        eye = skin(0.15, 0.75 if s < 0 else math.pi - 0.75, -0.1)
        out += [tube(gill, [0.05, 0.1, 0.13, 0.14, 0.14, 0.14, 0.13, 0.1, 0.05], M("FishFin"), 8), ball(eye, 0.62, M("Feather"), detail=26), ball(eye + Vector((-0.1, s * 0.4, 0.05)), 0.33, M("Rubber"), detail=18), ball(eye + Vector((-0.2, s * 0.68, 0.18)), 0.08, M("Feather"), detail=8)]
        out += [tube([eye + Vector((-0.55, s * 0.42, 0.42)), eye + Vector((0, s * 0.45, 0.68)), eye + Vector((0.6, s * 0.4, 0.52))], [0.07, 0.11, 0.07], M("FishDeep"), 8)]
        fin = [(0, 0), (0.5, 0.35), (1.5, 0.55), (1.75, 0.2), (1.45, -0.05), (1.6, -0.4), (1.15, -0.4), (0.9, -0.65), (0.2, -0.35)]
        out += [plate(tuple(skin(0.36, 0.35 if s < 0 else math.pi - 0.35, 0.12)), fin, 0.09, "FishFin", (s * -22, 12, s * 14))]
    out += [ring((nose + 0.12, 0, z0 + 0.42), 0.5, 0.17, M("FishFin"), (0, 78, 0), (0.75, 1.0, 1.0)), ball((nose + 0.2, 0, z0 + 0.42), (0.15, 0.42, 0.32), M("Rubber"), detail=16)]
    tail = [(0, -0.35), (0.6, -0.9), (1.7, -1.55), (2.1, -1.4), (1.75, -0.6), (1.6, 0.15), (1.95, 1.0), (2.5, 2.0), (2.15, 2.35), (1.2, 1.65), (0.4, 0.7), (0, 0.4)]
    out += [plate((long / 2 - 0.45, 0, z0 + 0.9), tail, 0.2, "FishFin", (0, -14, 0))] + [tube([(long / 2 - 0.1, s * 0.12, z0 + 0.95 + 0.25 * i), (long / 2 + 1.5, s * 0.12, z0 + 0.3 + 0.9 * i)], [0.05, 0.02], M("WoodRose"), 6) for i in range(3) for s in (-1, 1)]
    crest = [(0, 0), (0.3, 0.75), (0.75, 0.6), (1.1, 1.15), (1.65, 0.85), (2.1, 1.2), (2.6, 0.75), (3.1, 0.85), (3.6, 0.1), (3.5, -0.4), (0.1, -0.3)]
    out += [plate((-1.4, 0, z0 + 2.95), crest, 0.16, "FishFin")]
    # chef's hat, fork, and a chimney
    top = skin(0.2, math.pi / 2)
    out += put([lathe((0, 0, 0), [(0.62, 0), (0.64, 0.55), (0.6, 0.56)], "TrimWhite", 26), melt([ball((0, 0, 0.85), (0.8, 0.8, 0.42))] + [ball((math.cos(math.tau * i / 7) * 0.6, math.sin(math.tau * i / 7) * 0.6, 0.92), 0.4) for i in range(7)], M("TrimWhite"), 0.05, 4, 0.5)], top.x, 0, top.z - 0.2, 0, -14)
    out += chimney(2.4, 1.2, h + 1.6, 1.7)
    out += put(put([tube([(0, 0, 0), (0, 0, 2.4)], [0.06, 0.07], M("Zinc"), 8), block((0, 0, 2.5), (0.62, 0.06, 0.16), "Zinc", 0.03)] + [tube([(x, 0, 2.5), (x, 0, 3.25)], [0.05, 0.025], M("Zinc"), 7) for x in (-0.26, -0.09, 0.09, 0.26)], 0, 0, 0), 4.65, F - 0.4, 2.7, 0, 9)
    for s, x in ((-1, -w / 2 - 0.05), (1, w / 2 + 0.05)):
        out += put(side_door("DoorTeal"), x, 1.7, 0, s) + put(lamp_arm(), x, 1.7, 2.75, s) + put(drain(h - 0.3, "Zinc"), x, 2.75, 0, s) + window(x, -0.9, 4.3, 0.9, 0.95, None, side=s, curtain="CurtainCream")
        out += put([block((0, -0.06, 0), (2.5, 0.07, 1.15), "Ghost Paint", 0.03)] + [block((0, -0.08, e * 0.58), (2.6, 0.1, 0.09), "WoodRose", 0.02) for e in (-1, 1)] + [block((e * 1.25, -0.08, 0), (0.09, 0.1, 1.2), "WoodRose", 0.02) for e in (-1, 1)], x, -1.0, 2.35, s)
    return out


def submarine():
    """The S.S. Gherkin: green, warty, retired, and with a proper front door."""
    cz, r, half = 0.35, 2.15, 6.6

    def wide(x):
        k = max(0.0, 1 - abs((x - 0.3) / (half + 0.15)) ** 2.9)
        return 0.16 + (r - 0.16) * k ** 0.5
    n, m, verts, faces, names = 60, 40, [], [], []
    for i in range(n + 1):
        x = -half + 2 * half * i / n
        for j in range(m):
            a = math.tau * j / m
            k = wide(x) * (1 + 0.018 * math.sin(6 * a) + 0.012 * math.sin(x * 2.3 + a * 2))
            verts.append((x, math.cos(a) * k, cz + math.sin(a) * k * 0.98 + 0.05 * math.sin(x * 0.5)))
    for i in range(n):
        for j in range(m):
            b = (j + 1) % m
            faces.append((i * m + j, i * m + b, i * m + m + b, i * m + m + j)[::-1])
            names.append("PickleDark" if (j + (i // 9) % 2) % 7 == 0 and i % 9 not in (0, 8) else "PickleSkin")
    faces += [tuple(range(m)), tuple(range(n * m, n * m + m))[::-1]]
    out = [solid(verts, faces, names + ["PickleDark"] * 2)]
    for _ in range(170):  # warts
        x, a = rng.uniform(-half * 0.93, half * 0.93), rng.uniform(-0.5, math.pi + 0.5)
        k, s = wide(x), rng.uniform(0.05, 0.13)
        if abs(x) < 1.2 and math.cos(a) < -0.2:
            continue
        out.append(ball((x, math.cos(a) * k, cz + math.sin(a) * k), (s, s, s * 0.7), M("PickleWart" if rng.random() < 0.6 else "PickleSkin"), detail=8))
    for x in (-3.4, 3.6):  # iron bands with rivets
        out.append(ring((x, 0, cz), wide(x) + 0.01, 0.07, M("Rust"), (0, 90, 0)))
        out += [ball((x, math.cos(math.tau * i / 22) * (wide(x) + 0.08), cz + math.sin(math.tau * i / 22) * (wide(x) + 0.08)), 0.045, M("Zinc"), detail=6) for i in range(22)]
    # portholes with curtains and window boxes
    for x in (-5.0, -4.15, -2.35, 2.35, 4.6):
        for s in (-1, 1):
            y = s * wide(x) * 0.985
            out += [ring((x, y, cz + 0.45), 0.4, 0.09, M("Gold"), (90 - s * 12, 0, 0)), ball((x, y * 0.995, cz + 0.45), (0.38, 0.05, 0.38), M("WindowGlow"), (s * 12, 0, 0), 24), block((x, y + s * 0.05, cz + 0.45), (0.035, 0.04, 0.76), "Gold", 0, (s * 12, 0, 0))]
            out += [solid([(x + e * 0.36, y + s * 0.03, cz + 0.3), (x + e * 0.3, y + s * 0.02, cz + 0.68), (x + e * 0.05, y + s * 0.01, cz + 0.8), (x + e * 0.2, y + s * 0.04, cz + 0.45)], [(0, 1, 2, 3), (3, 2, 1, 0)], "CurtainRed", smooth=False) for e in (-1, 1)]
            if s < 0 and abs(x) < 4.5:
                out += [block((x, y - 0.17, cz - 0.12), (0.95, 0.26, 0.2), "TrimWhite", 0.03)] + flower_heap((x, y - 0.18, cz + 0.0), (0.9, 0.28, 0.2), 12, 0.08, ("Petal", "Mustard", "Feather"))
    # the front door, from a house that was not using it
    y1, y0 = -3.15, -1.5
    out += [block((0, (y0 + y1) / 2 - 0.05, 0.0), (2.3, 1.9, 0.16), "Stone", 0.04), block((0, (y0 + y1) / 2, 1.25), (1.9, 1.5, 2.4), "Brick", 0), block((0, y1 + 0.08, 1.2), (1.3, 0.14, 2.3), "Trim", 0.03), block((0, y1, 1.15), (1.06, 0.1, 2.12), "DoorRed", 0.03), pane(0, y1 - 0.055, 1.85, 0.7, 0.34), block((0, y1 - 0.07, 1.85), (0.035, 0.03, 0.36), "Trim", 0.005), block((0, y1 - 0.07, 1.05), (0.34, 0.03, 0.1), "Gold", 0.01), ball((0.4, y1 - 0.09, 1.2), 0.05, M("Gold"), detail=10), block((0, y1 - 0.4, 0.1), (1.0, 0.5, 0.05), "Rope", 0.012)]
    for z in range(16):
        for x in (-0.82, 0.82):
            out.append(block((x + rng.uniform(-0.01, 0.01), y1 + 0.02, 0.18 + z * 0.142), (0.24 if z % 2 else 0.29, 0.12, 0.125), rng.choice(("Brick", "BrickDark", "BrickPale")), 0.014))
        for s in (-1, 1):
            out += [block((s * 0.95, y1 + 0.2 + i * 0.3 + (0.12 if z % 2 else 0), 0.18 + z * 0.142), (0.08, 0.28, 0.125), rng.choice(("Brick", "BrickDark", "Brick")), 0.014) for i in range(4)]
    out += gable(1.9, 1.5, 0.75, 2.45, "BrickPale", "ClayRoofRed", (y0 + y1) / 2, 0.24) + put(lamp_arm(), 0.62, y1, 2.55)
    for s in (-1, 1):
        out += [lathe((s * 1.32, y1 - 0.25, 0.0), [(0.16, 0), (0.22, 0.34), (0.18, 0.34)], "TrimWhite", 14)] + leaves([ball((s * 1.32, y1 - 0.25, 0.62), (0.24, 0.24, 0.32), M("LeafDark"), detail=10)], 90, 0.12)
    # tower: garden, periscope in a woolly cosy, television
    tz = cz + r - 0.25
    out += [lathe((0.7, 0, tz), [(1.32, 0), (1.22, 0.2), (1.15, 1.45), (1.25, 1.55), (1.25, 1.68), (1.08, 1.68), (1.08, 1.5), (0, 1.5)], "PickleSkin", 36), ring((0.7, 0, tz + 0.18), 1.26, 0.05, M("Rust"))]
    for a in (-90, -35, -145, 90):
        x, y = 0.7 + math.cos(math.radians(a)) * 1.17, math.sin(math.radians(a)) * 1.17
        out += [ring((x, y, tz + 0.92), 0.24, 0.055, M("Gold"), (90, 0, a + 90)), ball((x, y, tz + 0.92), (0.22, 0.04, 0.22), M("WindowGlow"), (0, 0, a + 90), 18)]
    for i in range(20):
        a = math.tau * i / 20
        out.append(plate((0.7 + math.cos(a) * 1.17, math.sin(a) * 1.17, tz + 1.62), [(-0.07, 0), (0.07, 0), (0.07, 0.5), (0, 0.6), (-0.07, 0.5)], 0.035, "TrimWhite", (0, 0, math.degrees(a) + 90)))
    out += [ring((0.7, 0, tz + 1.88), 1.15, 0.03, M("TrimWhite")), ball((0.7, 0, tz + 1.42), (1.0, 1.0, 0.2), M("Leaf"), detail=16)] + flower_heap((0.35, -0.55, tz + 1.55), (0.9, 0.5, 0.22), 14, 0.1)
    out += [tube([(1.3, 0.2, tz + 1.4), (1.3, 0.2, tz + 3.2), (1.3, 0.1, tz + 3.42), (1.3, -0.25, tz + 3.48)], [0.12, 0.12, 0.13, 0.15], M("Zinc"), 12), ball((1.3, -0.38, tz + 3.48), (0.13, 0.04, 0.13), M("LampGlow"), detail=14)] + [ring((1.3, 0.2, tz + 1.9 + i * 0.1), 0.14, 0.06, M(("RedPaint", "TrimWhite", "Teal")[i % 3])) for i in range(9)]
    out += [tube([(0.1, 0.3, tz + 1.4), (0.1, 0.3, tz + 3.0)], [0.025, 0.02], M("Iron"), 6)] + [tube([(0.1 - k, 0.3, tz + z), (0.1 + k, 0.3, tz + z)], [0.014, 0.014], M("Iron"), 5) for k, z in ((0.5, 2.6), (0.38, 2.8), (0.26, 3.0))]
    # corked in front, propeller and washing behind
    out += [lathe((0, 0, 0), [(0.3, 0), (0.26, 0.4), (0, 0.42)], "WoodSand", 14)]
    out[-1].rotation_euler = (0, math.radians(90), 0)
    out[-1].location = (half - 0.1, 0, cz)
    out += [ball((-half - 0.25, 0, cz), (0.3, 0.2, 0.2), M("Gold"), detail=14)] + [ball((-half - 0.28, math.cos(a) * 0.62, cz + math.sin(a) * 0.62), (0.06, 0.2, 0.5), M("Gold"), (math.degrees(a) - 90 + 180, 0, 22), 14) for a in (math.pi / 2, math.pi * 7 / 6, math.pi * 11 / 6)]
    for s in (-1, 1):
        out += [plate((-half + 0.75, s * 0.95, cz), [(-0.7, 0), (0.6, 0), (0.35, 0.09), (-0.6, 0.09)], 1.5, "Rust")]
    out += [plate((-half + 0.7, 0, cz + 0.5), [(-0.75, 0), (0.7, 0), (-0.05, 1.45), (-0.7, 1.5)], 0.12, "Rust")]
    out += [tube([(-half + 0.35, 0, cz + 1.95), (-3, 0, cz + 2.75), (-0.45, 0, tz + 1.75)], [0.014] * 3, M("Rope"), 5)] + put(longjohns("ClothWhite", 0.7), -4.0, 0, cz + 2.62) + put(sock(0.5, "RedPaint", "TrimWhite"), -2.7, 0, cz + 2.9) + put(sock(0.5, "SignBlue", "Mustard"), -2.35, 0, cz + 2.98)
    # a sticking plaster over the leak
    k = wide(3.0)
    out += put([block((0, 0, 0), (1.15, 0.05, 0.36), "PlasterPink", 0.02), block((0, -0.02, 0), (0.36, 0.05, 0.34), "Skin", 0.02)], 3.05, -k * 0.86, cz - 0.95, 0, 28) + put([block((0, 0, 0), (1.15, 0.05, 0.36), "PlasterPink", 0.02)], 3.05, -k * 0.865, cz - 0.95, 0, -32)
    # blocks and props that keep it from rolling into the sea
    for x in (-4.2, -1.6, 1.6, 4.2):
        k = wide(x)
        out += [block((x, 0, cz - k - 0.35), (0.5, 3.0, 0.7), "WoodWet", 0.05), block((x, 0, cz - k - 0.85), (0.7, 3.6, 0.5), "WoodGrey", 0.05)] + [tube([(x, s * 2.75, -2.6), (x, s * k * 0.9, cz - 0.75)], [0.12, 0.1], M("WoodSand"), 8) for s in (-1, 1)] + [block((x, s * (k * 0.62), cz - k + 0.12), (0.45, 0.7, 0.4), "WoodSand", 0.04, (s * 35, 0, 0)) for s in (-1, 1)]
    return out


def dry_dock():
    """Stone basin with steps, round the submarine. A plank gate keeps the sea out, mostly."""
    out, w, d, deep = [], 14.8, 6.4, -2.7
    out += [block((0, 0, deep - 0.15), (w + 2, d + 2, 0.3), "StoneLight", 0)]
    for k in range(3):
        for s in (-1, 1):
            x, y, z = w / 2 + 0.6 - 0.42 * k, d / 2 + 0.6 - 0.3 * k, -0.12 - 0.9 * k
            for i in range(9):
                out.append(block(((i - 4) * (w + 1) / 9, s * y, (z + deep) / 2), ((w + 1) / 9 - 0.03, 0.85, z - deep), rng.choice(("Stone", "StoneLight")), 0.05))
            if s > 0 or k:
                out += [block((s * x, (i - 1.5) * (d + 0.4) / 4, (z + deep) / 2), (0.85, (d + 0.4) / 4 - 0.03, z - deep), rng.choice(("Stone", "StoneLight")), 0.05) for i in range(4)]
    out += [block((-w / 2 - 0.45, 0, -2.5 + i * 0.36), (0.22, d + 0.2, 0.34), rng.choice(("WoodWet", "WoodGrey")), 0.02) for i in range(7)] + [block((-w / 2 - 0.25, y, -1.3), (0.24, 0.26, 2.6), "Rust", 0.03) for y in (-2.2, 0, 2.2)]
    for i, y in enumerate((-1.2, 1.4)):  # leaks into a bucket
        out += [tube([(-w / 2 - 0.3, y, -0.9), (-w / 2 + 0.1, y, -1.1), (-w / 2 + 0.3, y, -2.3)], [0.03, 0.04, 0.05], M("Water"), 7), lathe((-w / 2 + 0.32, y, deep), [(0.17, 0), (0.23, 0.36), (0.2, 0.36)], ("RedPaint", "Zinc")[i], 14)]
    return out + [tube([(5.6 + s * 0.2, -d / 2 - 0.14, 0.05), (5.6 + s * 0.2, -d / 2 + 0.55, deep)], [0.03, 0.03], M("Rust"), 6) for s in (-1, 1)] + [tube([(5.4, -d / 2 - 0.14 + 0.69 * t, 0.05 + (deep - 0.05) * t), (5.8, -d / 2 - 0.14 + 0.69 * t, 0.05 + (deep - 0.05) * t)], [0.022, 0.022], M("Rust"), 5) for t in [i / 9 for i in range(1, 9)]]


# --- four shops ---

def shed_walls(w, h, mats, trim="Trim"):
    out = [block((0, 0, h / 2), (w - 0.08, 5.92, h), mats[0], 0), block((0, 0, 0.2), (w + 0.14, 6.14, 0.4), "Stone", 0.05), block((0, 0, h - 0.06), (w + 0.18, 6.18, 0.16), trim, 0.03)]
    for s in (-1, 1):
        out += boards(s * w / 2, 0, 0.35, 6.0, h - 0.45, mats, 0.34, s) + [block((s * (w / 2 + 0.01), e * 3.0, h / 2 + 0.15), (0.18, 0.18, h - 0.4), trim, 0.03) for e in (-1, 1)]
    return out + boards(0, 3.0, 0.35, w, h - 0.45, mats, 0.34, 2) + boards(0, F, 3.5, w, h - 3.6, mats, 0.34)


def side_things(w, color, k=0):
    """Something to look at on both sides: a door, a lamp, a pipe, crates or nets."""
    out = []
    for s, x in ((-1, -w / 2 - 0.05), (1, w / 2 + 0.05)):
        out += put(side_door(color), x, 1.75, 0, s) + put(lamp_arm(), x, 1.75, 2.75, s) + put(poster(0.45, 0.62, "PaperBlue"), x, 0.6, 1.7, s, 4) + put(buoy_ring((0, 0, 0), 0.32), x + s * 0.09, -0.2, 2.2, s)
        if (s > 0) == (k > 0):
            out += put(crate(0.62, "WoodSand"), x + s * 0.5, -1.2, 0, s) + put(crate(0.5, "WoodGrey"), x + s * 0.5, -1.15, 0.62, s, 0) + fish(0.6, at=(x + s * 0.5, -1.4, 1.2), turn=70)
        else:
            out += put(net([(-1.1, -0.1, 2.6), (1.1, -0.1, 2.75), (-0.9, -0.3, 0.5), (1.0, -0.35, 0.4)], 0.2, 0.2), x, -1.4, 0.4, s)
    return out


def har_bait():
    """Bait & Biscuits: a worm the size of a sofa, on a hook the size of a door."""
    w, h = 6.4, 5.0

    def jars(x, wide):
        out = []
        for i in range(3):
            cx = x + (i - 1) * wide * 0.3
            out += [lathe((cx, F - 0.26, 0.62), [(0.15, 0), (0.17, 0.05), (0.17, 0.34), (0.12, 0.42)], ("Mint", "Teal", "Lilac")[i], 14), drum((cx, F - 0.26, 1.03), 0.14, 0.06, "Gold", sides=14), tube([(cx, F - 0.26, 1.05), (cx + 0.05, F - 0.28, 1.25), (cx - 0.05, F - 0.3, 1.36), (cx + 0.03, F - 0.38, 1.45)], [0.045, 0.045, 0.042, 0.045], M("Worm"), 8)]
            out += [drum((cx + 0.08, F - 0.24, 1.72 + 0.05 * k), 0.13, 0.045, "Crust", sides=12) for k in range(4)]
        return out + [block((x, F - 0.24, 1.69), (wide * 0.9, 0.3, 0.04), "Wood", 0.01)]
    out = shed_walls(w, h, ("WoodSun", "WoodSun", "WoodSand")) + town.front(w, "WoodSea", "Teal", "DoorRed", (jars, jars))
    for x in (-1.9, 1.9):
        out += window(x, F, 4.28, 0.95, 0.85, "WoodSea", curtain="CurtainGreen")
    out += gable(w, 6.0, 2.3, h, "WoodSun", "ClayRoofGreen")
    line = [(-3.0, -1.2, h + 1.0), (-2.2, -2.5, h + 2.0), (-0.9, -2.9, h + 1.6), (0.1, -2.0, h + 2.7), (0.6, -0.6, h + 3.5), (-0.2, 0.5, h + 4.6), (0.2, -0.3, h + 5.7), (0.0, -1.5, h + 6.0)]
    out += [tube(line, [0.22, 0.42, 0.46, 0.48, 0.48, 0.47, 0.46, 0.5], M("Worm"), 16)]
    stripes(out[-1], M("Octopus"), 0.34)
    head = Vector((0.0, -1.75, h + 6.05))
    out += [ball(head, (0.52, 0.5, 0.5), M("Worm"), detail=22)]
    for s in (-1, 1):
        out += [ball(head + Vector((s * 0.2, -0.4, 0.18)), (0.17, 0.12, 0.2), M("Feather"), detail=14), ball(head + Vector((s * 0.17, -0.51, 0.15)), (0.075, 0.05, 0.09), M("Rubber"), detail=10), block(head + Vector((s * 0.21, -0.45, 0.42)), (0.24, 0.06, 0.05), "Rubber", 0.015, (0, s * 20, 0))]
    out += [ring(head + Vector((0, -0.47, -0.16)), 0.1, 0.03, M("Rubber"), (90, 0, 0)), drum((head.x, head.y + 0.1, head.z + 0.42), 0.5, 0.05, "WoodSand", sides=20), drum((head.x, head.y + 0.1, head.z + 0.45), 0.3, 0.26, "WoodSand", 0.27, 20)]
    out += [tube([(1.5, -0.4, h + 8.0), (1.5, -0.4, h + 4.6), (1.2, -0.4, h + 3.5), (0.3, -0.4, h + 3.2), (-0.5, -0.4, h + 3.7), (-0.55, -0.4, h + 4.5)], [0.09, 0.1, 0.1, 0.1, 0.08, 0.03], M("Zinc"), 10), ring((1.5, -0.4, h + 8.15), 0.2, 0.07, M("Zinc"), (90, 0, 0))]
    return out + side_things(w, "WoodSea", 1)


def coil(at, r, t, mat):
    """A ring of few corners, for ropes in a shop window."""
    return tube([(at[0] + math.cos(math.tau * i / 16) * r, at[1] + math.sin(math.tau * i / 16) * r, at[2]) for i in range(17)], [t] * 17, mat, 6)


def lighter(parts, keep=0.3):
    """The same things with fewer triangles, for ropes that are mostly seen from the street."""
    obj = put(parts, 0, 0, 0)[0]
    select(obj)
    cut = obj.modifiers.new("cut", "DECIMATE")
    cut.ratio = keep
    bpy.ops.object.modifier_apply(modifier="cut")
    return [obj]


def har_knots():
    """Knot A Shop: the whole house is a parcel, tied up with ship's rope."""
    w, h = 6.4, 5.7

    def ropes(x, wide):
        out = []
        for i, m in enumerate(("Rope", "RedPaint", "Rope")):
            cx = x + (i - 1) * wide * 0.32
            out += [coil((cx, F - 0.26, 0.68 + 0.1 * k), 0.2 - 0.012 * k, 0.052, M(m)) for k in range(4 + i)]
            out += put([ring((0, 0, -0.12), 0.11, 0.035, M(m), (90, 0, 0)), tube([(0, 0, 0.1), (0.02, -0.02, -0.2), (-0.05, 0, -0.55)], [0.035] * 3, M(m), 8)], cx, F - 0.25, 2.2)
        return lighter(out, 0.35)
    out = shed_walls(w, h, ("Cardboard", "WoodSand", "WoodSand"), "WoodSand") + town.front(w, "TrimBrown", "TrimBlue", "DoorBlue", (ropes, ropes))
    for x in (-1.95, 1.95):
        out += window(x, F, 4.6, 0.95, 1.0, "WoodSea", curtain="CurtainCream")
    out += put(tin_roof(w, 6.0, 0, 0.9, ("WoodSand", "Cardboard"), 0.3), 0, 0, h + 0.05)

    def cable(points, r=0.17):
        for a in range(3):
            line = []
            for i in range(len(points) * 4 - 3):
                k, t = divmod(i / 4, 1.0)
                k = min(int(k), len(points) - 2)
                p = Vector(points[k]).lerp(Vector(points[k + 1]), i / 4 - k)
                b = i * 1.3 + a * math.tau / 3
                line.append(p + Vector((math.cos(b), math.sin(b * 1.0) * 0.8, math.sin(b))) * r * 0.62)
            out.extend(lighter([tube(line, [r * 0.62] * len(line), M("Rope"), 5)]))
    cable([(0, F - 0.22, 3.7), (0, F - 0.3, h - 0.1), (0, -2.0, h + 0.55), (0, 0, h + 0.85), (0, 2.0, h + 0.55), (0, 3.3, h - 0.1), (0, 3.25, 0.2)])
    cable([(-w / 2 - 0.2, -0.4, 0.4), (-w / 2 - 0.35, -0.2, h - 0.1), (-w / 4, 0, h + 0.85), (0, 0, h + 0.95), (w / 4, 0, h + 0.85), (w / 2 + 0.35, -0.2, h - 0.1), (w / 2 + 0.2, -0.4, 0.4)])
    for s in (-1, 1):  # the bow
        cable([(0, 0, h + 1.05), (s * 1.0, -0.3, h + 2.0), (s * 2.1, -0.5, h + 2.5), (s * 2.7, -0.5, h + 1.8), (s * 2.0, -0.4, h + 1.15), (0, 0, h + 1.05)], 0.22)
        cable([(0, 0, h + 1.1), (s * 0.9, -1.4, h + 0.95), (s * 1.5, -3.1, h + 0.1), (s * 1.55, -3.5, h - 0.9)], 0.2)
        out += [ball((s * 1.55, -3.5, h - 1.02), (0.2, 0.2, 0.24), M("RedPaint"), detail=10)]
    out += [ball((0, -0.1, h + 1.2), (0.5, 0.45, 0.4), M("Rope"), detail=14)] + chimney(2.3, 1.8, h + 0.5, 1.4)
    out += [block((-2.2, -2.6, h + 0.42), (0.9, 0.05, 0.62), "PaperCream", 0.01, (-38, 0, 8))]
    return out + side_things(w, "DoorBlue", 0)


def har_anchor():
    """Anchors, Slightly Dropped: the stock arrived through the roof."""
    w, h = 6.4, 5.2

    def anchors(x, wide):
        out = []
        for i, m in enumerate(("Iron", "Gold", "Rust")):
            cx = x + (i - 1) * wide * 0.32
            out += put(anchor_of(0.95, m), cx, F - 0.26, 0.66, 0, (i - 1) * 9) + [block((cx + 0.1, F - 0.4, 0.75), (0.2, 0.02, 0.13), "PaperCream", 0.005, (-10, 5, 0))]
        return out
    out = shed_walls(w, h, ("ClayLilac", "Lilac", "WoodGrey")) + town.front(w, "TrimBlue", "Mustard", "DoorMustard", (anchors, anchors))
    for x in (-1.95, 1.95):
        out += window(x, F, 4.4, 0.95, 0.95, "TrimBlue", lit=x < 0, curtain="CurtainBlue")
    out += gable(w, 6.0, 2.4, h, "Lilac", "ClayRoofBlue")
    out += put(anchor_of(5.0, "Iron"), 0.9, -0.6, h + 0.2, 0, -24)
    for i in range(16):  # broken boards round the hole
        a = math.tau * i / 16
        out.append(block((1.35 + math.cos(a) * 1.25, -0.6 + math.sin(a) * 1.35, h + 1.55 - math.cos(a) * 0.9), (rng.uniform(0.5, 0.9), 0.22, 0.05), rng.choice(("WoodSand", "WoodGrey", "ClayRoofBlue2")), 0.01, (rng.uniform(-35, 35), -35 + rng.uniform(-30, 30), math.degrees(a))))
    links = [Vector((-1.35 - 0.36 * i, -0.6 - 0.12 * i, h + 5.0 - 0.012 * i * i * 4 - 0.3 * i)) for i in range(9)]
    out += [ring(p, 0.21, 0.055, M("Iron"), (90 if i % 2 else 0, 38, 0), (1.35, 1, 1)) for i, p in enumerate(links)]
    out += put([block((0, 0, 0), (1.3, 0.06, 0.62), "Ghost Paint", 0.02), tube([(-0.5, 0, 0.3), (0, 0, 0.75), (0.5, 0, 0.3)], [0.014] * 3, M("Rope"), 5)], -1.3, -3.42, h + 0.65, 0, -5)
    return out + side_things(w, "DoorMustard", 1)


def anchor_of(k, mat):
    """Stands on its crown, k meters high."""
    out = [tube([(0, 0, 0.05 * k), (0, 0, 0.86 * k)], [0.05 * k, 0.04 * k], M(mat), 12), ring((0, 0, 0.93 * k), 0.075 * k, 0.022 * k, M(mat), (90, 0, 0)), tube([(-0.26 * k, 0, 0.74 * k), (0.26 * k, 0, 0.74 * k)], [0.03 * k, 0.03 * k], M("Wood"), 10)]
    out += [tube([(-0.38 * k, 0, 0.32 * k), (-0.25 * k, 0, 0.12 * k), (0, 0, 0.04 * k), (0.25 * k, 0, 0.12 * k), (0.38 * k, 0, 0.32 * k)], [0.03 * k, 0.045 * k, 0.055 * k, 0.045 * k, 0.03 * k], M(mat), 12)]
    return out + [plate((s * 0.37 * k, 0, 0.32 * k), [(-0.1 * k, -0.07 * k), (0.1 * k, -0.07 * k), (0, 0.13 * k)], 0.07 * k, mat, (0, s * 28, 0)) for s in (-1, 1)]


def har_chips():
    """Fish, Chips & Regrets: the roof is a paper cone of chips, still steaming."""
    w, h = 6.4, 4.9

    def lunch(x, wide):
        out = []
        for i in range(3):
            cx = x + (i - 1) * wide * 0.31
            out += [lathe((cx, F - 0.26, 0.62), [(0.05, 0), (0.17, 0.34), (0.16, 0.34)], "PaperCream", 14)] + [block((cx + rng.uniform(-0.1, 0.1), F - 0.26 + rng.uniform(-0.08, 0.08), 1.02), (0.035, 0.035, 0.3), "Chips", 0.006, (rng.uniform(-22, 22), rng.uniform(-22, 22), 0)) for _ in range(9)]
        return out + fish(0.75, ("Crust", "CrustPale"), (x - 0.35, F - 0.24, 1.75), 0, 6) + [block((x, F - 0.24, 1.6), (wide * 0.86, 0.3, 0.04), "Wood", 0.01)]
    out = shed_walls(w, h, ("Cream", "White", "Cream")) + town.front(w, "RedPaint", "Mustard", "DoorRed", (lunch, lunch))
    for x in (-1.95, 1.95):
        out += window(x, F, 4.22, 0.95, 0.8, "RedPaint", curtain="CurtainRed")
    verts, faces, names, n = [], [], [], 48  # newspaper, open at the top, creased
    for j in range(7):
        t = j / 6
        for i in range(n):
            a = math.tau * i / n
            k = (1 + 0.05 * (1 if i % 2 else -1)) * (0.86 + 0.34 * t)
            c, s = math.cos(a), math.sin(a)
            box = 1 / max(abs(c), abs(s)) ** (0.75 - 0.45 * t)
            verts.append((c * 3.05 * k * box, s * 2.9 * k * box, h + 0.02 + t * 2.0 + (0.4 * math.sin(a * 3) + 0.35 * (1 if s < -0.5 else 0)) * t * t))
    for j in range(6):
        for i in range(n):
            f = (j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i)
            faces += [f, f[::-1]]
            names += ["Ghost Ink" if (i % 6 in (1, 2, 3)) and j in (1, 3) else "PaperCream"] * 2
    out += [solid(verts, faces, names, smooth=False), block((0, 0, h + 0.15), (w + 0.2, 6.2, 0.3), "Trim", 0.04), ball((0, 0, h + 1.2), (2.9, 2.7, 0.9), M("Crust"), detail=18)]
    for i in range(74):
        a, r = rng.random() * math.tau, math.sqrt(rng.random()) * 2.7
        out.append(block((math.cos(a) * r, math.sin(a) * r * 0.92, h + 2.35 - r * 0.12 + rng.uniform(-0.2, 0.3)), (0.36, 0.36, rng.uniform(1.8, 2.8)), rng.choice(("Chips", "Chips", "CrustPale")), 0.04, (math.sin(a) * -r * 13 + rng.uniform(-18, 18), math.cos(a) * r * 13 + rng.uniform(-18, 18), rng.uniform(0, 90))))
    out += put(fish(4.4, ("Crust", "CrustPale")), -2.4, -0.7, h + 3.5, 0.12, -24)
    out += put([tube([(0, 0, 0), (0, 0, 2.6)], [0.07, 0.09], M("WoodSand"), 9)] + [tube([(s * 0.18, 0, 2.6), (s * 0.2, 0, 3.4)], [0.07, 0.03], M("WoodSand"), 7) for s in (-1, 1)] + [block((0, 0, 2.6), (0.5, 0.12, 0.2), "WoodSand", 0.04)], 2.0, -1.2, h + 1.9, 0, 26)
    return out + side_things(w, "RedPaint", 0)


# --- boats and things ---

def trawler():
    """The Unsinkable II. Nobody asks about the first one."""
    out = hull(8.0, 3.0, 1.0, -0.9, ("Rust", "Rust", "Rust", "TrimWhite", "TrimBlue", "TrimBlue", "TrimBlue", "WoodSun"), 0.6, 5.0, 8) + [block((-0.3, 0, 0.62), (6.6, 2.5, 0.1), "WoodGrey", 0.02)]
    cabin = [block((0, 0, 1.0), (1.8, 1.6, 2.0), "White", 0.03)] + boards(0, -0.8, 0, 1.8, 2.0, ("White", "Cream"), 0.22) + boards(0, 0.8, 0, 1.8, 2.0, ("White", "Cream"), 0.22, 2) + boards(0.9, 0, 0, 1.6, 2.0, ("White", "Cream"), 0.22, 1) + boards(-0.9, 0, 0, 1.6, 2.0, ("White", "Cream"), 0.22, -1)
    cabin += window(0, -0.8, 1.35, 0.75, 0.65, None, box=False, curtain="CurtainCream") + window(0.9, 0, 1.4, 0.95, 0.6, None, box=False, side=1, curtain=None) + window(0, 0.8, 1.35, 0.75, 0.65, None, box=False, side=2, curtain="CurtainCream")
    cabin += [block((0.05, 0, 2.08), (2.3, 2.0, 0.14), "RedPaint", 0.04), tube([(-0.5, 0, 2.1), (-0.55, 0, 3.1)], [0.17, 0.17], M("Rubber"), 12), ring((-0.53, 0, 2.8), 0.18, 0.05, M("RedPaint")), tube([(0.6, 0.5, 2.1), (0.6, 0.5, 2.5)], [0.02, 0.02], M("Iron"), 6), lathe((0.6, 0.5, 2.5), [(0.05, 0), (0.12, 0.06), (0.12, 0.26), (0, 0.32)], "LampGlow", 12)]
    out += put(cabin, 0.7, 0, 0.66, 0, 3)
    out += [tube([(-1.6, 0, 0.6), (-1.75, 0, 4.6)], [0.09, 0.05], M("WoodSand"), 9), tube([(-1.65, 0, 1.6), (-3.9, 0, 3.6)], [0.06, 0.04], M("WoodSand"), 8), tube([(-1.75, 0, 4.5), (-3.9, 0, 3.6)], [0.012, 0.012], M("Rope"), 5), tube([(-1.75, 0, 4.5), (4.1, 0, 2.05)], [0.012, 0.012], M("Rope"), 5)]
    out += net([(-3.85, -0.05, 3.5), (-1.72, -0.05, 1.75), (-3.5, 0.2, 1.4), (-2.2, 0.3, 0.8)], 0.22, 0.25, "Weed", 0.012)
    out += tyre((-2.4, -1.62, 0.35), 0.3) + tyre((1.6, -1.55, 0.35), 0.3) + buoy_ring((2.5, -1.1, 1.35), 0.26) + put(crate(0.55, "WoodSand"), -2.5, -0.6, 0.67) + fish(0.55, at=(-2.75, -0.6, 1.25), turn=20) + fish(0.5, ("FishFin", "FishPale"), (-2.6, -0.45, 1.3), 160)
    for i, m in enumerate(("Mustard", "RedPaint", "Mustard")):
        out += [ball((-0.9 - i * 0.36, -1.52, 0.8), (0.15, 0.13, 0.2), M(m), detail=12)]
    return out + put(gull(k=1.1), 0.9, 0.1, 2.8, 0.3)


def rowboat():
    """A goose in a sou'wester has been fishing since lunch. It wants the boat back too."""
    out = hull(3.4, 1.4, 0.42, -0.3, ("WoodSea", "WoodSea", "TrimWhite", "RedPaint"), 0.25, 5.0, 5) + [block((x, 0, 0.3), (0.26, 1.2, 0.05), "WoodSand", 0.015) for x in (-0.9, 0.35)] + [block((0, 0, -0.02), (2.3, 0.7, 0.05), "WoodGrey", 0.01)]
    out += put(goose(k=0.8), -0.1, 0, 0.32, 0)
    out += [lathe((-0.1, -0.13, 1.15), [(0.2, 0), (0.1, 0.05), (0.09, 0.13), (0, 0.17)], "Plastic Yellow", 16)]
    out += [tube([(0.12, -0.2, 0.62), (0.4, -0.9, 1.2), (0.6, -1.7, 1.55)], [0.022, 0.016, 0.008], M("WoodSand"), 6), tube([(0.6, -1.7, 1.55), (0.62, -1.75, 0.0)], [0.004, 0.004], M("Feather"), 4), ball((0.62, -1.75, 0.03), (0.06, 0.06, 0.08), M("RedPaint"), detail=10)]
    out += [tube([(-0.5, 0.35, 0.5), (0.9, 1.3, 0.25)], [0.025, 0.025], M("WoodSand"), 6), block((1.05, 1.4, 0.2), (0.5, 0.18, 0.04), "RedPaint", 0.015, (0, 8, 34)), lathe((0.8, 0.05, 0.02), [(0.13, 0), (0.17, 0.26), (0.15, 0.26)], "Zinc", 12)] + fish(0.4, at=(0.68, 0.05, 0.42), tilt=-55)
    return out


def sunk_boat():
    """One careful owner. The stern goes up, the price goes down."""
    out = put(hull(6.0, 2.4, 0.9, -0.7, ("Rust", "TrimWhite", "Teal", "Teal", "WoodSun"), 0.45, 5.0, 6) + [block((-0.4, 0, 0.45), (4.6, 1.9, 0.08), "WoodGrey", 0.01), ball((-3.2, 0, -0.3), (0.12, 0.1, 0.1), M("Gold"), detail=10)] + [ball((-3.24, math.cos(a) * 0.28, -0.3 + math.sin(a) * 0.28), (0.04, 0.12, 0.24), M("Gold"), (math.degrees(a) + 90, 0, 20), 10) for a in (1.57, 3.66, 5.76)], 1.0, 0, -0.5, 0, 38)
    out += [tube([(-0.6, -0.5, 1.2), (-0.35, -0.55, 3.5)], [0.05, 0.05], M("WoodSand"), 7), block((-0.4, -0.62, 3.15), (1.7, 0.07, 0.95), "Ghost Paint", 0.02, (0, 6, 0)), block((-0.35, -0.6, 3.66), (1.8, 0.09, 0.08), "RedPaint", 0.02, (0, 6, 0)), block((-0.45, -0.6, 2.65), (1.8, 0.09, 0.08), "RedPaint", 0.02, (0, 6, 0))]
    return out + put(gull(k=1.1), -1.9, 0, 2.35, 0.4)


def net_rack():
    """Today's catch: one boot, one toilet seat, no fish."""
    out = [tube([(x + s * 0.55, s2 * 0.5, 0), (x, 0, 2.35)], [0.05, 0.045], M("WoodGrey"), 7) for x in (-1.7, 1.7) for s, s2 in ((0, -1), (0, 1))] + [tube([(-2.1, 0, 2.32), (0, 0, 2.22), (2.1, 0, 2.34)], [0.05] * 3, M("WoodSand"), 8)]
    out += net([(-1.9, 0, 2.3), (1.9, 0, 2.3), (-1.7, -0.45, 0.25), (1.75, -0.4, 0.3)], 0.22, 0.12, "Weed", 0.011) + net([(-1.2, 0.02, 2.3), (1.5, 0.02, 2.3), (-1.3, 0.4, 0.7), (1.4, 0.42, 0.6)], 0.26, 0.1, "Rope", 0.01)
    out += put([tube([(0, 0, 0.55), (0, 0, 0.2), (0, -0.08, 0.1)], [0.11, 0.1, 0.1], M("Rubber"), 10), ball((0, -0.16, 0.08), (0.1, 0.2, 0.08), M("Rubber"), detail=12), ring((0, 0, 0.55), 0.11, 0.025, M("RedPaint"))], -1.0, -0.36, 0.95, 0.2, 14)
    out += [ring((0.25, -0.32, 1.2), 0.24, 0.05, M("TrimWhite"), (78, 0, 0), (0.85, 1.15, 1))]
    # fish bones, and a crab that let itself be caught
    out += put([tube([(0, 0, 0), (0.75, 0, 0)], [0.016, 0.012], M("Feather"), 5), plate((0.75, 0, 0), [(0, 0), (0.2, -0.13), (0.14, 0), (0.2, 0.13)], 0.02, "Feather"), plate((0, 0, 0), [(0, -0.12), (0, 0.12), (-0.2, 0.03), (-0.2, -0.03)], 0.03, "Feather")] + [tube([(0.12 + 0.12 * i, 0, -0.13 + 0.013 * i), (0.12 + 0.12 * i, 0, 0.13 - 0.013 * i)], [0.01, 0.01], M("Feather"), 4) for i in range(5)], 0.9, -0.3, 1.55, 0, 24)
    out += [ball((1.1, -0.44, 0.75), (0.17, 0.1, 0.11), M("RedPaint"), detail=14)] + [ball((1.1 + s * 0.24, -0.5, 0.9), (0.07, 0.05, 0.09), M("RedPaint"), detail=10) for s in (-1, 1)] + [ball((1.1 + s * 0.06, -0.52, 0.86), 0.03, M("Feather"), detail=8) for s in (-1, 1)] + [ball((1.1 + s * 0.06, -0.545, 0.86), 0.014, M("Rubber"), detail=6) for s in (-1, 1)]
    return out + [tube([(1.1 + s * 0.14, -0.44, 0.7), (1.1 + s * (0.26 + 0.03 * i), -0.46, 0.68 - 0.06 * i), (1.1 + s * 0.28, -0.46, 0.55 - 0.06 * i)], [0.02, 0.016, 0.008], M("RedPaint"), 5) for s in (-1, 1) for i in range(3)]


def fish_crates():
    """Fresh fish on ice. One of them is not from here."""
    out = put(crate(0.8, "WoodSand"), 0, 0, 0) + put(crate(0.8, "WoodGrey"), 0.9, 0.05, 0, 0.06) + put(crate(0.72, "WoodSand"), 0.35, 0.02, 0.8, 0.12)
    for x, y, z in ((0, 0, 0.78), (0.9, 0.05, 0.78), (0.35, 0.02, 1.5)):
        out += [ball((x + rng.uniform(-0.28, 0.28), y + rng.uniform(-0.28, 0.28), z), rng.uniform(0.05, 0.09), M("IceWhite"), detail=6) for _ in range(16)]
    for i in range(4):
        out += fish(0.62, (("FishBlue", "FishPale"), ("FishFin", "FishPale"))[i % 2], (0.12 + 0.14 * i, 0.3 - 0.12 * i, 1.58), 14 * i - 60, -10)
    out += fish(0.6, at=(-0.45, -0.1, 0.86), turn=10) + [ball((0.98, 0.0, 0.9), (0.15, 0.13, 0.1), M("PlasterPink"), detail=12)]
    return out + [ball((0.98, 0.0, 1.0), 0.05, M("RedPaint"), detail=8), block((-0.1, -0.43, 0.5), (0.4, 0.03, 0.24), "PaperCream", 0.008, (0, -5, 0))]


def barrels():
    """Three barrels. The lodger in the middle pays in ink."""
    out = []
    for x, y, m in ((0, 0, "WoodSand"), (0.82, 0.12, "WoodGrey"), (0.36, 0.72, "WoodRose")):
        out += [lathe((x, y, 0), [(0.3, 0), (0.38, 0.25), (0.4, 0.48), (0.38, 0.72), (0.31, 0.96), (0.27, 0.96), (0.27, 0.86), (0, 0.86)], m, 18)] + [lathe((x, y, z), [(r, 0), (r + 0.012, 0.035), (r, 0.07)], "Rust", 18) for z, r in ((0.12, 0.35), (0.3, 0.397), (0.6, 0.4), (0.8, 0.366))]
    out += [ball((0, 0, 1.08), (0.24, 0.24, 0.27), M("Octopus"), detail=20), drum((0, 0.02, 1.33), 0.2, 0.025, "Rubber", sides=18), lathe((0, 0.02, 1.34), [(0.13, 0), (0.14, 0.12), (0.08, 0.2), (0, 0.21)], "Rubber", 16)]
    for s in (-1, 1):
        out += [ball((s * 0.09, -0.2, 1.1), (0.06, 0.04, 0.065), M("Feather"), detail=10), block((s * 0.09, -0.236, 1.1), (0.055, 0.012, 0.022), "Rubber", 0.003), ball((s * 0.09, -0.21, 1.14), (0.066, 0.045, 0.035), M("Octopus"), detail=8)]
    for a, z in ((-70, 0.55), (-130, 0.35), (-20, 0.45), (60, 0.5)):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        out += [tube([(c * 0.15, s * 0.15, 0.95), (c * 0.32, s * 0.32, 1.04), (c * 0.46, s * 0.46, z + 0.2), (c * 0.45, s * 0.45, z), (c * 0.56, s * 0.56, z - 0.08), (c * 0.6, s * 0.6, z + 0.03)], [0.075, 0.07, 0.055, 0.045, 0.032, 0.015], M("Octopus"), 10)]
    return out + put(cat_sitting("FurDark"), 0.82, 0.12, 0.88, 0)


def bollard():
    out = [lathe((0, 0, 0), [(0.27, 0), (0.272, 0.025), (0.25, 0.05), (0.2, 0.075), (0.165, 0.11), (0.148, 0.16), (0.142, 0.25), (0.148, 0.34), (0.175, 0.39), (0.215, 0.42), (0.245, 0.45), (0.255, 0.485), (0.245, 0.52), (0.21, 0.555), (0.14, 0.58), (0.06, 0.592), (0, 0.595)], "Iron", 40)] + [ball((math.cos(k * math.tau / 6 + 0.3) * 0.238, math.sin(k * math.tau / 6 + 0.3) * 0.238, 0.056), 0.02, M("Zinc"), detail=8) for k in range(6)]
    coil = [(math.cos(i * 0.6) * (0.17 + 0.004 * (i % 4)), math.sin(i * 0.6) * 0.17, 0.15 + i * 0.0052) for i in range(34)]
    return out + [tube(coil + [(0.3, -0.4, 0.04), (0.6, -0.5, 0.03)], [0.032] * 36, M("Rope"), 6)]


def pile():
    """One post of the pier: from the sea bed to a meter above the boards, with a rope's worth of wear."""
    out = [tube([(0.03, 0, -2.4), (0, 0.02, -0.5), (0.02, 0, 0.95)], [0.19, 0.17, 0.155], M("WoodWet"), 10), drum((0.02, 0, 0.93), 0.17, 0.06, "WoodGrey", 0.13, 10), drum((0.01, 0.01, -1.05), 0.2, 0.32, "Weed", 0.178, 10), ring((0.01, 0.01, 0.62), 0.165, 0.032, M("Rope")), ring((0.01, 0.01, 0.68), 0.163, 0.032, M("Rope"))]
    return out + [ball((math.cos(a) * 0.18, math.sin(a) * 0.18, rng.uniform(-0.95, -0.45)), (0.045, 0.045, 0.035), M("Barnacle"), detail=6) for a in [rng.random() * 6.28 for _ in range(9)]]


def pier_lantern():
    """A ship's lamp on a crooked post."""
    out = [tube([(0, 0, 0), (0.05, 0, 1.3), (-0.02, 0, 2.6), (0.1, -0.05, 3.05), (0.42, -0.1, 3.12)], [0.1, 0.085, 0.075, 0.06, 0.05], M("WoodGrey"), 9), tube([(0, 0, 2.35), (0.2, -0.05, 2.75), (0.3, -0.08, 3.05)], [0.03] * 3, M("Rust"), 6), ring((0.4, -0.1, 3.0), 0.05, 0.015, M("Iron"), (90, 0, 0))]
    out += [drum((0.4, -0.1, 2.86), 0.13, 0.06, "Rust", 0.05, 14), lathe((0.4, -0.1, 2.56), [(0.08, 0), (0.12, 0.08), (0.12, 0.22), (0.09, 0.3)], "LampGlow", 14), drum((0.4, -0.1, 2.5), 0.13, 0.06, "Rust", sides=14)]
    out += [ring((0.4, -0.1, z), 0.135, 0.012, M("Iron")) for z in (2.65, 2.78)] + [tube([(0.4 + math.cos(a) * 0.14, -0.1 + math.sin(a) * 0.14, 2.52), (0.4 + math.cos(a) * 0.14, -0.1 + math.sin(a) * 0.14, 2.88)], [0.009, 0.009], M("Iron"), 4) for a in (0.4, 1.97, 3.54, 5.11)]
    return out + [ring((0.02, 0, 1.1 + 0.05 * i), 0.1, 0.027, M("Rope")) for i in range(4)] + leaves([drum((0, 0, 0), 0.14, 0.05, "Weed", 0.1, 8)], 12, 0.1, ("Weed",))


def captain():
    """Founder of the town, in stone. He saw the rock very well. His hair is a piece of its own."""
    out = [lathe((0, 0, 0), [(0.95, 0), (0.95, 0.16), (0.84, 0.2), (0.78, 0.85), (0.88, 0.95), (0.88, 1.06), (0, 1.06)], "StoneLight", 8), block((0, -0.77, 0.55), (0.85, 0.06, 0.42), "Gold", 0.02)]
    body = [ball((0, 0, 2.05), (0.4, 0.31, 0.46)), ball((0, -0.06, 1.85), (0.42, 0.36, 0.34)), tube([(0, 0, 2.35), (0, 0, 2.6)], [0.17, 0.15]), ball((0, -0.03, 2.82), (0.25, 0.24, 0.28)), tube([(-0.18, 0, 1.75), (-0.2, 0, 1.12)], [0.17, 0.14]), ball((-0.2, -0.1, 1.12), (0.13, 0.22, 0.09)),
            tube([(0.36, -0.02, 2.3), (0.7, -0.1, 2.42), (0.62, -0.25, 2.72), (0.3, -0.32, 2.92)], [0.13, 0.115, 0.095, 0.08]), tube([(-0.36, 0, 2.3), (-0.62, 0.02, 2.0), (-0.42, -0.22, 1.82)], [0.13, 0.115, 0.1]), ball((0.2, -0.32, 2.98), (0.14, 0.06, 0.035)), ball((0, -0.24, 2.62), (0.2, 0.13, 0.2)), ball((0, -0.27, 2.82), (0.06, 0.08, 0.06))]
    out += [melt(body, M("Verdigris"), 0.035, 5, 0.5), tube([(0.18, 0, 1.75), (0.18, 0, 1.08)], [0.1, 0.05], M("Wood"), 9), ring((0.18, 0, 1.68), 0.12, 0.03, M("Gold"))]
    out += [ball((s * 0.1, -0.225, 2.88), (0.05, 0.035, 0.05), M("VerdigrisPale"), detail=10) for s in (-1, 1)] + [ball((s * 0.1, -0.255, 2.88), 0.016, M("Rubber"), detail=6) for s in (-1, 1)] + [ball((s * 0.13, -0.32, 2.36 - 0.2 * i), 0.035, M("Gold"), detail=8) for s in (-1, 1) for i in range(3)]
    return out + fish(0.55, ("Gold", "Gold"), (-0.72, -0.3, 1.78), 10, 0)


def toupee():
    """The captain's pride. It sits at z = 0."""
    core = ball((0, 0, 0.03), (0.25, 0.25, 0.13), M("Ginger"), detail=16)
    out = [core] + leaves([core], 330, 0.13, ("Ginger", "Orange", "Rust"), 0.0)
    return out + [tube([(0.12, -0.2, 0.09), (-0.05, -0.31, 0.12), (-0.18, -0.27, 0.05), (-0.13, -0.24, -0.02)], [0.05, 0.05, 0.035, 0.012], M("Ginger"), 8)]


def crane():
    """Wooden harbor crane, holding a bathtub since Tuesday."""
    out = [drum((0, 0, 0), 1.05, 0.35, "Stone", 0.95, 20), tube([(0, 0, 0.3), (0, 0, 4.2)], [0.24, 0.19], M("WoodGrey"), 10), block((0.95, 0, 3.85), (4.4, 0.26, 0.28), "WoodSand", 0.04, (0, -14, 0)), tube([(0, 0, 1.7), (2.2, 0, 4.1)], [0.11, 0.1], M("WoodSand"), 8), tube([(0, 0, 4.2), (3.05, 0, 4.42)], [0.018, 0.018], M("Rope"), 5)]
    out += [block((s * 0.1, 0, 1.3), (0.06, 0.62, 0.5), "WoodSand", 0.02) for s in (-3, 3)] + [tube([(-0.3, 0, 1.3), (0.3, 0, 1.3)], [0.17, 0.17], M("Rope"), 12), ring((-0.42, 0, 1.3), 0.34, 0.035, M("Rust"), (0, 90, 0)), ring((3.02, 0, 4.25), 0.17, 0.05, M("Rust"), (90, 0, 0))]
    out += [tube([(3.05, 0, 4.2), (3.05, 0, 3.0)], [0.022, 0.022], M("Rope"), 5)] + [tube([(3.05, 0, 3.0), (3.05 + s * 0.75, e * 0.3, 2.35)], [0.016, 0.016], M("Rope"), 4) for s in (-1, 1) for e in (-1, 1)]
    tub = lathe((0, 0, 0), [(0.2, 0), (0.44, 0.08), (0.52, 0.5), (0.58, 0.55), (0.52, 0.57), (0.46, 0.5), (0.4, 0.14), (0, 0.12)], "TrimWhite", 24)
    tub.scale = (1.55, 0.78, 1.0)
    tub.location = (3.05, 0, 1.85)
    out += [tub, ball((3.0, 0, 2.33), (0.66, 0.32, 0.1), M("IceWhite"), detail=12)] + [ball((3.05 + s * 0.42, e * 0.22, 1.82), (0.06, 0.06, 0.1), M("Gold"), detail=8) for s in (-1, 1) for e in (-1, 1)] + [ball((2.75 + 0.13 * i, rng.uniform(-0.18, 0.18), 2.42), rng.uniform(0.06, 0.11), M("IceWhite"), detail=8) for i in range(6)]
    return out + small(duck(), 0.4, (3.3, -0.05, 2.36)) + buoy_ring((0, -0.24, 2.6), 0.3)


def small(parts, k, at):
    obj = put(parts, 0, 0, 0)[0]
    obj.scale = (k, k, k)
    obj.location = at
    select(obj)
    bpy.ops.object.transform_apply()
    return [obj]


def buoy():
    """Floats at z = 0, with a lamp and a bell."""
    out = [lathe((0, 0, -0.45), [(0.2, 0), (0.62, 0.18), (0.7, 0.45), (0.62, 0.68), (0.3, 0.8), (0, 0.82)], "RedPaint", 22), lathe((0, 0, -0.06), [(0.705, 0), (0.712, 0.07), (0.69, 0.14)], "TrimWhite", 22)]
    out += [tube([(math.cos(a) * 0.42, math.sin(a) * 0.42, 0.32), (math.cos(a) * 0.14, math.sin(a) * 0.14, 1.55)], [0.035, 0.03], M("Rust"), 6) for a in (0.5, 2.07, 3.64, 5.21)] + [ring((0, 0, 0.95), 0.27, 0.022, M("Rust")), drum((0, 0, 1.52), 0.2, 0.06, "Rust", sides=14), lathe((0, 0, 1.58), [(0.1, 0), (0.13, 0.12), (0.1, 0.24), (0, 0.28)], "LampGlow", 14), lathe((0, 0, 1.0), [(0.15, 0), (0.12, 0.08), (0.07, 0.22), (0, 0.25)], "Gold", 14)]
    return out + put(gull(k=0.95), 0.36, -0.2, 0.32, 0.6)


def net_hut():
    """Tall, tarred, narrow, and leaning on its neighbour."""
    w, d, h = 2.3, 2.6, 4.6
    out = [block((0, 0, h / 2), (w - 0.08, d - 0.08, h), "WoodTar", 0)] + boards(0, -d / 2, 0, w, h, ("WoodTar", "WoodTar", "WoodWet"), 0.25) + boards(0, d / 2, 0, w, h, ("WoodTar", "WoodWet"), 0.25, 2)
    for s in (-1, 1):
        out += boards(s * w / 2, 0, 0, d, h, ("WoodTar", "WoodTar", "WoodWet"), 0.25, s)
    out += gable(w, d, 1.5, h, "WoodTar", "ClayRoofRed", 0, 0.22, "WoodRose")
    out += [block((0, -d / 2 - 0.05, 1.05), (1.05, 0.07, 2.05), "WoodSea", 0.02), block((0, -d / 2 - 0.1, 1.05), (1.1, 0.05, 0.12), "WoodGrey", 0.01, (0, 58, 0)), block((0, -d / 2 - 0.05, 3.3), (0.95, 0.07, 1.2), "WoodRose", 0.02), block((0, -d / 2 - 0.3, 4.55), (0.14, 0.9, 0.14), "WoodSand", 0.02), tube([(0, -d / 2 - 0.65, 4.5), (0, -d / 2 - 0.65, 2.9)], [0.014, 0.014], M("Rope"), 4)]
    out += fish(0.55, at=(0, -d / 2 - 0.65, 2.9), tilt=90) + buoy_ring((0.72, -d / 2 - 0.12, 2.35), 0.24) + put(net([(-1.0, -0.1, 3.0), (1.0, -0.1, 3.1), (-0.9, -0.35, 0.4), (0.9, -0.35, 0.3)], 0.22, 0.2, "Weed"), w / 2 + 0.03, 0, 0, 1)
    return out


def welcome_arch():
    """Over the start of the pier. The words are added in Godot, twice."""
    out = [tube([(s * 2.75, 0, -0.2), (s * 2.8, 0, 2.0), (s * 2.62, 0, 4.3)], [0.17, 0.15, 0.13], M("WoodGrey"), 10) for s in (-1, 1)]
    out += [block((0, -0.02, 3.6), (6.3, 0.14, 0.95), "WoodSea", 0.03, (0, -1.5, 0))] + [block((0, -0.02, 3.6 + e * 0.5), (6.5, 0.2, 0.1), "WoodSun", 0.02, (0, -1.5, 0)) for e in (-1, 1)]
    out += put(anchor_of(1.1, "Gold"), 0, 0, 4.05, 0, 6) + [ring((s * 2.76, 0, 1.0 + 0.06 * i), 0.165, 0.034, M("Rope")) for s in (-1, 1) for i in range(5)]
    for s in (-1, 1):
        out += [tube([(s * 2.65, 0, 2.9), (s * 2.1, -0.02, 3.2)], [0.05, 0.05], M("WoodGrey"), 7)] + buoy_ring((s * 2.76, -0.2, 1.9), 0.3)
        out += [tube([(s * 2.35, -0.12, 3.1), (s * 2.35, -0.14, 2.88)], [0.012, 0.012], M("Iron"), 5), lathe((s * 2.35, -0.14, 2.6), [(0.09, 0), (0.12, 0.06), (0.12, 0.2), (0.05, 0.29)], "LampGlow", 12), drum((s * 2.35, -0.14, 2.84), 0.14, 0.06, "Rust", 0.05, 12)]
    return out


def leaning_light():
    """It leans, so they gave it a crutch. Then the crutch leaned."""
    def wide(z):
        return 2.6 - 0.075 * z
    tower = []
    for i in range(9):
        tower.append(drum((0, 0, i * 1.7), wide(i * 1.7), 1.7, "TrimRed" if i % 2 else "TrimWhite", wide((i + 1) * 1.7), 36))
    tower += [lathe((0, 0, 15.3), [(1.5, 0), (2.2, 0.5), (2.2, 0.7), (0, 0.7)], "Iron", 28), drum((0, 0, 16.0), 0.95, 1.5, "LampGlow", sides=16), lathe((0, 0, 17.5), [(1.5, 0), (1.45, 0.15), (0.9, 0.9), (0.2, 1.25), (0.2, 1.6), (0, 1.7)], "RedPaint", 24), ring((0, 0, 16.7), 2.1, 0.05, M("Iron"))]
    tower += [block((math.cos(math.tau * i / 14) * 2.1, math.sin(math.tau * i / 14) * 2.1, 16.35), (0.07, 0.07, 0.8), "Iron", 0) for i in range(14)]
    for z in (4, 7.5, 11):
        tower += window(0, -wide(z) + 0.05, z, 0.8, 1.1, None, box=False, curtain=None)
    tower += put([block((0, 0, 0), (2.6, 0.1, 0.8), "PlasterPink", 0.05), block((0, -0.03, 0), (0.8, 0.1, 0.78), "Skin", 0.05)], 0.5, -wide(9) - 0.02, 9.2, 0, 24)
    out = put(tower, 0, 0, 0, 0, 15)
    out += [ball((rng.uniform(-6, 7), rng.uniform(-3, 4), -0.6), (rng.uniform(1.5, 3.4), rng.uniform(1.5, 3), rng.uniform(1.0, 2.0)), M("Stone"), (rng.uniform(-20, 20), rng.uniform(-20, 20), 0), 9) for _ in range(12)]
    # crutch, books under its foot, and a small house that pulls the other way
    out += [tube([(8.2, 0, 0.8), (3.9, 0, 11.2)], [0.3, 0.26], M("WoodSand"), 8), block((3.8, 0, 11.4), (1.9, 0.8, 0.5), "ClothRed", 0.18, (0, 15, 0)), block((5.9, 0, 6.3), (1.6, 0.35, 0.3), "WoodSand", 0.05, (0, 22, 0))] + [block((8.3 + rng.uniform(-0.15, 0.15), 0, 0.25 + i * 0.26 - 0.6), (1.6, 1.2, 0.24), ("Teal", "Mustard", "RedPaint", "SignBlue")[i], 0.03, (0, 0, rng.uniform(-14, 14))) for i in range(4)]
    out += [tube([(3.6, -0.2, 14.6), (-3, -0.2, 7.5), (-8.2, -0.2, 2.6)], [0.07] * 3, M("Rope"), 6), block((-9.4, 0, 1.3), (3.0, 2.6, 2.6), "White", 0.05)] + put(gable(3.0, 2.6, 1.5, 0, "White", "ClayRoofBlue"), -9.4, 0, 2.6) + put(window(0, 0, 0, 0.9, 1.0, None, box=False), -9.4, -1.3, 1.5)
    return out


def jump_fish():
    return fish(0.9, at=(-0.45, 0, 0))


HOMES = {f.__name__: f for f in (houseboat, fishhouse, submarine)}
SHOPS = {f.__name__: f for f in (har_bait, har_knots, har_anchor, har_chips)}
PIECES = {**HOMES, **SHOPS, **{f.__name__: f for f in (dry_dock, trawler, rowboat, sunk_boat, net_rack, fish_crates, barrels, bollard, pile, pier_lantern, captain, toupee, crane, buoy, net_hut, welcome_arch, leaning_light, jump_fish, gull_body, gull_wing, gull_sit)}}
