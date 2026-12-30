"""What stands between the houses: trees with a character of their own, a pond, a shed, and winter things. Fronts face -Y.

Loaded by street.py. Placed by GAPS in world/street/street_decor.gd, which also writes the words on the boards.
"""
from street_kit import *
from street_shops import put, crate, cat_sitting
from street_props import little_roof


def crown(balls, count, size, mats):
    """A leafy top out of a few lumps."""
    lumps = [ball(at, r, M(mats[0]), detail=16) for at, r in balls]
    return lumps + leaves(lumps, count, size, mats)


def roots(r, count=6, mat="Bark"):
    out = []
    for i in range(count):
        a = math.tau * (i + rng.uniform(-0.2, 0.2)) / count
        far = r * rng.uniform(2.0, 2.8)
        out.append(tube([(math.cos(a) * r * 0.6, math.sin(a) * r * 0.6, 0.5), (math.cos(a) * r * 1.3, math.sin(a) * r * 1.3, 0.14), (math.cos(a) * far, math.sin(a) * far, -0.04)], [r * 0.45, r * 0.34, r * 0.14], M(mat), 8))
    return out


def duck(at, k=1.0, turn=0.0, hat=None):
    """Rubber, and proud of it."""
    out = [ball((0, 0, 0.1), (0.14, 0.19, 0.11), M("Plastic Yellow"), detail=14), ball((0, -0.12, 0.27), 0.105, M("Plastic Yellow"), detail=14), ball((0, -0.23, 0.26), (0.05, 0.06, 0.02), M("Orange"), detail=8), tube([(0, 0.14, 0.13), (0, 0.24, 0.22)], [0.07, 0.015], M("Plastic Yellow"), 8)]
    out += [ball((s * 0.045, -0.205, 0.31), 0.018, M("Rubber"), detail=8) for s in (-1, 1)] + [ball((s * 0.12, 0.03, 0.13), (0.03, 0.1, 0.06), M("Mustard"), detail=8) for s in (-1, 1)]
    if hat:
        out += [drum((0, -0.11, 0.36), 0.1, 0.015, hat, sides=14), drum((0, -0.11, 0.37), 0.065, 0.12, hat, sides=14)]
    obj = join(out)
    pivot(obj, (0, 0, 0))
    obj.scale = (k, k, k)
    obj.rotation_euler.z = turn
    obj.location = at
    return [obj]


