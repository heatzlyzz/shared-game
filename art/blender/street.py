"""The roundabout: five house fronts, street furniture and trees.

Output path ending in all.glb builds everything next to it, <name>.glb one piece, <name>+<name>.glb several.
Fronts face -Y (+Z in Godot). Every front door is at x = 0 on the front wall, at y = -depth / 2.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from street_kit import *
import street_props
import snow_town
import snow_tree
import street_secrets
import street_shops
import street_gaps
import street_alps
import street_harbor
import street_corner

VIEW = float(os.environ.get("VIEW", 24))  # which side the preview is taken from
OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]


def prism(width, depth, height, z, mat, y=0.0):
    """Triangular end wall under a gable roof; the ridge runs front to back."""
    w, d = width / 2, depth / 2
    verts = [(-w, y - d, z), (w, y - d, z), (0, y - d, z + height), (-w, y + d, z), (w, y + d, z), (0, y + d, z + height)]
    return [solid(verts, [(0, 1, 2), (4, 3, 5), (0, 3, 4, 1)], mat, smooth=False)]


def shingles(width, depth, height, z, mats, y, over, tile=0.44):
    """Rows of round-ended tiles, each a little different; a few have slipped."""
    slope = math.hypot(width / 2, height)
    cos, sin = width / 2 / slope, height / slope
    rows, columns = max(4, round(slope / 0.4)), round((depth + over * 2) / tile)
    step, tile = (slope + over) / rows, (depth + over * 2) / columns
    outline = [(-0.47, 0.32), (-0.33, 0.1), (0, 0), (0.33, 0.1), (0.47, 0.32), (0.47, 1.35), (-0.47, 1.35)]
    verts, faces, names = [], [], []
    for s in (-1, 1):
        for i in range(rows):
            for j in range(columns + i % 2):
                half = i % 2 == 1
                left, right = (0.0 if half and j == 0 else -0.5), (0.0 if half and j == columns else 0.5)
                skew = rng.uniform(-0.03, 0.03) if rng.random() > 0.05 else rng.choice((-0.16, 0.16))
                lift = rng.uniform(0, 0.02)
                n = len(verts)
                for thick in (0.0, 0.055):
                    for u, v in outline:
                        u, v = min(max(u, left), right) * tile + skew * v * tile, v * step
                        t = i * step - over + v - 0.03
                        up = 0.06 + lift + thick + 0.07 * (1 - v / step / 1.35)
                        along = y - depth / 2 - over + (j + 0.5 - (i % 2) * 0.5) * tile + u
                        verts.append((s * (width / 2 - t * cos + up * sin), along, z + t * sin + up * cos))
                count = len(outline)
                top = tuple(n + count + k for k in range(count))
                faces.append(top[::-1] if s > 0 else top)
                for k in range(4):
                    side = (n + k, n + k + 1, n + count + k + 1, n + count + k)
                    faces.append(side[::-1] if s > 0 else side)
                names += [mats[1] if rng.random() < 0.28 else mats[0]] * 5
    return [solid(verts, faces, names)]


def gable(width, depth, height, z, wall, roof, y=0.0, over=0.4, trim="Trim"):
    out = prism(width, depth, height, z, wall, y) + shingles(width, depth, height, z, (roof, roof + "2"), y, over)
    slope = math.hypot(width / 2, height)
    angle = math.degrees(math.atan2(height, width / 2))
    cos, sin = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    for s in (-1, 1):
        t = (slope - over) / 2
        cx, cz = s * (width / 2 - t * cos), z + t * sin
        pieces = 8
        for i in range(pieces):  # underlay in short pieces, so that the roof can sag
            deep = (depth + over * 2 - 0.04) / pieces
            out.append(block((cx, y - depth / 2 - over + 0.02 + (i + 0.5) * deep, cz), (slope + over, deep, 0.07), roof, 0, (0, s * angle, 0)))
        out += [block((cx, y + end * (depth / 2 + over), cz + 0.03), (slope + over + 0.06, 0.1, 0.24), trim, 0.025, (0, s * angle, 0)) for end in (-1, 1)]
        gx, gz = s * (width / 2 + over * cos + 0.05), z - over * sin + 0.02
        out.append(tube([(gx, y - depth / 2 - over, gz), (gx, y + depth / 2 + over, gz)], [0.075, 0.075], M(trim), 8))  # gutter
    caps = round(depth / 0.5)
    return out + [ball((0, y - depth / 2 - over + (depth + over * 2) * i / caps, z + height + 0.12), (0.17, 0.32, 0.12), M(roof if i % 3 else roof + "2"), detail=10) for i in range(caps + 1)]


def downpipe(x, y, top, mat="Trim", out=0.45):
    """From the gutter to the ground beside a corner."""
    s = 1 if x > 0 else -1
    pipe = [tube([(x + s * out, y + 0.1, top + 0.05), (x + s * 0.12, y + 0.02, top - 0.4), (x + s * 0.12, y, top - 0.7)], [0.05, 0.05, 0.05], M(mat), 8), drum((x + s * 0.12, y, 0.25), 0.05, top - 0.9, mat, sides=10),
            tube([(x + s * 0.12, y, 0.28), (x + s * 0.14, y - 0.06, 0.12), (x + s * 0.2, y - 0.25, 0.08)], [0.05, 0.05, 0.055], M(mat), 8)]
    return pipe + [ring((x + s * 0.12, y, 0.5 + i * (top - 1.4) / 2), 0.055, 0.018, M(mat)) for i in range(3)]


def drape(s, w, h, mat):
    """One curtain, pulled aside and tied; hangs just in front of the glowing pane."""
    nu, nv = 13, 8
    verts = []
    for j in range(nv):
        v = j / (nv - 1)
        tie = 1 - 0.3 * math.sin(math.pi * min(v / 0.75, 1)) + 0.12 * (1 - v)
        verts += [(s * (w / 2 - i / (nu - 1) * w * 0.33 * tie), -0.103 - 0.007 * math.sin(i / (nu - 1) * 30 + j * 0.15), (v - 0.5) * h) for i in range(nu)]
    faces = [(j * nu + i, j * nu + i + 1, (j + 1) * nu + i + 1, (j + 1) * nu + i) for j in range(nv - 1) for i in range(nu - 1)]
    return solid(verts, faces if s < 0 else [f[::-1] for f in faces], mat)


def on_sill(w, h):
    """What stands behind the glass, dark against the light."""
    z, x, y, flat = -h / 2, rng.uniform(-0.12, 0.12) * w, -0.1, 0.008
    kind = rng.choice(("plant", "cat", "lamp", "books", "vase", "", ""))
    if kind == "plant":
        return [plate((x, y, z), [(-0.06, 0), (0.06, 0), (0.08, 0.12), (-0.08, 0.12)], flat, "Shadowy")] + [plate((x, y, z + 0.1), [(0, 0), (0.035, 0.12), (0, 0.24), (-0.035, 0.12)], flat, "Shadowy", (0, a, 0)) for a in (-55, -25, 5, 32, 60)]
    if kind == "cat":  # sits and looks out
        return [ball((x, y, z + 0.12), (0.1, flat, 0.14), M("Shadowy"), detail=14), ball((x, y, z + 0.29), (0.07, flat, 0.06), M("Shadowy"), detail=14), tube([(x + 0.07, y, z + 0.03), (x + 0.17, y, z + 0.05), (x + 0.16, y, z + 0.17)], [0.018, 0.018, 0.012], M("Shadowy"), 8)] \
            + [plate((x + s * 0.04, y, z + 0.32), [(-0.03, 0), (0.03, 0), (s * 0.015, 0.07)], flat, "Shadowy") for s in (-1, 1)]
    if kind == "lamp":
        return [plate((x, y, z), [(-0.05, 0), (0.05, 0), (0.012, 0.03), (0.012, 0.2), (-0.012, 0.2), (-0.012, 0.03)], flat, "Shadowy"), plate((x, y, z + 0.18), [(-0.13, 0), (0.13, 0), (0.07, 0.17), (-0.07, 0.17)], flat, "CurtainCream")]
    if kind == "books":
        return [plate((x - 0.15 + i * 0.055, y, z), [(-0.024, 0), (0.024, 0), (0.024, 0.17 + i % 3 * 0.03), (-0.024, 0.17 + i % 3 * 0.03)], flat, "Shadowy" if i % 2 else "CurtainRed", (0, 12 if i == 5 else 0, 0)) for i in range(6)]
    if kind == "vase":
        return [plate((x, y, z), [(-0.04, 0), (0.04, 0), (0.07, 0.09), (0.03, 0.17), (0.045, 0.2), (-0.045, 0.2), (-0.03, 0.17), (-0.07, 0.09)], flat, "Shadowy")]
    return []


def window(x, y, z, w=1.0, h=1.2, shutters=None, lit=True, box=True, side=0, curtain="CurtainCream", trim="Trim"):
    """side 0 is on the front wall; 1 and -1 are the right and left walls."""
    out = [pane(0, -0.0955, 0, w, h, kind=0 if lit else 2), block((0, -0.13, 0), (0.045, 0.05, h), trim, 0.01), block((0, -0.13, h * 0.12), (w, 0.05, 0.045), trim, 0.01),
           block((0, -0.16, -h / 2 - 0.1), (w + 0.36, 0.3, 0.09), trim, 0.03), block((0, -0.1, h / 2 + 0.09), (w + 0.26, 0.2, 0.15), trim, 0.03), block((0, -0.13, h / 2 + 0.19), (w + 0.38, 0.28, 0.06), trim, 0.02)]
    out += [block((s * (w / 2 + 0.06), -0.08, 0), (0.13, 0.18, h + 0.06), trim, 0.025) for s in (-1, 1)]
    if lit:
        if curtain:
            out += [drape(s, w, h, curtain) for s in (-1, 1)] + [block((0, -0.108, h / 2 - 0.07), (w, 0.012, 0.15), curtain, 0)]
        out += on_sill(w, h)
    if shutters:
        for s in (-1, 1):
            cx, before = s * (w / 2 + 0.35), len(out)
            out += [block((cx, -0.04, 0), (0.4, 0.05, h + 0.1), shutters, 0.02)] + [block((cx + e * 0.17, -0.08, 0), (0.06, 0.06, h + 0.1), shutters, 0.015) for e in (-1, 1)] \
                + [block((cx, -0.08, e * (h / 2 + 0.01)), (0.36, 0.06, 0.08), shutters, 0.015) for e in (-1, 0, 1)] + [block((cx, -0.078, -h / 2 + 0.12 + (i + 0.5) * (h - 0.2) / 9), (0.3, 0.05, 0.05), shutters, 0, (38, 0, 0)) for i in range(9)]
            if rng.random() < 0.22:  # hangs from its last hinge
                loose = join(out[before:])
                del out[before:]
                pivot(loose, (cx - s * 0.2, -0.06, h / 2))
                loose.rotation_euler.y = math.radians(s * rng.uniform(4, 8))
                out.append(loose)
    if box:
        out += [block((0, -0.31, -h / 2 - 0.05), (w + 0.04, 0.26, 0.2), "Wood", 0.03), block((0, -0.31, -h / 2 + 0.03), (w + 0.1, 0.3, 0.04), "Wood", 0.015)]
        out += [block((s * w * 0.36, -0.24, -h / 2 - 0.2), (0.06, 0.2, 0.14), "Iron", 0.02) for s in (-1, 1)] + flower_heap((0, -0.32, -h / 2 + 0.05), (w * 0.96, 0.24, 0.2), round(w * 11), 0.07)
        out += leaves([block((0, -0.44, -h / 2 - 0.02), (w * 0.9, 0.02, 0.2), "Leaf", 0)], 26, 0.09)  # trailing ivy
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.rotation_euler.z = math.radians(90 * side)
    obj.location = (x, y, z)
    return [obj]


def lantern(x, y, z, metal="Iron"):
    """Hangs from a curly bracket on the wall behind it."""
    out = [block((x, y - 0.02, z + 0.1), (0.1, 0.04, 0.26), metal, 0.015), tube([(x, y - 0.03, z + 0.06), (x, y - 0.14, z + 0.2), (x, y - 0.2, z + 0.14)], [0.016, 0.016, 0.014], M(metal), 8),
           drum((x, y - 0.2, z - 0.14), 0.05, 0.2, "LampGlow", 0.07, 6), drum((x, y - 0.2, z + 0.06), 0.1, 0.07, metal, 0.02, 6), drum((x, y - 0.2, z - 0.17), 0.06, 0.03, metal, sides=6)]
    for i in range(6):
        cos, sin = math.cos(math.tau * i / 6), math.sin(math.tau * i / 6)
        out.append(tube([(x + cos * 0.052, y - 0.2 + sin * 0.052, z - 0.15), (x + cos * 0.073, y - 0.2 + sin * 0.073, z + 0.07)], [0.007, 0.007], M(metal), 4))
    return out


def pot_plant(x, y, z, kind="ball", pot="ClayRoofRed2", k=1.0):
    out = [lathe((x, y, z), [(0, 0), (0.13 * k, 0), (0.18 * k, 0.24 * k), (0.21 * k, 0.24 * k), (0.21 * k, 0.31 * k), (0.17 * k, 0.31 * k), (0.16 * k, 0.27 * k), (0, 0.27 * k)], pot, 18)]
    if kind == "ball":
        bush = [drum((x, y, z + 0.25 * k), 0.025, 0.35 * k, "Bark", sides=8), ball((x, y, z + 0.75 * k), 0.24 * k, M("LeafDark"), detail=12)]
        return out + bush + leaves(bush[1:], 200, 0.1)
    if kind == "cone":
        bush = [ball((x, y, z + c * k), r * k, M("LeafDark"), detail=12) for c, r in ((0.45, 0.2), (0.75, 0.15), (0.99, 0.1))]
        return out + [part for b, n in zip(bush, (130, 90, 60)) for part in [b] + leaves([b], n, 0.09)]
    return out + flower_heap((x, y, z + 0.28 * k), (0.36 * k, 0.36 * k, 0.2 * k), 12, 0.07)


def door(y, color, z=0.3, metal="Gold", light="Iron", pots="ball", pot="ClayRoofRed2"):
    """Steps, frame, arched light, panels, knocker, letter slot, lanterns and plant pots."""
    out = [block((s * 0.61, y - 0.03, z + 1.12), (0.18, 0.22, 2.26), "Trim", 0.03) for s in (-1, 1)] + [block((s * 0.61, y - 0.06, z + 0.12), (0.23, 0.26, 0.26), "Trim", 0.03) for s in (-1, 1)]
    out += [block((0, y - 0.03, z + 2.18), (1.44, 0.24, 0.12), "Trim", 0.03), block((0, y - 0.05, z + 1.06), (1.06, 0.08, 2.12), color, 0.01), block((0, y - 0.13, z + 0.09), (0.98, 0.02, 0.14), metal, 0.005)]
    for s in (-1, 1):
        out += [block((s * 0.47, y - 0.1, z + 1.08), (0.12, 0.05, 2.06), color, 0.015), block((0, y - 0.1, z + (1.09 + s * 0.96)), (0.94, 0.05, 0.18), color, 0.015)]
        out += [block((s * 0.21, y - 0.1, z + (low + high) / 2), (0.28, 0.05, high - low - 0.12), color, 0.03) for low, high in ((0.22, 0.82), (1.16, 1.94))]
    out += [block((0, y - 0.1, z + 1.09), (0.12, 0.05, 2.0), color, 0.015), block((0, y - 0.1, z + 0.99), (0.94, 0.05, 0.2), color, 0.015), block((0, y - 0.13, z + 0.99), (0.3, 0.02, 0.075), metal, 0.01),
            ball((0.45, y - 0.19, z + 1.01), 0.048, M(metal), detail=14), ball((0.45, y - 0.14, z + 1.01), (0.03, 0.06, 0.03), M(metal), detail=10), ring((0, y - 0.15, z + 1.42), 0.062, 0.016, M(metal), (90, 0, 0)), ball((0, y - 0.14, z + 1.49), 0.035, M(metal), detail=10),
            ball((0.61, y - 0.15, z + 1.15), (0.035, 0.02, 0.035), M(metal), detail=10)]
    # arched light with spokes
    out += [plate((0, y - 0.02, z + 2.22), arc(0.72, 0, 180, 16, 0.74), 0.2, "Trim"), plate((0, y - 0.11, z + 2.25), arc(0.57, 0, 180, 16, 0.72), 0.06, "WindowGlow"), ball((0, y - 0.13, z + 2.25), (0.14, 0.05, 0.1), M("Trim"), detail=12)]
    out += [tube([(0, y - 0.15, z + 2.25), (math.cos(math.radians(a)) * 0.57, y - 0.15, z + 2.25 + math.sin(math.radians(a)) * 0.41)], [0.016, 0.016], M("Trim"), 6) for a in (45, 90, 135)]
    out += [block((0, y - 0.7, z / 2 - 0.02), (2.0, 1.4, z - 0.04), "Stone", 0.04), block((0, y - 0.72, z - 0.035), (2.1, 1.48, 0.07), "Stone", 0.03), block((0, y - 1.55, z / 4 - 0.02), (2.3, 0.6, z / 2 - 0.04), "Stone", 0.04), block((0, y - 1.57, z / 2 - 0.035), (2.4, 0.66, 0.07), "Stone", 0.03),
            block((0, y - 0.6, z + 0.02), (1.0, 0.56, 0.035), "Wood", 0.01), block((0, y - 0.6, z + 0.03), (0.88, 0.44, 0.03), "Mustard", 0.01)]
    for s in (-1, 1):
        out += lantern(s * 1.0, y - 0.02, z + 1.75, light) + pot_plant(s * 0.82, y - 1.05, z, pots, pot, 0.8)
    return out


def chimney(x, y, z, height, mat="Brick", pots=2, lean=0.05):
    """Built in courses that wander a little, wider at the top."""
    out, courses = [], 5
    for i in range(courses):
        k = 0.84 - 0.05 * i + (0.16 if i == courses - 1 else 0)
        x += rng.uniform(0.4, 1.0) * lean
        out.append(block((x, y, z + height * (i + 0.5) / courses), (k, k * 0.86, height / courses + 0.03), mat, 0.03, (0, math.degrees(lean) * 0.8 * (1 if i % 2 else -0.4), rng.uniform(-4, 4))))
    out += [block((x, y, z + height + 0.03), (1.08, 0.94, 0.14), "Stone", 0.04, (0, 3, 0)), block((x, y, z + height + 0.14), (0.9, 0.78, 0.1), "Stone", 0.03, (0, 3, 0))]
    for i in range(pots):
        h = 0.48 - i * 0.12
        out.append(lathe((x + (i - (pots - 1) / 2) * 0.38, y, z + height + 0.17), [(0.16, 0), (0.12, 0.1), (0.11, h - 0.1), (0.16, h - 0.06), (0.16, h), (0.1, h), (0.09, 0.15)], "ClayRoofRed2", 14))
    return out



def shell(w, d, h, mat, base="Stone", corner="StoneLight", quoins=True):
    out = [block((0, 0, h / 2), (w, d, h), mat, 0.02), block((0, 0, 0.16), (w + 0.16, d + 0.16, 0.32), base, 0.03), block((0, 0, 0.36), (w + 0.22, d + 0.22, 0.08), base, 0.03), block((0, 0, h - 0.12), (w + 0.14, d + 0.14, 0.16), "Trim", 0.03), block((0, 0, h), (w + 0.26, d + 0.26, 0.09), "Trim", 0.03)]
    if not quoins:
        return out + [block((sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), h / 2 + 0.15), (0.24, 0.24, h - 0.5), corner, 0.025) for sx in (-1, 1) for sy in (-1, 1)]
    for sx in (-1, 1):
        for sy in (-1, 1):
            for i in range(int((h - 0.5) / 0.4)):
                k = 0.46 if i % 2 else 0.3
                out.append(block((sx * (w / 2 - k / 2 + 0.05), sy * (d / 2 - (0.76 - k) / 2 + 0.05), 0.62 + i * 0.4), (k, 0.76 - k, 0.35), corner, 0.035))
    return out


def ivy(x, y, z, w, h, count):
    """Climbs a front wall on thin stems, thinner toward the top."""
    out, pads = [], []
    for i in range(count // 5):
        px, pz, points = x + rng.uniform(-0.3, 0.3) * w, z, []
        for _ in range(9):
            points.append((px, y - 0.02, pz))
            px, pz = px + rng.uniform(-0.17, 0.17) * w, pz + h / 8 * rng.uniform(0.5, 1.0)
        out.append(tube(points, [0.02 - 0.0015 * k for k in range(9)], M("Bark"), 4))
        for a, _, c in points:
            k = rng.uniform(0.12, 0.28)
            pads.append(solid([(a - k, y - 0.01, c - k), (a + k, y - 0.01, c - k), (a + k, y - 0.01, c + k), (a - k, y - 0.01, c + k)], [(0, 1, 2, 3)], "Leaf", smooth=False))
    green = leaves(pads, count * 22, 0.13, ("Leaf", "LeafLight", "LeafDark"), 0.04)
    for pad in pads:
        bpy.data.objects.remove(pad)
    return out + green



def wonk(parts, wall, depth, wide=0.05, sag=0.16, lean=0.0):
    """Walls that open toward the roof and a ridge that has settled: the whole house gets some character."""
    house = join(parts)
    pivot(house, (0, 0, 0))
    select(house)
    bpy.ops.object.transform_apply()
    for v in house.data.vertices:
        x, y, z = v.co
        k = min(z / wall, 1.5)
        v.co.x = x * (1 + wide * k) + lean * k
        v.co.y = y * (1 + wide * 0.4 * k)
        if z > wall:
            v.co.z = z - sag * max(0.0, 1 - (2 * y / depth) ** 2) * min((z - wall) / 1.5, 1.0)
    return [house]



def balcony(x, y, z, w, d, rail="Iron", floor="Stone"):
    """Slab with brackets and a railing."""
    out = [block((x, y - d / 2, z), (w, d, 0.12), floor, 0.03), block((x, y - d + 0.05, z + 0.72), (w, 0.07, 0.06), rail, 0.02)] + [block((x + s * (w / 2 - 0.04), y - d / 2, z + 0.72), (0.07, d, 0.06), rail, 0.02) for s in (-1, 1)]
    out += [block((x + s * w * 0.36, y - d * 0.3, z - 0.2), (0.1, d * 0.6, 0.3), floor, 0.05) for s in (-1, 1)]
    bars = round(w / 0.16)
    knob = [(0.018, 0), (0.018, 0.2), (0.045, 0.3), (0.018, 0.42), (0.018, 0.66)]
    out += [lathe((x - w / 2 + 0.05 + (w - 0.1) * i / bars, y - d + 0.05, z + 0.04), knob, rail, 6) for i in range(bars + 1)]
    return out + [lathe((x + s * (w / 2 - 0.04), y - d + 0.05 + (d - 0.1) * i / 4, z + 0.04), knob, rail, 6) for s in (-1, 1) for i in range(1, 4)]


def dormer(s, w, z, height, y, wall, roof, along=0.45):
    """Little window house on side `s` of a gable roof, looking out sideways."""
    x, base = w / 2 * (1 - along), z + height * along
    out = [block((x, 0, base + 0.35), (1.3, 1.25, 1.3), wall, 0.02)] + window(x + 0.65, 0, base + 0.45, 0.75, 0.75, box=False, side=1)
    out += [block((x, e * 0.38, base + 1.2), (1.75, 1.0, 0.09), roof, 0.03, (e * -35, 0, 0)) for e in (-1, 1)]
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.rotation_euler.z = 0 if s > 0 else math.pi
    obj.location.y = y
    return [obj]


def vane(x, y, z, topper):
    """Weathervane; `topper` is a cut-out in x and z."""
    return [drum((x, y, z), 0.03, 1.1, "Iron", 0.02, 8), ball((x, y, z + 0.5), 0.07, M("Gold"), detail=10), block((x, y, z + 0.72), (0.8, 0.03, 0.03), "Iron", 0), plate((x - 0.42, y, z + 0.72), [(0.08, 0.09), (-0.1, 0), (0.08, -0.09)], 0.03, "Gold"),
            block((x, y, z + 0.6), (0.03, 0.6, 0.03), "Iron", 0), plate((x, y, z + 1.05), topper, 0.04, "Gold")]


GOOSE_CUT = [(-0.5, 0.38), (-0.36, 0.44), (-0.28, 0.5), (-0.18, 0.44), (-0.16, 0.2), (0.0, 0.14), (0.3, 0.16), (0.46, 0.3), (0.42, 0.06), (0.24, -0.1), (-0.06, -0.12), (-0.25, 0.0), (-0.28, 0.32)]
FISH_CUT = [(-0.4, 0.08), (-0.2, 0.2), (0.08, 0.18), (0.28, 0.06), (0.46, 0.22), (0.42, 0.02), (0.46, -0.14), (0.28, -0.02), (0.06, -0.12), (-0.24, -0.1)]
HEN_CUT = [(-0.34, 0.26), (-0.24, 0.34), (-0.2, 0.44), (-0.1, 0.36), (-0.08, 0.2), (0.08, 0.1), (0.2, 0.36), (0.36, 0.42), (0.4, 0.2), (0.22, -0.06), (0, -0.14), (-0.18, -0.02), (-0.2, 0.18)]


def cottage():
    w, d, h = 8.4, 6.4, 3.1
    f = -d / 2
    out = shell(w, d, h, "ClayCream") + gable(w, d, 3.3, h, "ClayCream", "ClayRoofRed") + door(f, "DoorTeal", pots="flowers") + chimney(2.4, 0.8, h + 0.9, 2.5) + vane(0, f + 0.6, h + 3.3, HEN_CUT)
    for x in (-2.7, 2.7):
        out += window(x, f, 1.65, 1.35, 1.25, "Teal", curtain="CurtainRed")
    out += window(0, f, h + 1.3, 0.9, 0.85, "Teal", curtain="CurtainRed")
    for s in (-1, 1):
        out += window(s * w / 2, 0, 1.65, 1.2, 1.2, "Teal", side=s, curtain="CurtainRed") + downpipe(s * w / 2, f + 0.1, h - 0.1, "Wood", 0.3)
        # timber frame in the gable
        out += [block((s * 1.5, f - 0.03, h + 0.62), (0.15, 0.1, 1.15), "Wood", 0.02), block((s * 2.35, f - 0.03, h + 0.55), (0.14, 0.1, 1.2), "Wood", 0.02, (0, s * 42, 0)), block((s * 0.8, f - 0.03, h + 1.95), (0.14, 0.1, 0.8), "Wood", 0.02, (0, s * -35, 0))]
        out += [block((s * 1.15, f - 1.15, 1.55), (0.17, 0.17, 2.5), "Wood", 0.03), block((s * 1.15, f - 1.15, 0.36), (0.27, 0.27, 0.16), "Stone", 0.03), block((s * 1.15, f - 0.6, 2.72), (0.13, 1.2, 0.13), "Wood", 0.02), tube([(s * 1.15, f - 1.15, 2.2), (s * 0.98, f - 1.15, 2.5), (s * 0.7, f - 1.15, 2.76)], [0.05, 0.05, 0.05], M("Wood"), 8)]
    out += [block((0, f - 0.03, h + 0.2), (w - 0.4, 0.1, 0.16), "Wood", 0.02), block((0, f - 0.03, h + 1.82), (2.9, 0.1, 0.14), "Wood", 0.02), block((0, f - 0.03, h + 2.3), (0.14, 0.1, 0.9), "Wood", 0.02)]
    for cx, cz in ((-1.62, 0.8), (3.72, 2.3), (1.75, 0.65), (-3.6, 0.75)):  # bricks showing where the plaster fell off
        out += [block((cx + (i % 3 - 1) * 0.25 + (i // 3 % 2) * 0.12, f - 0.005, cz + (i // 3) * 0.12), (0.22, 0.05, 0.1), "Brick", 0.012) for i in range(7)]
    porch = shingles(2.5, 1.4, 0.72, 2.84, ("ClayRoofRed", "ClayRoofRed2"), f - 0.68, 0.18, 0.36) + [block((s * 0.62, f - 0.7, 3.16), (1.5, 1.7, 0.07), "Wood", 0.01, (0, s * 30, 0)) for s in (-1, 1)] + [ball((0, f - 0.7, 3.62), (0.12, 0.85, 0.09), M("ClayRoofRed2"), detail=10)]
    return wonk(out + porch + ivy(-3.75, f, 0.3, 1.1, 3.0, 34) + ivy(3.95, f - 0.02, 0.2, 0.5, 1.6, 12), h, d + 0.8, 0.06, 0.24)


def townhouse():
    w, d, h = 6.4, 6.2, 7.2
    f = -d / 2
    out = shell(w, d, h, "BrickPink", "Stone") + gable(w, d, 2.5, h, "BrickPink", "ClayRoofBlue") + door(f, "DoorMustard", pots="cone", pot="TrimWhite") + chimney(-1.9, 1.4, h + 0.9, 2.3, pots=2)
    out += dormer(1, w, h, 2.5, -0.6, "BrickPink", "ClayRoofBlue2") + dormer(-1, w, h, 2.5, -1.0, "BrickPink", "ClayRoofBlue2")
    for x in (-2.05, 2.05):
        out += window(x, f, 1.8, 1.0, 1.4, "TrimWhite", curtain="CurtainBlue")
    for z in (4.5, 6.3):
        for x in (-2.05, 0, 2.05):
            if x or z > 5:
                out += window(x, f, z, 0.95, 1.15, "TrimWhite" if x else None, lit=(x + z) % 2 < 1.2, box=z < 5, curtain="CurtainBlue" if z < 5 else "CurtainRed")
    out += window(0, f, 4.55, 1.0, 1.45, None, box=False, curtain="CurtainRed") + balcony(0, f, 3.72, 1.9, 0.75) + pot_plant(-0.72, f - 0.45, 3.78, "ball", k=0.62) + pot_plant(0.7, f - 0.45, 3.78, "flowers", "Teal", 0.75)
    out += window(0, f, h + 1.15, 0.75, 0.75, None, box=False)
    n = 12
    for i in range(n):  # striped awning with a scalloped edge
        k = 2.88 / n
        x, mat = -1.44 + (i + 0.5) * k, "RedPaint" if i % 2 else "TrimWhite"
        verts = [(x - k / 2, f, 3.5), (x + k / 2, f, 3.5), (x + k / 2, f - 0.75, 3.27), (x - k / 2, f - 0.75, 3.27), (x + k / 2, f - 1.25, 2.92), (x - k / 2, f - 1.25, 2.92)] + [(x + k / 2 * math.cos(math.radians(a)), f - 1.27, 2.92 - 0.17 * math.sin(math.radians(a))) for a in range(0, 181, 30)]
        faces = [(0, 3, 2, 1), (3, 5, 4, 2), tuple(range(12, 5, -1))]
        out.append(solid(verts, faces + [q[::-1] for q in faces], mat, smooth=False))
    out += [tube([(s * 1.4, f, 2.5), (s * 1.4, f - 1.2, 2.88)], [0.02, 0.02], M("Iron"), 6) for s in (-1, 1)]
    out += [block((s * 2.15, f - 0.04, 3.55), (2.2, 0.2, 0.14), "TrimWhite", 0.03) for s in (-1, 1)] + [block((0, f - 0.04, 5.4), (w + 0.12, 0.2, 0.14), "TrimWhite", 0.03)] + [block((-2.9 + i * 0.645, f - 0.1, h - 0.3), (0.13, 0.22, 0.24), "TrimWhite", 0.05) for i in range(10)]
    for s in (-1, 1):
        out += window(s * w / 2, 0, 4.5, 1.0, 1.2, "TrimWhite", side=s) + window(s * w / 2, 0, 1.8, 1.0, 1.2, "TrimWhite", side=s) + downpipe(s * w / 2, f + 0.12, h, "Iron", 0.35)
    # satellite dish
    dish = lathe((0, 0, 0), [(0, 0), (0.2, 0.03), (0.38, 0.12), (0.4, 0.13), (0.38, 0.14), (0.2, 0.05), (0, 0.02)], "TrimWhite", 20)
    dish.rotation_euler = (math.radians(62), 0, math.radians(35))
    dish.location = (2.75, f - 0.3, h + 0.45)
    out += [dish, tube([(2.7, f, h + 0.2), (2.72, f - 0.18, h + 0.3), (2.75, f - 0.3, h + 0.46)], [0.025] * 3, M("Iron"), 6), tube([(2.75, f - 0.3, h + 0.45), (2.62, f - 0.55, h + 0.6)], [0.015, 0.015], M("Iron"), 6), ball((2.62, f - 0.56, h + 0.61), 0.05, M("RedPaint"), detail=8)]
    return wonk(out, h, d + 0.8, 0.07, 0.18, 0.06)


def manor():
    w, d, h = 11.0, 6.6, 5.9
    f = -d / 2
    out = shell(w, d, h, "Mint", quoins=False) + gable(w, d, 2.6, h, "Mint", "ClayRoofGreen") + door(f, "DoorRed", pots="ball", pot="TrimWhite") + chimney(-3.6, 1, h + 0.7, 2.6) + chimney(3.6, 1, h + 0.7, 2.6) + vane(0, f + 0.5, h + 2.65, [(x * 1.5, z * 1.5) for x, z in GOOSE_CUT])
    for x in (-4.0, -2.15, 2.15, 4.0):
        for z in (1.75, 4.45):
            out += window(x, f, z, 0.95, 1.4, "TrimGreen", lit=not (x == 4.0 and z > 2), box=z < 2, curtain="CurtainGreen")
    out += window(0, f, 4.55, 1.2, 1.3, None, box=False, curtain="CurtainGreen")
    # portico: columns with rings, a pediment with a gold goose
    for x in (-1.75, 1.75):
        out += [lathe((x, f - 1.25, 0), [(0.3, 0), (0.3, 0.3), (0.24, 0.36), (0.25, 0.44), (0.19, 0.52), (0.2, 1.2), (0.16, 2.75), (0.2, 2.8), (0.17, 2.86), (0.27, 2.98), (0.27, 3.12)], "Trim", 20), block((x, f - 1.25, 0.12), (0.72, 0.72, 0.24), "Stone", 0.04), block((x, f - 0.1, 1.7), (0.34, 0.2, 2.9), "Trim", 0.03)]
    out += [block((0, f - 0.75, 3.2), (4.3, 1.55, 0.2), "Trim", 0.04), block((0, f - 0.77, 3.34), (4.5, 1.7, 0.1), "Trim", 0.03)] + [block((-1.95 + i * 0.3, f - 1.54, 3.14), (0.13, 0.12, 0.13), "Trim", 0.02) for i in range(14)]
    out += [plate((0, f - 0.8, 3.38), [(-2.2, 0), (2.2, 0), (0, 0.42)], 1.5, "ClayRoofGreen"), plate((0, f - 1.5, 3.4), [(-1.95, 0), (1.95, 0), (0, 0.86)], 0.16, "Trim"), plate((0, f - 1.59, 3.47), [(-1.4, 0), (1.4, 0), (0, 0.62)], 0.04, "Mint"), plate((0.04, f - 1.62, 3.55), [(x * 0.8, z * 0.8 + 0.06) for x, z in GOOSE_CUT], 0.05, "Gold")]
    # round goose window in the big gable
    out += [ring((0, f - 0.04, h + 1.15), 0.55, 0.08, M("Trim"), (90, 0, 0)), ball((0, f, h + 1.15), (0.52, 0.06, 0.52), M("WindowGlow")), plate((0.02, f - 0.08, h + 1.03), [(x * 0.8, z * 0.8) for x, z in GOOSE_CUT], 0.02, "Shadowy")]
    out += [block((s * 3.9, f - 0.05, 3.1), (2.9, 0.2, 0.12), "Trim", 0.03) for s in (-1, 1)]
    for s in (-1, 1):
        out += [block((s * 2.6, f - 2.0, 0.12), (0.85, 0.85, 0.24), "Stone", 0.04), block((s * 2.6, f - 2.0, 0.42), (0.62, 0.62, 0.5), "Stone", 0.04), block((s * 2.6, f - 2.0, 0.72), (0.8, 0.8, 0.12), "Stone", 0.04)] + goose((s * 2.6, f - 2.0, 0.78), 0.95, "Stone", s * -18)
        out += window(s * w / 2, 0, 1.75, 1.0, 1.4, "TrimGreen", side=s) + window(s * w / 2, 0, 4.45, 1.0, 1.4, "TrimGreen", side=s) + downpipe(s * w / 2, f + 0.12, h, "Trim", 0.35)
    wreath = ring((0, f - 0.17, 1.72), 0.2, 0.035, M("LeafDark"), (90, 0, 0))  # with feathers
    return wonk(out + [wreath] + leaves([wreath], 110, 0.05, ("LeafLight", "Leaf", "TrimWhite")) + ivy(5.0, f, 0.3, 1.0, 4.2, 36), h, d + 0.8, 0.035, 0.2)


def lighthouse():
    w, d, h = 6.6, 5.6, 3.0
    f = -d / 2
    out = shell(w, d, h, "White", corner="TrimBlue", quoins=False) + gable(w, d, 2.0, h, "White", "ClayRoofBlue") + door(f, "DoorBlue", pots="flowers", pot="ClayRoofBlue2") + vane(-1.9, 0.6, h + 1.0, FISH_CUT)
    for x in (-2.1, 2.1):
        out += window(x, f, 1.65, 1.0, 1.1, "TrimBlue", curtain="CurtainBlue")
    x0, y0 = 4.1, 0.9

    def wide(z):
        return 2.05 - 0.13 * z / 1.35
    for i in range(7):
        out += [drum((x0, y0, i * 1.35), wide(i * 1.35), 1.35, "TrimRed" if i % 2 else "TrimWhite", wide((i + 1) * 1.35), 44), ring((x0, y0, i * 1.35), wide(i * 1.35) - 0.01, 0.035, M("TrimWhite" if i else "Stone"))]
    out += [lathe((x0, y0, 0), [(2.35, 0), (2.35, 0.3), (2.2, 0.42), (2.0, 0.5)], "Stone", 36), lathe((x0, y0, 8.9), [(1.15, 0), (1.3, 0.15), (1.62, 0.45), (1.68, 0.5), (1.68, 0.62), (0, 0.62)], "Iron", 36)]
    for i in range(14):
        a = math.tau * i / 14
        out.append(block((x0 + math.cos(a) * 1.32, y0 + math.sin(a) * 1.32, 9.1), (0.34, 0.08, 0.3), "TrimWhite", 0.03, (0, 0, math.degrees(a))))
    out += [drum((x0, y0, 9.5), 0.85, 0.3, "RedPaint", sides=16), drum((x0, y0, 9.8), 0.5, 0.95, "LampGlow", sides=16)] + [ring((x0, y0, z), 0.52, 0.03, M("Gold")) for z in (10.05, 10.3, 10.55)]
    out += [lathe((x0, y0, 10.8), [(0.8, 0), (1.12, 0.02), (1.1, 0.1), (0.85, 0.42), (0.42, 0.74), (0.16, 0.86), (0.13, 1.0), (0.2, 1.06), (0.12, 1.16), (0, 1.2)], "RedPaint", 24), drum((x0, y0, 11.95), 0.02, 0.9, "Iron", sides=6), ball((x0, y0, 12.1), 0.1, M("Gold"), detail=12),
            ring((x0, y0, 10.27), 1.58, 0.035, M("Iron")), ring((x0, y0, 9.95), 1.58, 0.02, M("Iron"))]
    for i in range(16):
        a = math.tau * i / 16
        out.append(block((x0 + math.cos(a) * 1.58, y0 + math.sin(a) * 1.58, 9.9), (0.045, 0.045, 0.75), "Iron", 0))
        if i % 2 == 0:
            out.append(block((x0 + math.cos(a) * 0.82, y0 + math.sin(a) * 0.82, 10.3), (0.06, 0.06, 1.05), "Iron", 0))
    for z in (3.6, 6.3):
        out += window(x0, y0 - wide(z) + 0.05, z, 0.6, 0.85, None, box=False, curtain=None)
    # ship's wheel window, crossed oars, lifebuoy, buoys on a string
    c = h + 1.0
    out += [ball((0, f - 0.02, c), (0.4, 0.05, 0.4), M("WindowGlow")), ring((0, f - 0.12, c), 0.42, 0.06, M("Wood"), (90, 0, 0)), ring((0, f - 0.12, c), 0.13, 0.05, M("Gold"), (90, 0, 0))]
    for i in range(8):
        a = math.tau * i / 8
        out.append(tube([(math.cos(a) * r, f - 0.12, c + math.sin(a) * r) for r in (0.12, 0.42, 0.62)], [0.028, 0.026, 0.04], M("Wood"), 8))
    out += window(-w / 2, -0.6, 1.65, 0.9, 1.0, "TrimBlue", side=-1, curtain="CurtainBlue") + downpipe(-w / 2, f + 0.12, h, "TrimBlue", 0.35)
    for s in (-1, 1):
        out += [block((s * 1.35, f - 0.08 - 0.03 * s, h + 0.42), (1.5, 0.05, 0.07), "Wood", 0.02, (0, 22 * s, 0)), block((s * 2.1, f - 0.08 - 0.03 * s, h + 0.12), (0.5, 0.04, 0.2), "RedPaint", 0.02, (0, 22 * s, 0))]
    out += [ring((-2.98, f - 0.1, 0.95), 0.3, 0.085, M("RedPaint"), (90, 0, 0))] + [block((-2.98 + math.cos(math.radians(a)) * 0.3, f - 0.1, 0.95 + math.sin(math.radians(a)) * 0.3), (0.1, 0.19, 0.19), "TrimWhite", 0.05, (0, -a, 0)) for a in (45, 135, 225, 315)]
    points = [(1.35 + 1.5 * i / 5, f - 0.12, 2.72 - 0.22 * math.sin(math.pi * i / 5)) for i in range(6)]
    out += [tube(points, [0.018] * 6, M("Rope"), 6)] + [ball((p[0], f - 0.16, p[2] - 0.14), (0.085, 0.085, 0.13), M(("RedPaint", "Mustard", "Teal", "RedPaint")[i]), detail=12) for i, p in enumerate(points[1:5])]
    return wonk(out, h, d + 0.8, 0.0, 0.2)


def tower(x, y):
    """Round corner tower with gold bands, a tiled cone and a flag."""
    out = [drum((x, y, 0), 1.55, 8.2, "ClayLilac", sides=40), lathe((x, y, 0), [(1.78, 0), (1.78, 0.34), (1.68, 0.42), (1.55, 0.45)], "Stone", 40), lathe((x, y, 7.75), [(1.55, 0), (1.62, 0.06), (1.62, 0.14), (1.86, 0.42), (1.9, 0.46), (1.9, 0.6), (1.6, 0.62)], "Gold", 40)]
    out += [ring((x, y, z), 1.55, 0.06, M("Gold")) for z in (3.15, 5.7)]
    verts, faces, names, rows = [], [], [], 9
    for i in range(rows):
        count, end = max(8, 34 - i * 3), min((i + 1.35) / rows, 1.0)
        r0, z0, r1, z1 = 2.05 * (1 - i / rows) ** 0.93 + 0.05, 8.28 + 3.5 * i / rows, 2.0 * (1 - end) ** 0.93 + 0.04, 8.28 + 3.5 * end
        for j in range(count):
            a0, a1, lift, n = math.tau * (j + i % 2 * 0.5) / count, math.tau * (j + 0.96 + i % 2 * 0.5) / count, rng.uniform(0, 0.02), len(verts)
            m = (a0 + a1) / 2
            points = [(a0, r0 - 0.03, z0 + 0.12), (m, r0 + 0.07 + lift, z0 - 0.02), (a1, r0 - 0.03, z0 + 0.12), (a1, r1, z1), (a0, r1, z1), (a0, r0 - 0.07, z0 + 0.1), (m, r0, z0 - 0.04), (a1, r0 - 0.07, z0 + 0.1)]
            verts += [(x + math.cos(a) * r, y + math.sin(a) * r, z) for a, r, z in points]
            faces += [(n, n + 1, n + 3, n + 4), (n + 1, n + 2, n + 3), (n + 5, n + 6, n + 1, n), (n + 6, n + 7, n + 2, n + 1)]
            names += [rng.choice(("ClayRoofPurple", "ClayRoofPurple", "ClayRoofPurple2"))] * 4
    out += [solid(verts, faces, names), drum((x, y, 8.25), 1.9, 3.5, "ClayRoofPurple", 0.03, 24), lathe((x, y, 11.6), [(0.14, 0), (0.09, 0.12), (0.2, 0.24), (0.2, 0.34), (0.06, 0.46), (0.03, 0.6), (0.02, 1.5), (0, 1.52)], "Gold", 12)]
    flag = [(x + 0.02 + i * 0.14, y + 0.07 * math.sin(i * 1.1), 12.6 + (0.28 if e else -0.28) * (1 - i * 0.05)) for i in range(8) for e in (0, 1)]
    sides = [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(7)]
    return out + [solid(flag, sides + [q[::-1] for q in sides], "Mustard", smooth=False)]


def mansion():
    w, d, h = 12.0, 7.0, 6.4
    front = -d / 2 - 1.0
    out = shell(w, d, h, "ClayLilac", corner="StoneLight") + gable(5.4, d + 1.0, 2.7, h, "ClayLilac", "ClayRoofPurple", y=-0.5, trim="Gold") + [block((0, -0.55, h / 2), (5.4, d + 0.9, h), "ClayLilac", 0.02), block((0, -0.55, 0.2), (5.6, d + 1.08, 0.4), "Stone", 0.03)]
    roof = join(shingles(d - 0.2, w - 0.4, 1.7, 0, ("ClayRoofPurple", "ClayRoofPurple2"), 0, 0.15, 0.46) + prism(d - 0.4, w - 0.5, 1.66, 0, "ClayRoofPurple") + [block((s * (d - 0.2) / 4, 0, 0.85), (math.hypot(d / 2 - 0.1, 1.7), w - 0.5, 0.05), "ClayRoofPurple", 0, (0, s * math.degrees(math.atan2(1.7, d / 2 - 0.1)), 0)) for s in (-1, 1)])  # over the wings
    pivot(roof, (0, 0, 0))
    roof.rotation_euler.z = math.pi / 2
    roof.location = (0, 0, h + 0.05)
    out += [roof] + chimney(-3.4, 1.4, h + 0.8, 2.4, "ClayLilac") + chimney(3.4, 1.4, h + 0.8, 2.4, "ClayLilac") + door(front, "DoorPurple", light="Gold", pots="cone", pot="Gold")
    for s in (-1, 1):
        x, y = s * 6.0, front + 1.3
        out += tower(x, y)
        for z in (1.9, 4.4, 6.75):
            out += window(x, y - 1.5, z, 0.75, 1.25, None, lit=z != 4.4, box=4 < z < 5, curtain="CurtainPurple")
        for z in (1.8, 4.6):
            out += window(s * 3.6, -d / 2, z, 1.2, 1.6, None, box=z < 2, curtain="CurtainPurple") + window(s * 1.95, front, z, 0.85, 1.6, None, box=False, curtain="CurtainPurple")
        out += [lathe((s * 1.25, front - 1.0, 0), [(0.26, 0), (0.26, 0.4), (0.17, 0.5), (0.19, 0.6), (0.13, 0.72), (0.15, 1.8), (0.12, 3.05), (0.16, 3.12), (0.13, 3.2), (0.24, 3.4), (0.24, 3.5)], "Gold", 18), block((s * 3.6, -d / 2 - 0.06, 3.25), (2.3, 0.2, 0.14), "Gold", 0.03)]
        out += [block((s * 2.6, front - 0.03, h * 0.5 + 0.1), (0.26, 0.14, h - 0.5), "Trim", 0.03), block((s * 2.6, front - 0.05, h - 0.2), (0.4, 0.22, 0.2), "Gold", 0.04), block((s * 2.6, front - 0.05, 0.62), (0.36, 0.2, 0.24), "Gold", 0.04)]
    out += window(0, front, 4.75, 1.3, 1.7, None, box=False, curtain="CurtainPurple") + balcony(0, front, 3.58, 3.0, 1.2, "Gold", "Gold")
    # clock with a crown
    c = h + 1.05
    out += [ring((0, front - 0.03, c), 0.56, 0.08, M("Gold"), (90, 0, 0)), ball((0, front - 0.03, c), (0.53, 0.06, 0.53), M("ClothWhite")), block((0, front - 0.11, c + 0.15), (0.05, 0.03, 0.34), "Iron", 0), block((0.12, front - 0.11, c), (0.28, 0.03, 0.05), "Iron", 0), ball((0, front - 0.11, c), 0.05, M("Gold"), detail=8)]
    out += [block((math.sin(math.tau * i / 12) * 0.44, front - 0.095, c + math.cos(math.tau * i / 12) * 0.44), (0.03, 0.02, 0.09), "Iron", 0, (0, 30 * i, 0)) for i in range(12)]
    out += [plate((0, front - 0.06, h + 1.7), [(-0.36, 0), (0.36, 0), (0.44, 0.38), (0.2, 0.2), (0, 0.46), (-0.2, 0.2), (-0.44, 0.38)], 0.1, "Gold")] + [ball((x, front - 0.06, h + 1.7 + z), 0.055, M("RedPaint"), detail=8) for x, z in ((-0.44, 0.4), (0, 0.49), (0.44, 0.4))]
    # red carpet down the steps
    return wonk(out + [block((0, front - 1.0, 0.345), (0.9, 0.95, 0.02), "RedPaint", 0), block((0, front - 1.49, 0.24), (0.9, 0.02, 0.22), "RedPaint", 0), block((0, front - 1.72, 0.178), (0.9, 0.42, 0.02), "RedPaint", 0), block((0, front - 1.93, 0.09), (0.9, 0.02, 0.19), "RedPaint", 0)], h, d + 1.8, 0.03, 0.12)


def lamp_post():
    """Fluted post with a ladder bar and a six-sided lantern."""
    out = [lathe((0, 0, 0), [(0.21, 0), (0.21, 0.07), (0.17, 0.1), (0.18, 0.2), (0.13, 0.28), (0.12, 0.42), (0.08, 0.5), (0.095, 0.55), (0.06, 0.6), (0.05, 2.66), (0.08, 2.7), (0.08, 2.76), (0.045, 2.8), (0.045, 2.9), (0.13, 2.99), (0.19, 3.04), (0.19, 3.07)], "Iron", 14)]
    out += [drum((0, 0, 3.07), 0.14, 0.42, "LampGlow", 0.2, 6), lathe((0, 0, 3.48), [(0.3, 0), (0.32, 0.03), (0.2, 0.15), (0.09, 0.21), (0.09, 0.26), (0.05, 0.3), (0.06, 0.34), (0, 0.4)], "Iron", 6), tube([(-0.32, 0, 2.62), (0.32, 0, 2.62)], [0.018, 0.018], M("Iron"), 6)]
    for s in (-1, 1):
        out += [ball((s * 0.33, 0, 2.62), 0.035, M("Iron"), detail=8), tube([(s * 0.05, 0, 2.3), (s * 0.2, 0, 2.38), (s * 0.22, 0, 2.54), (s * 0.13, 0, 2.52)], [0.014] * 4, M("Iron"), 6)]
    for i in range(6):
        cos, sin = math.cos(math.tau * i / 6), math.sin(math.tau * i / 6)
        out += [drum((cos * 0.052, sin * 0.052, 0.62), 0.014, 2.05, "Iron", 0.011, 5), tube([(cos * 0.17, sin * 0.17, 3.05), (cos * 0.235, sin * 0.235, 3.5)], [0.013, 0.013], M("Iron"), 4)]
    return out


def clump(at, size, count, leaf=0.2):
    """Tuft of foliage: big leaves layered over a dark core, light on top and dark below."""
    core = ball(at, [k * 0.86 for k in size], M("LeafDark"), detail=10)
    verts, faces, names = [], [], []
    for i in range(count):  # even spread over the ball
        up = 1 - 2 * (i + 0.5) / count
        a, flat = i * 2.39996, math.sqrt(1 - up * up)
        normal = Vector((math.cos(a) * flat, math.sin(a) * flat, up))
        base = Vector(at) + Vector([n * k * rng.uniform(0.84, 1.0) for n, k in zip(normal, size)])
        down = (Vector((rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), -1)) + normal * rng.uniform(0.7, 1.3)).normalized()
        across, k, n = down.cross(normal).normalized(), leaf * rng.uniform(0.75, 1.25), len(verts)
        lift = across.cross(down) * (1 if across.cross(down).dot(normal) > 0 else -1)
        verts += [base, base + down * k * 0.4 + across * k * 0.33 + lift * k * 0.06, base + down * k * 0.75 + across * k * 0.2, base + down * k * 1.05 - lift * k * 0.12, base + down * k * 0.75 - across * k * 0.2, base + down * k * 0.4 - across * k * 0.33 + lift * k * 0.06]
        faces.append((n, n + 1, n + 2, n + 3, n + 4, n + 5))
        shade = up + rng.uniform(-0.45, 0.45)
        names.append("LeafLight" if shade > 0.45 else "Leaf" if shade > -0.35 else "LeafDark")
    return [core, solid(verts, faces, names, smooth=False)]


def tree():
    """Crooked trunk with a hollow, four limbs, and tufts of foliage at their ends."""
    rng.seed(4)
    out = [tube([(0, 0, -0.05), (0.13, 0, 0.7), (-0.03, 0.05, 1.4), (0.05, 0.0, 2.3)], [0.26, 0.17, 0.15, 0.1], M("Bark"), 12), ring((0.05, -0.16, 0.95), 0.06, 0.03, M("Bark"), (78, 0, 10)), ball((0.05, -0.13, 0.95), (0.055, 0.04, 0.07), M("Soil"), detail=10)]
    out += [tube([(0.02, 0, 0.36), (math.cos(a) * 0.26, math.sin(a) * 0.26, 0.09), (math.cos(a) * 0.52, math.sin(a) * 0.52, -0.05)], [0.14, 0.1, 0.05], M("Bark"), 8) for a in (0.4, 1.7, 3.0, 4.1, 5.3)]
    ends = [(0.95, 0.2, 2.45, 0.62), (-0.9, -0.15, 2.3, 0.6), (0.1, -0.85, 2.35, 0.56), (-0.15, 0.9, 2.5, 0.6)]
    out += [tube([(0.02, 0.02, 1.25 + 0.1 * i), (x * 0.45, y * 0.45, 1.75), (x * 0.9, y * 0.9, z)], [0.1, 0.075, 0.05], M("Bark"), 8) for i, (x, y, z, _) in enumerate(ends)]
    for x, y, z, k in ends + [(0, 0, 3.05, 0.86), (0.5, -0.42, 3.0, 0.52), (-0.55, 0.42, 3.05, 0.55), (0.1, 0.1, 3.7, 0.55), (0.6, 0.55, 2.8, 0.45), (-0.55, -0.6, 2.8, 0.48)]:
        out += clump((x, y, z), (k, k, k * 0.78), round(k * k * 620), 0.24)
    return out


def pine():
    """Spruce: layered skirts of thick, drooping branches; no two layers alike."""
    rng.seed(6)
    out, layers = [tube([(0, 0, -0.05), (0.04, 0, 1.2), (0, 0, 5.0)], [0.2, 0.14, 0.02], M("Bark"), 10)], 9
    for i in range(layers):
        t = i / (layers - 1)
        reach, z, count = 1.5 * (1 - t) ** 0.85 + 0.2, 0.95 + 3.95 * t, 11 - round(t * 5)
        verts, faces, names, spin = [], [], [], rng.random() * 6
        for sheet, (k, lift) in enumerate(((1.0, 0.0), (0.68, 0.2 * (1 - t * 0.5)))):
            for j in range(count):
                a = spin + math.tau * (j + 0.5 * sheet) / count + rng.uniform(-0.12, 0.12)
                out_way, side = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
                long, wide, n = reach * k * rng.uniform(0.86, 1.12), math.pi * reach * k / count * 1.15, len(verts)
                at = Vector((0, 0, z + lift + 0.34 * reach * k))
                droop = Vector((0, 0, -0.62 * long))
                verts += [at, at + out_way * long * 0.45 + droop * 0.36 + side * wide * 0.62, at + out_way * long * 0.62 + droop * 0.66 + side * wide * 0.42, at + out_way * long * 0.72 + droop * 0.74 + side * wide * 0.6, at + out_way * long + droop,
                          at + out_way * long * 0.72 + droop * 0.74 - side * wide * 0.6, at + out_way * long * 0.62 + droop * 0.66 - side * wide * 0.42, at + out_way * long * 0.45 + droop * 0.36 - side * wide * 0.62, at + out_way * long * 0.6 + droop * 0.42]
                faces += [(n, n + 1, n + 8), (n + 1, n + 2, n + 8), (n + 2, n + 3, n + 8), (n + 3, n + 4, n + 8), (n + 4, n + 5, n + 8), (n + 5, n + 6, n + 8), (n + 6, n + 7, n + 8), (n + 7, n, n + 8)]
                names += [rng.choice(("LeafDark", "PineLight") if sheet else ("LeafDark", "LeafDark", "PineLight"))] * 8
        out.append(solid(verts, faces, names, smooth=False))
    return out


def hedge():
    """Clipped once upon a time: rows of overlapping leaves, roses, and shoots on top."""
    rng.seed(2)
    out = []
    for i in range(5):
        out += clump((-0.76 + i * 0.38, rng.uniform(-0.03, 0.03), 0.42 + rng.uniform(-0.02, 0.06)), (0.34, 0.31, 0.48 + rng.uniform(-0.03, 0.05)), 150, 0.16)
    spots = [((-0.9 + i * 0.12 + rng.uniform(-0.04, 0.04), -0.33, rng.uniform(0.18, 0.72)), (rng.uniform(-0.3, 0.3), -1, 0.35)) for i in range(16)] + [((rng.uniform(-0.9, 0.9), rng.uniform(-0.2, 0.2), 0.93), (0, -0.4, 1)) for _ in range(9)]
    return out + blossoms(spots, 0.085, ("Petal", "Petal", "Feather"))



def mailbox():
    """Barrel box on a post, with letters that do not quite fit."""
    side = [(-0.15, 0), (0.15, 0)] + [(x * 0.15, 0.17 + z * 0.15) for x, z in arc(1, 0, 180, 10)]
    lid = [(x * 1.06, z * 1.05) for x, z in side]
    out = [block((0, 0, 0.5), (0.1, 0.1, 1.0), "Wood", 0.02), block((0, 0.02, 0.96), (0.14, 0.42, 0.08), "Wood", 0.02), tube([(0, 0.05, 0.62), (0, 0.17, 0.9)], [0.025, 0.025], M("Wood"), 6)]
    out += [plate((0, 0, 1.0), side, 0.5, "RedPaint"), plate((0, -0.26, 0.995), lid, 0.03, "RedPaint"), plate((0, 0.25, 0.995), lid, 0.03, "RedPaint"), ball((0, -0.29, 1.27), 0.02, M("Gold"), detail=8)]
    out += [block((0.17, 0.05, 1.24), (0.02, 0.05, 0.26), "Mustard", 0.008), block((0.17, 0, 1.35), (0.02, 0.15, 0.09), "Mustard", 0.008), block((-0.03, -0.29, 1.12), (0.2, 0.1, 0.012), "Feather", 0, (8, 0, 4)), block((0.02, -0.3, 1.095), (0.18, 0.14, 0.012), "Cardboard", 0, (12, 0, -6))]
    return out + leaves([drum((0, 0, 0), 0.13, 0.1, "Leaf", 0.09, 10)], 45, 0.13)


def fountain():
    """Gold goose in a top hat on a two-storey fountain. The moving water is added in Godot."""
    rng.seed(3)
    out = [lathe((0, 0, 0), [(2.55, 0), (2.55, 0.1), (2.42, 0.14), (2.36, 0.4), (2.46, 0.46), (2.5, 0.54), (2.46, 0.62), (2.2, 0.62), (2.14, 0.56), (2.12, 0.2), (0, 0.2)], "Stone", 48)]
    out += [block((math.cos(math.tau * i / 12) * 2.4, math.sin(math.tau * i / 12) * 2.4, 0.28), (0.12, 0.22, 0.3), "Stone", 0.03, (0, 0, 30 * i)) for i in range(12)]
    out += [lathe((0, 0, 0.2), [(0.66, 0), (0.66, 0.2), (0.5, 0.3), (0.3, 0.45), (0.27, 0.7), (0.34, 0.85), (0.26, 0.95), (0.4, 1.05), (0.8, 1.2), (1.05, 1.36), (1.1, 1.4), (1.05, 1.44), (0.97, 1.42), (0.85, 1.32), (0, 1.28)], "Stone", 36), lathe((0, 0, 1.45), [(0.4, 0), (0.3, 0.14), (0.26, 0.3), (0.34, 0.38), (0.34, 0.46), (0, 0.46)], "Stone", 24)]
    out += [ball((math.cos(math.tau * i / 16) * 0.93, math.sin(math.tau * i / 16) * 0.93, 1.44), (0.12, 0.12, 0.13), M("Stone"), detail=8) for i in range(16)] + goose((0, 0.05, 1.9), 1.35, "Gold")
    y, z = 0.05 - 0.27, 1.9 + 1.46
    out += [drum((0, y, z), 0.21, 0.03, "Iron"), drum((0, y, z), 0.125, 0.3, "Iron", 0.14), drum((0, y, z + 0.03), 0.131, 0.06, "RedPaint", 0.133)]
    # coins for good luck
    return out + [drum((math.cos(a) * r, math.sin(a) * r, 0.21), 0.045, 0.012, "Gold", sides=10) for a, r in [(rng.random() * 6.28, rng.uniform(0.9, 2.0)) for _ in range(26)]]


def far_house():
    """A neighbour in the streets behind. Godot paints ClayCream and ClayRoofRed in other colors."""
    w, d, h = 6.0, 5.0, 3.0
    out = [block((0, 0, h / 2), (w, d, h), "ClayCream", 0.03), block((0, 0, 0.18), (w + 0.12, d + 0.12, 0.36), "Stone", 0.03)] + gable(w, d, 2.5, h, "ClayCream", "ClayRoofRed", 0, 0.4)
    out += [block((sx * w / 2, sy * d / 2, 0.36 + 0.33 * i), (0.36 if i % 2 else 0.26, 0.26 if i % 2 else 0.36, 0.3), "StoneLight", 0.03) for sx in (-1, 1) for sy in (-1, 1) for i in range(8)]
    for x in (-1.9, 1.9):
        out += window(x, -d / 2, 1.65, 1.0, 1.2, "TrimGreen")
    out += window(0, -d / 2, 4.0, 0.8, 0.9, None, box=False)
    for s in (-1, 1):
        out += window(s * w / 2, 0.6, 1.65, 0.9, 1.1, None, box=False, side=s)
    out += chimney(1.5, 0.6, 3.6, 2.5, "Brick", 1) + downpipe(w / 2 - 0.12, -d / 2 - 0.08, h)
    # door with a small porch, a step, a lamp and a plant
    out += [block((0, -d / 2 - 0.03, 1.2), (1.24, 0.14, 2.3), "Trim", 0.03), block((0, -d / 2 - 0.09, 1.15), (0.96, 0.08, 2.1), "DoorTeal", 0.02), ball((0.36, -d / 2 - 0.16, 1.15), 0.045, M("Gold"), detail=10), block((0, -d / 2 - 0.45, 0.1), (1.6, 0.9, 0.2), "Stone", 0.03), block((0, -d / 2 - 0.14, 1.75), (0.5, 0.03, 0.4), "WindowGlow", 0.01)]
    out += [block((x, -d / 2 - 0.14, z), (0.34, 0.03, 0.5), "TrimBlue", 0.02) for x in (-0.22, 0.22) for z in (0.6,)]
    out += [tube([(s * 0.75, -d / 2 - 0.85, 0.15), (s * 0.75, -d / 2 - 0.85, 2.45)], [0.055, 0.05], M("Trim"), 10) for s in (-1, 1)] + [block((s * 0.48, -d / 2 - 0.5, 2.68), (1.08, 1.05, 0.08), "ClayRoofRed", 0.02, (0, s * 27, 0)) for s in (-1, 1)]
    return out + lantern(1.05, -d / 2 - 0.02, 2.1) + pot_plant(-1.05, -d / 2 - 0.4, 0.0)


def church():
    """Stone nave with buttresses, a tower with a belfry, and a goose on the very top."""
    def pointed(wide, tall, steps=8):
        return [(-wide, 0), (wide, 0)] + [(wide - 2 * wide * i / steps, tall + wide * 1.5 * math.sin(math.pi * i / steps) ** 0.8) for i in range(steps + 1)]
    nave, tower_ = 4.6, -3.2
    out = [block((0, 1.5, 2.2), (nave, 7.0, 4.4), "StoneLight", 0.04), block((0, 1.5, 0.25), (nave + 0.3, 7.3, 0.5), "Stone", 0.05)] + gable(nave, 7.0, 3.0, 4.4, "StoneLight", "ClayRoofBlue", 1.5, 0.3)
    out += [block((0, tower_, 4.4), (2.8, 2.8, 8.8), "StoneLight", 0.05), block((0, tower_, 0.3), (3.1, 3.1, 0.6), "Stone", 0.05)] + [block((0, tower_, z), (3.0, 3.0, 0.16), "Stone", 0.04) for z in (3.4, 6.1, 8.8)]
    out += [block((sx * 1.4, tower_ + sy * 1.4, 0.75 + 0.45 * i), (0.5 if i % 2 else 0.36, 0.36 if i % 2 else 0.5, 0.41), "Stone", 0.03) for sx in (-1, 1) for sy in (-1, 1) for i in range(18)]
    # spire in courses, with four corner turrets
    slope = 14
    for i in range(slope):
        t = i / slope
        out.append(drum((0, tower_, 8.86 + 5.7 * t), 1.98 * (1 - t) + 0.05, 5.7 / slope + 0.06, "ClayRoofBlue" if i % 2 else "ClayRoofBlue2", 1.98 * (1 - t - 1 / slope) + 0.02, 8))
    for sx in (-1, 1):
        for sy in (-1, 1):
            out += [drum((sx * 1.28, tower_ + sy * 1.28, 8.7), 0.27, 0.8, "StoneLight", sides=8), drum((sx * 1.28, tower_ + sy * 1.28, 9.5), 0.36, 1.0, "ClayRoofBlue", 0.02, 8)]
    out += vane(0, tower_, 14.5, GOOSE_CUT)
    for turn, x, y in ((0, 0, tower_ - 1.42), (90, 1.42, tower_), (-90, -1.42, tower_)):  # clock and belfry on three sides
        out += [plate((x, y, 5.0), arc(0.74, 0, 345, 23), 0.1, "Gold", (0, 0, turn)), plate((x * 1.03, y - (0.04 if turn == 0 else 0), 5.0), arc(0.62, 0, 345, 23), 0.1, "WindowGlow", (0, 0, turn)), plate((x, y, 6.6), pointed(0.42, 1.0), 0.1, "Stone", (0, 0, turn)), plate((x * 1.02, y - (0.03 if turn == 0 else 0), 6.7), pointed(0.3, 0.9), 0.1, "WindowDark", (0, 0, turn))]
    out += [block((0, tower_ - 1.53, 5.2), (0.07, 0.04, 0.44), "Iron", 0), block((0.15, tower_ - 1.53, 5.0), (0.34, 0.04, 0.07), "Iron", 0)] + [block((math.sin(a) * 0.52, tower_ - 1.52, 5.0 + math.cos(a) * 0.52), (0.05, 0.03, 0.05), "Iron", 0) for a in [math.tau * i / 12 for i in range(12)]]
    out += [plate((0, tower_ - 1.42, 0.1), pointed(1.0, 1.9), 0.18, "Stone"), plate((0, tower_ - 1.5, 0.12), pointed(0.78, 1.85), 0.12, "DoorRed"), block((0, tower_ - 1.58, 1.4), (0.04, 0.03, 2.6), "Iron", 0), block((0, tower_ - 1.9, 0.12), (2.6, 1.0, 0.24), "Stone", 0.04)] + [block((s * 0.36, tower_ - 1.58, z), (0.6, 0.03, 0.08), "Iron", 0) for s in (-1, 1) for z in (0.6, 1.7)] + [ball((s * 0.1, tower_ - 1.6, 1.15), 0.05, M("Gold"), detail=8) for s in (-1, 1)]
    for s in (-1, 1):
        for y in (0.0, 2.0, 4.0):
            out += [plate((s * 2.31, y, 1.15), pointed(0.52, 1.45), 0.08, "Stone", (0, 0, 90)), plate((s * 2.34, y, 1.25), pointed(0.4, 1.4), 0.08, "WindowGlow", (0, 0, 90)), block((s * 2.39, y, 2.1), (0.03, 0.05, 1.8), "Stone", 0), block((s * 2.39, y, 2.0), (0.03, 0.8, 0.05), "Stone", 0)]
        out += [block((s * 2.5, y, 1.5), (0.5, 0.42, 3.0), "Stone", 0.05) for y in (-1.0, 1.0, 3.0, 4.9)] + [block((s * 2.46, y, 3.1), (0.6, 0.46, 0.14), "StoneLight", 0.03, (0, s * 40, 0)) for y in (-1.0, 1.0, 3.0, 4.9)]
    return out


def padlock():
    return [block((0, 0, 0.32), (0.62, 0.22, 0.52), "Gold", 0.09), ring((0, 0, 0.6), 0.2, 0.05, M("Stone"), (90, 0, 0), (1, 1, 1)), ball((0, -0.12, 0.36), (0.07, 0.03, 0.07), M("Iron"), detail=12), block((0, -0.12, 0.25), (0.05, 0.05, 0.16), "Iron", 0.01)]


snow_town.use(globals())
street_shops.use(globals())
street_alps.use(globals())
street_harbor.use(globals())
street_corner.use(globals())
PIECES = dict(cottage=cottage, townhouse=townhouse, manor=manor, lighthouse=lighthouse, mansion=mansion, lamp_post=lamp_post, tree=tree, pine=pine, hedge=hedge,
              mailbox=mailbox, fountain=fountain, padlock=padlock, far_house=far_house, church=church, **street_props.PIECES, **snow_town.PIECES, ice_goose=snow_tree.ice_goose, **street_secrets.PIECES, **snow_tree.PIECES, **street_shops.PIECES, **street_gaps.PIECES, **street_alps.PIECES, **street_harbor.PIECES, **street_corner.PIECES)
GATHERED = {**street_secrets.PIECES, **snow_tree.PIECES, **street_shops.PIECES, **street_gaps.PIECES, **street_alps.PIECES, **street_harbor.PIECES, **street_corner.PIECES}
GATHERED.pop("washing")  # moves in the wind, so its cloth keeps its names
folder, only = os.path.dirname(OUT), os.path.splitext(os.path.basename(OUT))[0]
names = list(PIECES) if only == "all" else only.split("+")
for name in names:
    reset()
    rng.seed(name)
    model = join(PIECES[name](), name.title().replace("_", ""))
    if name in GATHERED:
        gather(model)
        if name in snow_tree.PIECES:
            snow_tree.shade(model)
        for spare in [o for o in bpy.data.objects if o != model]: # shapes that only lent their form
            bpy.data.objects.remove(spare)
        select(model)
    pivot(model, (0, 0, 0))
    export(os.path.join(folder, name + ".glb"))
    if name in ("cottage", "townhouse", "manor", "lighthouse", "mansion", *snow_town.HOUSES, *street_shops.PIECES, *street_alps.PIECES, *street_harbor.HOMES, *street_harbor.SHOPS) or name in street_secrets.PIECES or len(names) == 1:
        preview(PICTURE.replace(".png", "_" + name + ".png"), (0, 0, float(os.environ.get("AT", 3.6))), {"cottage": 24, "townhouse": 24}.get(name, float(os.environ.get("FAR", 32))), VIEW, 2.5)