def tree_house():
    """An old oak with a hut in it. The rules are on the board."""
    out = [tube([(0, 0, -0.1), (0.05, 0, 0.7), (-0.06, 0.05, 1.7), (0.05, 0, 2.6), (0, 0.05, 3.9)], [0.46, 0.34, 0.31, 0.33, 0.2], M("Bark"), 14)] + roots(0.42, 7)
    for a, b, c in (((0, 0, 2.3), (0.8, 0.2, 2.9), (1.55, 0.3, 3.9)), ((0, 0, 2.2), (-0.8, 0.3, 2.9), (-1.5, 0.5, 4.0)), ((0, 0, 2.6), (0.1, 0.8, 3.3), (0.3, 1.4, 4.1)), ((0, 0, 1.5), (0.7, -0.2, 1.9), (1.3, -0.3, 2.0))):
        out.append(tube([a, b, c], [0.2, 0.15, 0.09], M("Bark"), 9))
    out += [ring((-0.02, -0.3, 1.35), 0.12, 0.045, M("Bark"), (90, 0, 0)), ball((-0.02, -0.27, 1.35), (0.11, 0.07, 0.11), M("Rubber"), detail=12)] + [ball((-0.02 + s * 0.045, -0.335, 1.36), 0.026, M("EyeGlow"), detail=8) for s in (-1, 1)]
    out += crown((((1.5, 0.3, 4.3), 0.95), ((-1.5, 0.4, 4.4), 1.0), ((0.2, 1.3, 4.6), 1.05), ((0, 0.2, 5.3), 1.15), ((0.9, 0.3, 5.1), 0.8), ((-0.9, 0.5, 5.2), 0.8)), 2600, 0.2, ("Leaf", "LeafLight", "LeafDark"))
    # hut of leftover boards
    z = 2.75
    out += [block((x, -0.45, z), (0.24, 1.9, 0.07), rng.choice(("Wood", "WoodPale")), 0.015, (0, 0, rng.uniform(-1.5, 1.5))) for x in [(-1.0 + i * 0.25) for i in range(9)]] + [tube([(s * 0.85, -1.2, z), (0, -0.15, 1.75)], [0.05, 0.06], M("Wood"), 7) for s in (-1, 1)]
    for i in range(8):
        x = -0.77 + i * 0.22
        mat = rng.choice(("Wood", "WoodPale", "Teal", "RedPaint", "WoodPale"))
        if not 2 < i < 5:
            out.append(block((x, -1.1, z + 0.62), (0.21, 0.05, 1.2 + rng.uniform(-0.05, 0.08)), mat, 0.012, (0, rng.uniform(-2, 2), 0)))
        out.append(block((x, 0.25, z + 0.62), (0.21, 0.05, 1.25), "Wood", 0.012))
    out += [block((0, -1.1, z + 1.12), (0.5, 0.05, 0.22), "Mustard", 0.015, (0, 3, 0)), pane(0, -1.0, z + 0.55, 0.46, 1.0)]
    for s in (-1, 1):
        for i in range(6):
            out.append(block((s * 0.86, -0.98 + i * 0.22, z + 0.62), (0.05, 0.21, 1.22), rng.choice(("Wood", "WoodPale", "Mustard")), 0.012, (rng.uniform(-2, 2), 0, 0)))
    for s in (-1, 1):
        for j in range(3):
            out.append(block((s * (0.26 + j * 0.0) * 2.0, -0.45 + (j - 1) * 0.62, z + 1.5), (1.24, 0.6, 0.05), ("ClayRoofRed", "Zinc", "Teal")[(j + (s > 0)) % 3], 0.015, (0, s * 27, rng.uniform(-2, 2))))
    out += [block((0.0, -1.16, 2.52), (1.5, 0.05, 0.34), "WoodPale", 0.03, (0, -3, 0))] + [ball((s * 0.66, -1.19, 2.52 + s * 0.035), 0.018, M("Iron"), detail=6) for s in (-1, 1)]
    out += [tube([(0.82, -0.9, z + 1.25), (0.84, -0.9, z + 2.35)], [0.022, 0.018], M("Wood"), 6), solid([(0.84, -0.9, z + 2.32), (1.35, -0.95, z + 2.14), (0.84, -0.9, z + 1.96)], [(0, 1, 2), (2, 1, 0)], "RedPaint", smooth=False)]
    # rope ladder and a tire swing
    for s in (-1, 1):
        out.append(tube([(s * 0.17 - 0.95, -1.42, z), (s * 0.18 - 0.95, -1.47, 1.4), (s * 0.16 - 0.93, -1.45, 0.25)], [0.016] * 3, M("Rope"), 5))
    out += [block((-0.95, -1.46, 0.35 + i * 0.34), (0.46, 0.05, 0.045), "WoodPale", 0.014, (0, rng.uniform(-7, 7), 0)) for i in range(7)]
    return out + [tube([(1.2, -0.3, 2.0), (1.22, -0.3, 1.25)], [0.018, 0.018], M("Rope"), 6), ring((1.22, -0.3, 0.9), 0.28, 0.1, M("Rubber"), (90, 0, 20))]


def tree_lookout():
    """The one in the townhouse garden that people can climb: a deck at 4.6 m, open to the front (-Y) where the zipline starts."""
    z, w, d = 4.6, 1.25, 1.15
    out = [tube([(0, 0.5, -0.1), (0.06, 0.48, 1.2), (-0.08, 0.54, 2.6), (0.04, 0.5, 3.9), (0, 0.55, 5.6), (0.05, 0.75, 6.9)], [0.52, 0.4, 0.36, 0.38, 0.27, 0.2], M("Bark"), 16)]
    for part in roots(0.5, 8):
        part.location.y += 0.5
        out.append(part)
    for a, b, c in (((0, 0.5, 3.3), (0.95, 0.6, 4.2), (1.75, 0.8, 5.5)), ((0, 0.5, 3.4), (-0.95, 0.8, 4.2), (-1.7, 1.0, 5.6)), ((0, 0.6, 3.5), (0.1, 1.5, 4.4), (0.2, 2.0, 5.6))):
        out.append(tube([a, b, c], [0.22, 0.17, 0.1], M("Bark"), 9))
    # leaves behind and above, never in front of the deck
    out += crown((((1.95, 1.0, 6.2), 0.95), ((-1.95, 1.1, 6.3), 1.0), ((0.1, 2.0, 6.3), 1.1), ((0, 0.95, 7.9), 1.2), ((1.05, 0.9, 7.5), 0.95), ((-1.05, 1.0, 7.6), 0.95)), 3000, 0.21, ("Leaf", "LeafLight", "LeafDark"))
    # the deck, on beams and braces
    n = 11
    out += [block((-w + (i + 0.5) * 2 * w / n, rng.uniform(-0.03, 0.03), z - 0.035), (2 * w / n - 0.014, 2 * d + 0.1, 0.07), rng.choice(("Wood", "WoodPale", "WoodPale")), 0.014, (0, 0, rng.uniform(-0.5, 0.5))) for i in range(n)]
    out += [block((0, y, z - 0.13), (2 * w + 0.16, 0.13, 0.13), "Wood", 0.02) for y in (-0.85, 0.85)]
    out += [tube([(s * 1.05, y, z - 0.18), (s * 0.12, 0.45, z - 1.75)], [0.055, 0.065], M("Wood"), 8) for s in (-1, 1) for y in (-0.8, 0.85)]
    # rails: right side and back whole, a gap for the ladder on the left, open in front
    posts = [(w, -d), (w, 0), (w, d), (-w, d), (-w, -d), (-w, -0.62), (-w, 0.45)]
    out += [block((x, y, z + 0.47), (0.085, 0.085, 0.98), "Wood", 0.018, (rng.uniform(-1.5, 1.5), rng.uniform(-1.5, 1.5), 0)) for x, y in posts]
    for h in (0.5, 0.9):
        out += [block((w, 0, z + h), (0.05, 2 * d, 0.1), "WoodPale", 0.016, (rng.uniform(-0.8, 0.8), 0, 0)), block((0, d, z + h), (2 * w, 0.05, 0.1), "WoodPale", 0.016, (0, rng.uniform(-0.8, 0.8), 0)), block((-w, 0.8, z + h), (0.05, 0.7, 0.1), "WoodPale", 0.016), block((-w, -0.88, z + h), (0.05, 0.54, 0.1), "WoodPale", 0.016)]
    # a crooked roof on tall poles, patched with whatever there was
    top = z + 2.35
    out += [tube([(s * w, y, z - 0.2), (s * w, y, top - (0.12 if y > 0 else 0.0))], [0.05, 0.045], M("Bark"), 9) for s in (-1, 1) for y in (-d, d)]
    out += [block((0, y, top - (0.1 if y > 0 else -0.02)), (2 * w + 0.4, 0.09, 0.11), "Wood", 0.02) for y in (-d, d)]
    mats = ("ClayRoofRed", "Teal", "WoodPale", "Zinc", "Mustard", "ClayRoofRed", "Teal")
    out += [block((-w - 0.06 + i * 0.437, 0, top + 0.07 + rng.uniform(0, 0.02)), (0.45, 2 * d + 0.55, 0.04), mats[i], 0.012, (-2.6, rng.uniform(-2, 2), rng.uniform(-1.5, 1.5))) for i in range(7)]
    # the start of the zipline: a strong beam with a wheel
    out += [block((0, -d + 0.1, top + 0.12), (0.16, 0.7, 0.16), "Wood", 0.03), ring((0, -d - 0.18, 7.05), 0.09, 0.03, M("Iron"), (0, 90, 0)), drum((0, -d - 0.18, 7.02), 0.03, 0.05, "Iron", sides=10)]
    # a crate to sit on, a jar of fireflies, a flag, and the house rules
    out += [block((0.85, 0.72, z + 0.2), (0.5, 0.45, 0.4), "WoodPale", 0.03, (0, 0, 8)), lathe((0.85, 0.72, z + 0.4), [(0.075, 0), (0.09, 0.05), (0.09, 0.17), (0.06, 0.21)], "EyeGlow", 14), drum((0.85, 0.72, z + 0.61), 0.065, 0.03, "Iron", sides=12)]
    out += [tube([(w, d, top), (w, d, top + 1.0)], [0.026, 0.02], M("Wood"), 7), solid([(w, d, top + 0.98), (w + 0.62, d - 0.08, top + 0.76), (w, d, top + 0.54)], [(0, 1, 2), (2, 1, 0)], "RedPaint", smooth=False)]
    # the ladder up the left side
    lx = -w - 0.16
    for y in (-0.33, 0.13):
        out.append(tube([(lx - 0.16, y, 0.0), (lx, y, z + 0.95)], [0.04, 0.036], M("Wood"), 8))
    out += [tube([(lx - 0.16 + 0.16 * k / 16.0, -0.36, 0.28 + k * 0.29), (lx - 0.16 + 0.16 * k / 16.0, 0.16, 0.28 + k * 0.29 + rng.uniform(-0.02, 0.02))], [0.026, 0.026], M("WoodPale"), 7) for k in range(16)]
    # a tire swing, because of course
    return out + [tube([(1.15, 0.66, 4.3), (1.2, 0.6, 1.25)], [0.018, 0.018], M("Rope"), 6), ring((1.2, 0.6, 0.9), 0.28, 0.1, M("Rubber"), (90, 0, 20))]


def tree_birch():
    """Two thin sisters that lean on each other's gossip."""
    out = []
    for x, lean, tall in ((-0.28, -0.35, 5.0), (0.3, 0.5, 4.3)):
        line = [(x, 0, -0.1), (x + lean * 0.15, 0.03, tall * 0.35), (x + lean * 0.55, -0.02, tall * 0.7), (x + lean, 0.02, tall)]
        out.append(tube(line, [0.17, 0.13, 0.1, 0.04], M("BirchBark"), 12))
        for i in range(12):  # dark marks
            t = rng.uniform(0.04, 0.72)
            k = min(2, int(t * 3))
            a, b = Vector(line[k]), Vector(line[k + 1])
            at, turn = a.lerp(b, t * 3 - k), rng.uniform(0, math.tau)
            r = 0.165 - 0.09 * t
            out.append(ball((at.x + math.cos(turn) * r * 0.85, at.y + math.sin(turn) * r * 0.85, at.z), (0.05, 0.05, rng.uniform(0.012, 0.03)), M("Rubber"), detail=8))
        out += crown([((x + lean * t + rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), tall * t + 0.3), r) for t, r in ((0.62, 0.55), (0.8, 0.7), (0.95, 0.55), (1.08, 0.34))], 900, 0.16, ("LeafLight", "Leaf"))
    return out + [block((-0.35, -0.2, 1.75), (0.26, 0.2, 0.32), "RedPaint", 0.02, (0, 4, 0)), ball((-0.35, -0.3, 1.78), (0.05, 0.02, 0.05), M("Rubber"), detail=10), tube([(-0.35, -0.28, 1.68), (-0.35, -0.38, 1.67)], [0.012, 0.012], M("Wood"), 5)] + little_bird_roof(-0.35, -0.2, 1.95)


def little_bird_roof(x, y, z):
    return [block((x + s * 0.09, y - 0.02, z), (0.24, 0.3, 0.03), "ClayRoofBlue", 0.008, (0, s * 38, 0)) for s in (-1, 1)]


def tree_blossom():
    """Wide and pink, held up by a crutch in its old age."""
    out = [tube([(0, 0, -0.1), (0.1, 0, 0.5), (-0.1, 0, 1.1), (0.15, 0, 1.7)], [0.33, 0.24, 0.22, 0.18], M("Bark"), 12)] + roots(0.3, 6)
    for path in (((0.1, 0, 1.5), (0.8, 0.1, 2.0), (1.6, 0.0, 2.2)), ((0.05, 0, 1.4), (-0.7, -0.1, 2.0), (-1.4, 0.1, 2.5)), ((0.1, 0, 1.6), (0.2, 0.5, 2.3), (0.3, 0.9, 2.8)), ((0.1, 0, 1.6), (0.1, -0.5, 2.3), (0.0, -0.8, 2.7))):
        out.append(tube(path, [0.15, 0.1, 0.05], M("Bark"), 8))
    out += crown((((1.6, 0, 2.5), 0.72), ((-1.45, 0.1, 2.8), 0.85), ((0.3, 0.9, 3.0), 0.85), ((0, -0.7, 3.0), 0.8), ((0.1, 0.1, 3.5), 0.9), ((0.9, 0.3, 3.1), 0.7)), 2400, 0.16, ("LeafPink", "LeafPale"))
    out += [ball((math.cos(a) * r, math.sin(a) * r, 0.015), (0.06, 0.04, 0.008), M("LeafPale"), (0, 0, math.degrees(a)), 6) for a, r in [(rng.uniform(0, math.tau), rng.uniform(0.5, 2.1)) for _ in range(60)]]
    return out + [tube([(1.35, -0.05, 0), (1.3, 0, 2.05)], [0.05, 0.05], M("WoodPale"), 8), block((1.3, 0, 2.06), (0.4, 0.12, 0.08), "WoodPale", 0.03), ring((1.33, -0.02, 1.0), 0.056, 0.02, M("RedPaint"))]


def duck_pond():
    """Garden pond. One of them is the chief."""
    n = 26
    edge = [(math.cos(math.tau * i / n) * 1.45 * (1 + 0.1 * math.sin(i * 0.9)), math.sin(math.tau * i / n) * 1.1 * (1 + 0.1 * math.cos(i * 1.3))) for i in range(n)]
    out = [solid([(0, 0, 0.07)] + [(x, y, 0.07) for x, y in edge], [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)], "Water")]
    out += [ball((x * 1.04, y * 1.04, 0.05), (rng.uniform(0.15, 0.22), rng.uniform(0.13, 0.18), rng.uniform(0.09, 0.15)), M(rng.choice(("Stone", "StoneLight"))), (0, 0, rng.uniform(0, 180)), 9) for x, y in edge]
    out += duck((0.15, -0.3, 0.03), 1.25, 0.5, "Rubber")
    for i in range(4):
        out += duck((0.55 + i * 0.22 - (i > 2) * 0.1, -0.05 + i * 0.16, 0.05), 0.62, 0.9 + i * 0.2)
    for i in range(9):  # reeds
        x, y = -0.95 + rng.uniform(-0.25, 0.25), 0.55 + rng.uniform(-0.15, 0.2)
        tall = rng.uniform(0.7, 1.2)
        out += [tube([(x, y, 0), (x + 0.04, y, tall)], [0.012, 0.008], M("LeafDark"), 5), ball((x + 0.04, y, tall), (0.03, 0.03, 0.1), M("Bark"), detail=8)]
    out += [plate((-0.5 + i * 0.35, -0.55 + i * 0.12, 0.085), arc(0.16, 20, 340, 14), 0.01, "LeafLight", (90, 0, i * 50)) for i in range(2)]
    # no fishing, and somebody who does
    return out + [tube([(1.35, 0.8, 0), (1.35, 0.8, 0.95)], [0.03, 0.03], M("Wood"), 6), block((1.35, 0.77, 0.95), (0.62, 0.04, 0.36), "WoodPale", 0.03, (0, 4, 0))] + put(cat_sitting("Ginger"), -1.55, -0.75, 0.12, 0.6)


def shed():
    """Crooked, locked, and something in there is awake."""
    out = []
    for i in range(10):
        x = -0.99 + i * 0.22
        out.append(block((x, -0.8, 1.05 + rng.uniform(-0.03, 0.03)), (0.21, 0.06, 2.1), rng.choice(("Teal", "Teal", "DoorTeal")), 0.014, (0, rng.uniform(-1.2, 1.2), 0)))
        out.append(block((x, 0.8, 1.05), (0.21, 0.06, 2.1), "Teal", 0.014))
    for s in (-1, 1):
        out += [block((s * 1.08, -0.7 + i * 0.235, 1.15), (0.06, 0.22, 2.3), rng.choice(("Teal", "DoorTeal", "Wood")), 0.014, (rng.uniform(-1, 1), 0, 0)) for i in range(7)]
        for j in range(5):
            out.append(block((s * 0.62, -0.88 + j * 0.44, 2.42), (1.46, 0.46, 0.05), "Zinc" if (j + s) % 3 else "ClayRoofRed", 0.012, (0, s * 26, rng.uniform(-1, 1))))
        out.append(solid([(-1.08, s * 0.8, 2.08), (1.08, s * 0.8, 2.08), (0, s * 0.8, 2.66)], [(0, 1, 2), (2, 1, 0)], "Teal", smooth=False))
    out += [block((0.3, -0.86, 0.98), (0.86, 0.05, 1.84), "WoodPale", 0.015)] + [block((0.3, -0.9, z), (0.84, 0.03, 0.12), "Wood", 0.012) for z in (0.4, 1.6)] + [block((0.3, -0.9, 1.0), (1.35, 0.03, 0.1), "Wood", 0.012, (0, 54, 0))]
    out += [block((0.62, -0.93, 1.02), (0.13, 0.05, 0.13), "Gold", 0.02), ring((0.62, -0.93, 1.1), 0.045, 0.014, M("Iron"), (90, 0, 0)), pane(-0.55, -0.845, 1.45, 0.5, 0.45, 0.9, 2), block((-0.55, -0.87, 1.45), (0.03, 0.03, 0.46), "Trim", 0), block((-0.55, -0.87, 1.45), (0.5, 0.03, 0.03), "Trim", 0)]
    out += [block((-0.55 + a * 0.27, -0.87, 1.45), (0.06, 0.05, 0.56), "Trim", 0.012) for a in (-1, 1)] + [block((-0.55, -0.87, 1.45 + a * 0.25), (0.6, 0.05, 0.06), "Trim", 0.012) for a in (-1, 1)]
    # tools that lean, a pot, a wheelbarrow
    out += [tube([(-1.0, -1.05, 0), (-0.86, -0.87, 1.5)], [0.02, 0.02], M("WoodPale"), 6), block((-1.0, -1.06, 0.12), (0.3, 0.05, 0.3), "Iron", 0.03, (-8, 0, 0)), tube([(1.0, -1.1, 0.05), (0.92, -0.88, 1.6)], [0.02, 0.02], M("WoodPale"), 6), block((1.0, -1.1, 0.06), (0.44, 0.05, 0.05), "RedPaint", 0.01)]
    out += [block((0.96 - 0.16 + i * 0.08, -1.13, 0.03), (0.02, 0.09, 0.02), "Iron", 0) for i in range(5)]
    return out + put(crate(0.45), -1.55, -0.2, 0) + leaves([ball((-1.55, -0.2, 0.5), (0.2, 0.2, 0.14), M("Soil"), detail=8)], 70, 0.14) + put(cat_sitting("Feather", True), 0.35, -0.55, 2.52)


def sunflowers():
    """They all look at the moon. Somebody should tell them."""
    out = [ball((0, 0, 0.02), (1.2, 0.4, 0.1), M("Soil"), detail=16)]
    for i in range(7):
        x, y, tall = -0.95 + i * 0.32, rng.uniform(-0.15, 0.15), rng.uniform(1.3, 2.1)
        lean = rng.uniform(-0.12, 0.12)
        out.append(tube([(x, y, 0), (x + lean * 0.4, y, tall * 0.6), (x + lean, y - 0.06, tall)], [0.032, 0.026, 0.02], M("LeafDark"), 7))
        for k in range(3):
            s, z = (-1) ** k, tall * (0.25 + 0.2 * k)
            out.append(ball((x + s * 0.16, y, z), (0.17, 0.09, 0.02), M("Leaf"), (0, s * 25, rng.uniform(-30, 30)), 8))
        k = rng.uniform(0.85, 1.15)
        c = (x + lean, y - 0.12, tall + 0.05)
        for p in range(14):
            a = math.tau * p / 14
            out.append(ball((c[0] + math.cos(a) * 0.19 * k, c[1] + 0.01, c[2] + math.sin(a) * 0.19 * k), (0.085 * k, 0.018, 0.038 * k), M("Mustard" if p % 2 else "Plastic Yellow"), (0, -math.degrees(a), 0), 7))
        out.append(ball(c, (0.13 * k, 0.05, 0.13 * k), M("Bark"), detail=20))
        for q in range(34):  # seeds, in the spiral that real ones have
            a, r = q * 2.39996, 0.118 * k * math.sqrt(q / 34)
            out.append(ball((c[0] + math.cos(a) * r, c[1] - 0.05 * math.sqrt(max(0.0, 1 - (r / (0.13 * k)) ** 2)), c[2] + math.sin(a) * r), 0.0085 * k, M("Crust" if r > 0.075 * k else "WoodDark" if "WoodDark" in COLORS else "Soil"), detail=5))
    return out


def pine_lights():
    """The town tree: a snowy pine with lights that someone wound around it in one go."""
    import snow_town
    out = snow_town.pine_snow()
    spots = []
    for i in range(46):
        t = i / 45
        a, r, z = t * math.tau * 4.6, 1.22 * (1 - t) + 0.13, 0.42 + t * 3.0
        spots.append((math.cos(a) * r, math.sin(a) * r, z))
    out.append(tube(spots, [0.012] * len(spots), M("Iron"), 4))
    out += [ball((x * 1.03, y * 1.03, z - 0.05), (0.05, 0.05, 0.065), M(("LampGlow", "RedPaint", "LampGlow", "Teal", "LampGlow", "Mustard")[i % 6]), detail=8) for i, (x, y, z) in enumerate(spots)]
    star = [((0.3 if i % 2 == 0 else 0.13) * math.sin(math.pi * i / 5), (0.3 if i % 2 == 0 else 0.13) * math.cos(math.pi * i / 5)) for i in range(10)]
    return out + [plate((0, 0, 4.05), star, 0.07, "LampGlow", (0, 9, 0))]


def snow_fort():
    """Built for a war that starts after dinner."""
    import snow_town
    out = []
    for row in range(4):
        for i in range(13):
            a = math.radians(-160 + i * 11.6 + (5.8 if row % 2 else 0))
            if row == 3 and i % 2:
                continue
            out.append(block((math.cos(a) * 1.5, math.sin(a) * 1.5, 0.15 + row * 0.27), (0.24, 0.31, 0.26), "Snow" if rng.random() < 0.7 else "Ice", 0.05, (0, 0, math.degrees(a) + rng.uniform(-3, 3))))
    for x, y, count in ((-0.55, 0.0, 3), (0.6, -0.15, 3)):  # piles of ammunition
        for j in range(count):
            for i in range(count - j):
                for k in range(count - j):
                    out.append(ball((x + (i - (count - j) / 2) * 0.17, y + (k - (count - j) / 2) * 0.17, 0.09 + j * 0.13), 0.09, M("Snow"), detail=9))
    out += [tube([(0, -1.45, 0.9), (0.03, -1.45, 2.1)], [0.025, 0.02], M("Wood"), 6), solid([(0.03, -1.45, 2.08), (0.62, -1.5, 1.95), (0.55, -1.42, 1.72), (0.03, -1.45, 1.68)], [(0, 1, 2, 3), (3, 2, 1, 0)], "ClothRed", smooth=False)]
    out += put([lathe((0, 0, 0), [(0.16, 0), (0.19, 0.05), (0.19, 0.12), (0.0, 0.26)], "RedPaint", 14), ball((0, 0, 0.27), 0.06, M("Snow"), detail=8)], 0.95, -1.18, 0.98)  # a woolly hat keeps watch
    return out + [part for x, y, k in ((-1.7, 0.2, 0.4), (1.7, 0.1, 0.45), (0.3, 0.9, 0.35)) for part in snow_town.heap((x, y, 0), k)]


def sauna():
    """A barrel with a stove. Pajamas are waiting outside."""
    out, n = [], 26
    for i in range(n):
        a = math.tau * i / n
        out.append(block((math.sin(a) * 1.05, 0, 1.3 + math.cos(a) * 1.05), (0.262, 2.5, 0.09), "WoodPale" if i % 3 else "Wood", 0.018, (0, math.degrees(a), 0)))
    out += [ring((0, y, 1.3), 1.11, 0.03, M("Iron"), (90, 0, 0)) for y in (-1.0, 0, 1.0)] + [block((0, y, 0.2), (1.7, 0.2, 0.4), "Wood", 0.03) for y in (-0.8, 0.8)]
    for y in (-1.12, 1.12):
        for i in range(8):
            x = -0.875 + i * 0.25
            tall = 2 * math.sqrt(max(0.02, 1.0 - x * x))
            out.append(block((x, y, 1.3), (0.24, 0.06, tall), "WoodPale", 0.012))
    out += [block((0, -1.18, 1.2), (0.74, 0.06, 1.6), "Wood", 0.03), pane(0, -1.225, 1.55, 0.34, 0.34), ring((0, -1.22, 1.55), 0.2, 0.035, M("Trim"), (90, 0, 0)), block((0.27, -1.24, 1.15), (0.05, 0.07, 0.3), "WoodPale", 0.015), block((0, -1.55, 0.14), (0.9, 0.5, 0.26), "WoodPale", 0.03)]
    out += [tube([(0.35, 0.7, 2.2), (0.35, 0.7, 3.0)], [0.1, 0.1], M("Iron"), 12), lathe((0.35, 0.7, 3.05), [(0.2, 0), (0, 0.14)], "Iron", 14)]
    cap = []
    for i in range(9):  # snow on top
        cap.append(ball((rng.uniform(-0.45, 0.45), -1.05 + i * 0.26, 2.33), (0.5, 0.3, 0.14), M("Snow"), detail=10))
    out.append(melt(cap, M("Snow"), 0.05, 2, 0.5))
    # a hook with pajamas, slippers, a bucket
    out += [tube([(0.72, -1.2, 1.9), (0.72, -1.32, 1.92)], [0.015, 0.015], M("Iron"), 5), block((0.72, -1.29, 1.55), (0.38, 0.09, 0.62), "ClothBlue", 0.05, (0, 4, 0)), block((0.52, -1.29, 1.62), (0.12, 0.08, 0.46), "ClothBlue", 0.04, (0, 14, 0)), block((0.93, -1.29, 1.6), (0.12, 0.08, 0.46), "ClothBlue", 0.04, (0, -8, 0))]
    out += [ball((-0.62 + i * 0.17, -1.55, 0.07), (0.065, 0.14, 0.06), M("ClothRed"), (0, 0, i * 14), 10) for i in range(2)]
    return out + [lathe((0.85, -1.6, 0), [(0.15, 0), (0.19, 0.3), (0.17, 0.3), (0.14, 0.04)], "Wood", 14), ring((0.85, -1.6, 0.2), 0.182, 0.016, M("Iron")), tube([(0.85, -1.6, 0.1), (1.0, -1.65, 0.62)], [0.02, 0.02], M("WoodPale"), 6)]


PIECES = {f.__name__: f for f in (tree_house, tree_lookout, tree_birch, tree_blossom, duck_pond, shed, sunflowers, pine_lights, snow_fort, sauna)}
