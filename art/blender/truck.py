"""The box truck of Totally Normal Movers: a chunky cartoon truck with sleepy headlights and a moustache.

The open back faces +Y. Cargo floor at 0.5, shelf tops at 1.05, desk top at 1.25; inside 2.3 wide, y from -1.9 to 3.0.
Smooth paint has names that no surface texture is made for (see world/textures/textures.gd).
"""
import math, os, sys
import bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import ball, export, join, material, pivot, preview, reset, ring, tube
OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
LOOKS = {"Glossy Red": ("e23b2e", 0.25), "Glossy Sun": ("ffc02e", 0.35), "Glossy Cream": ("fff0d0", 0.4), "Glossy Teal": ("18a394", 0.3), "Glossy Dark": ("7d1f22", 0.4),
         "Shiny Chrome": ("dfe6ec", 0.18, 0.85), "Rubber": ("23232b", 0.85), "Glassy": ("26466e", 0.06), "Ink": ("20202a", 0.5), "Lining": ("e8b98a", 0.8), "Plush Teal": ("1f8f86", 0.95), "Goosey": ("faf6ea", 0.6), "Beak": ("ff9a2e", 0.5), "Wood": ("a5673a", 0.7), "Moustache": ("4a2a1a", 0.8),
         "LampGlow": ("ffe3a0", 0.4, 0.0, 1.6), "Tail Glow": ("ff4a3a", 0.4, 0.0, 0.9), "Note White": ("f7f4ea", 0.9), "Note Mint": ("9fdcb8", 0.9), "Note Pink": ("f59bb0", 0.9), "Cork": ("cf9558", 0.95), "Cardboard": ("cf9a5f", 0.9), "Tape": ("ecd2a0", 0.6)}
MADE = {}

def M(name):
    if name not in MADE:
        look = LOOKS[name]; c = [int(look[0][i:i + 2], 16) / 255 for i in (0, 2, 4)]
        MADE[name] = material(name, c, *look[1:])
    return MADE[name]

def box(at, size, mat, bevel=0.03, turn=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=[math.radians(a) for a in turn]); o = bpy.context.object
    o.scale = size; bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(M(mat))
    if bevel:
        m = o.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = 4; bpy.ops.object.modifier_apply(modifier="b")
    for f in o.data.polygons: f.use_smooth = bevel > 0
    if bevel:
        m = o.modifiers.new("n", "WEIGHTED_NORMAL"); m.keep_sharp = True; bpy.ops.object.modifier_apply(modifier="n")
    return o

def loft(slices, mat, power=3.2, sides=48):
    """A soft body through slices of (y, half width, bottom, top)."""
    v, f = [], []
    for y, w, low, high in slices:
        for i in range(sides):
            a = math.tau * i / sides; c, s = math.cos(a), math.sin(a)
            v.append((math.copysign(abs(c) ** (2 / power), c) * w, y, (low + high) / 2 + math.copysign(abs(s) ** (2 / power), s) * (high - low) / 2))
    n = len(slices)
    for k in range(n - 1):
        for i in range(sides): j = (i + 1) % sides; f.append((k * sides + i, k * sides + j, (k + 1) * sides + j, (k + 1) * sides + i))
    f += [tuple(range(sides)), tuple(reversed(range((n - 1) * sides, n * sides)))]
    mesh = bpy.data.meshes.new("loft"); mesh.from_pydata(v, [], f); o = bpy.data.objects.new("loft", mesh); bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
    o.data.materials.append(M(mat))
    for p in o.data.polygons: p.use_smooth = len(p.vertices) == 4
    return o

def carve(body, tool, how="DIFFERENCE"):
    """Cuts a shape out of a body (or adds it). The cut wears the tool's material."""
    cut = body.modifiers.new("cut", "BOOLEAN"); cut.operation = how; cut.solver = "EXACT"; cut.object = tool; cut.material_mode = "TRANSFER"
    bpy.context.view_layer.update(); bpy.context.view_layer.objects.active = body; bpy.ops.object.modifier_apply(modifier="cut"); bpy.data.objects.remove(tool)

def open_back(o):
    """Takes off the flat end towards the cargo, so that glass is one layer."""
    back = max(v.co.y for v in o.data.vertices); mesh = o.data
    keep = [tuple(p.vertices) for p in mesh.polygons if not all(abs(mesh.vertices[i].co.y - back) < 1e-4 for i in p.vertices)]
    new = bpy.data.meshes.new("pane"); new.from_pydata([v.co[:] for v in mesh.vertices], [], keep); new.materials.append(mesh.materials[0]); o.data = new
    for p in new.polygons: p.use_smooth = len(p.vertices) == 4
    return o

def curve(points, radius, mat, sides=14): return tube(points, [radius] * len(points), M(mat), sides)

def arch(x, y, z, r, thick, mat, start=0, end=180, steps=16):
    return curve([(x, y + math.cos(math.radians(start + (end - start) * i / steps)) * r, z + math.sin(math.radians(start + (end - start) * i / steps)) * r) for i in range(steps + 1)], thick, mat)

out, wheels, ramp, nod = [], {}, [], []
# --- the box
out += [box((0, 0.55, 0.43), (2.46, 4.9, 0.14), "Wood", 0.02), box((0, -1.93, 1.65), (2.4, 0.08, 2.4), "Glossy Cream", 0.02), box((0, 0.55, 2.84), (2.42, 4.95, 0.08), "Glossy Cream", 0.02)]
out.append(loft([(-2.02, 1.12, 2.86, 3.0), (-1.9, 1.27, 2.78, 3.12), (0.5, 1.29, 2.78, 3.18), (2.95, 1.27, 2.78, 3.12), (3.08, 1.12, 2.86, 3.0)], "Glossy Teal", 3.0))
for s in (-1, 1):
    out += [box((s * 1.2, 0.55, 1.65), (0.1, 4.95, 2.4), "Glossy Sun", 0.03), box((s * 1.262, 0.55, 1.7), (0.05, 4.5, 1.8), "Glossy Cream", 0.02)]
    out += [curve([(s * 1.23, y, 0.5), (s * 1.24, y, 1.7), (s * 1.23, y, 2.85)], 0.1, "Glossy Teal") for y in (-1.94, 3.02)]
    out.append(curve([(s * 1.23, y, 0.48) for y in (-1.95, 0.5, 3.03)], 0.1, "Glossy Teal"))
    out += [ball((s * 1.33, y, z), (0.03, 0.045, 0.045), M("Shiny Chrome"), detail=10) for y in (-1.94, 3.02) for z in (0.75, 1.35, 1.95, 2.55)]
    out += [box((s * 1.14, y, 1.95), (0.04, 0.09, 1.7), "Glossy Cream", 0.012) for y in (-1.1, -0.1, 0.9, 1.9, 2.8)]       # ribs inside
    out += [box((s * 0.93, 1.0, 1.02), (0.46, 3.3, 0.06), "Wood", 0.02), box((s * 0.715, 1.0, 1.0), (0.04, 3.3, 0.1), "Glossy Teal", 0.018)]
    out += [box((s * 0.93, y, 0.75), (0.42, 0.07, 0.5), "Wood", 0.015) for y in (-0.55, 1.0, 2.55)]
    for y, z, k in ((0.2, 0.68, 0.34), (1.75, 0.66, 0.3)):
        out += [box((s * 0.93, y, z), (0.36, 0.55, k), "Cardboard", 0.02, (0, 0, 4 * s)), box((s * 0.93, y, z + k / 2), (0.09, 0.56, 0.012), "Tape", 0.0, (0, 0, 4 * s))]
    out += [ball((s * 1.05, 3.1, 0.68), (0.11, 0.05, 0.11), M("Tail Glow"), detail=16), ring((s * 1.05, 3.08, 0.68), 0.12, 0.025, M("Shiny Chrome"), (90, 0, 0))]
# --- the cab: a round nose in front of a bubble cabin
cab = loft([(-1.98, 1.06, 0.45, 2.3), (-2.1, 1.13, 0.42, 2.42), (-2.5, 1.14, 0.42, 2.5), (-2.8, 1.09, 0.42, 2.42), (-3.02, 1.0, 0.42, 2.1), (-3.12, 0.86, 0.45, 1.7)], "Glossy Red", 3.4)
hollow = loft([(-2.04, 0.98, 0.95, 2.2), (-2.2, 1.05, 0.95, 2.32), (-2.75, 1.03, 0.95, 2.32), (-3.0, 0.92, 0.95, 2.02)], "Lining", 4.5)
carve(hollow, loft([(-2.7, 0.87, 1.45, 2.22), (-3.4, 0.78, 1.45, 2.08)], "Lining", 3.6), "UNION")       # windscreen
for s in (-1, 1):
    hole = loft([(-2.2, 0.3, 1.47, 2.15), (-2.77, 0.3, 1.47, 2.14)], "Lining", 6); hole.location.x = s * 1.13
    carve(hollow, hole, "UNION")
carve(cab, hollow)
out.append(cab)
out.append(loft([(-2.9, 0.98, 0.42, 1.42), (-3.2, 0.97, 0.4, 1.4), (-3.55, 0.9, 0.42, 1.3), (-3.74, 0.76, 0.48, 1.16), (-3.82, 0.55, 0.58, 1.04)], "Glossy Red", 2.7))
out.append(loft([(-2.0, 0.86, 2.36, 2.52), (-2.45, 0.9, 2.4, 2.62), (-2.95, 0.84, 2.3, 2.5), (-3.2, 0.7, 2.24, 2.36)], "Glossy Cream", 2.8))   # roof and sun visor
out.append(open_back(loft([(-2.86, 0.92, 1.42, 2.28), (-3.06, 0.88, 1.42, 2.18), (-3.16, 0.8, 1.46, 2.04)], "Glassy", 3.6)))            # windscreen
out += [curve([(x, -3.13, 1.5), (x + 0.3, -3.17, 1.72)], 0.014, "Ink", 8) for x in (-0.45, 0.1)]
out += [curve([(-0.02, -2.86 - 0.1 * i, 1.44 - 0.012 * i * i) for i in range(9)], 0.028, "Glossy Cream", 10)]                             # stripe on the bonnet
for s in (-1, 1):
    out += [loft([(-2.18, 0.03, 1.5, 2.12), (-2.24, 0.045, 1.44, 2.2), (-2.72, 0.045, 1.44, 2.18), (-2.8, 0.03, 1.52, 2.08)], "Glassy", 5)]
    out[-1].location.x = s * 1.13
    out += [arch(s * 1.1, -2.48, 0.95, 0.42, 0.012, "Glossy Dark", 200, 340), box((s * 1.18, -2.22, 1.28), (0.05, 0.2, 0.05), "Shiny Chrome", 0.02)]
    out += [curve([(s * 1.08, -2.95, 1.75), (s * 1.34, -3.0, 1.82)], 0.022, "Shiny Chrome", 10), loft([(-0.06, 0.1, -0.17, 0.17), (0.0, 0.13, -0.21, 0.21), (0.05, 0.1, -0.17, 0.17)], "Glossy Red", 2.4)]
    out[-1].location = (s * 1.4, -3.0, 1.84)
    # headlights with sleepy lids
    out += [ball((s * 0.6, -3.62, 1.12), (0.27, 0.22, 0.27), M("Shiny Chrome"), detail=28), ball((s * 0.6, -3.72, 1.12), (0.215, 0.16, 0.215), M("LampGlow"), detail=28)]
    lid = ball((s * 0.6, -3.7, 1.14), (0.26, 0.215, 0.255), M("Glossy Red"), detail=28)
    bpy.context.view_layer.objects.active = lid; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.bisect(plane_co=(s * 0.6, -3.7, 1.2), plane_no=(-s * 0.16, 0, -1), clear_outer=True, use_fill=True); bpy.ops.object.mode_set(mode="OBJECT"); out.append(lid)
    # half of the moustache under the grille
    out.append(tube([(0, -3.93, 0.8), (s * 0.2, -3.96, 0.74), (s * 0.45, -3.92, 0.68), (s * 0.68, -3.84, 0.74), (s * 0.78, -3.78, 0.88)], [0.08, 0.125, 0.115, 0.07, 0.012], M("Moustache"), 18))
    # wheels
    for y, r in ((-2.75, 0.42), (1.75, 0.42)):
        x = s * 1.08
        made = wheels[("WheelFront" if y < 0 else "WheelBack") + ("L" if s < 0 else "R")] = ((x, y, r), [])
        made[1].extend([ring((x, y, r), r - 0.15, 0.155, M("Rubber"), (0, 90, 0)), ball((x, y, r), (0.1, 0.24, 0.24), M("Glossy Cream"), detail=24), ball((x + s * 0.09, y, r), (0.045, 0.11, 0.11), M("Shiny Chrome"), detail=16)])
        made[1].extend([ball((x + s * 0.085, y + 0.165 * math.cos(math.tau * i / 5), r + 0.165 * math.sin(math.tau * i / 5)), (0.02, 0.025, 0.025), M("Ink"), detail=8) for i in range(5)])
    out += [arch(s * 1.08, -2.75, 0.4, 0.5, 0.13, "Glossy Red", 0, 180), box((s * 1.02, 1.1, 0.34), (0.05, 0.06, 0.3), "Rubber", 0.01), box((s * 1.02, 2.45, 0.3), (0.34, 0.04, 0.36), "Rubber", 0.01)]
    out += [box((s * 1.12, -2.08, 0.42), (0.3, 0.36, 0.07), "Shiny Chrome", 0.025)]
out += [ball((0, -3.93, 0.98), (0.1, 0.09, 0.1), M("Glossy Sun"), detail=18), curve([(-0.95, -3.62, 0.46), (-0.55, -3.86, 0.44), (0, -3.94, 0.44), (0.55, -3.86, 0.44), (0.95, -3.62, 0.46)], 0.1, "Shiny Chrome", 16)]
out += [box((0, -4.05, 0.46), (0.46, 0.03, 0.16), "Note White", 0.015)] + [box((x, -4.07, 0.46), (0.045, 0.012, 0.08), "Ink", 0) for x in (-0.15, -0.05, 0.05, 0.15)]
# --- inside the cab: a sagging bench, a wheel, a dashboard, and a goose in a burglar's mask who nods at everything
out += [box((0, -2.32, 1.08), (1.86, 0.5, 0.2), "Plush Teal", 0.08), box((0, -2.12, 1.42), (1.86, 0.15, 0.62), "Plush Teal", 0.07, (-6, 0, 0))] + [curve([(x, -2.215, 1.2), (x, -2.185, 1.68)], 0.012, "Glossy Sun", 6) for x in (-0.6, -0.2, 0.2, 0.6)]
out += [box((s * 0.45, -2.11, 1.83), (0.36, 0.11, 0.2), "Plush Teal", 0.05) for s in (-1, 1)] + [box((-0.28, -2.2, 1.45), (0.24, 0.02, 0.2), "Note Pink", 0.008, (-6, 12, 0))]      # a patch
out += [box((0, -2.86, 1.33), (1.84, 0.26, 0.22), "Glossy Dark", 0.06), curve([(0.42, -2.8, 1.36), (0.42, -2.62, 1.47)], 0.035, "Ink", 10), ring((0.42, -2.6, 1.49), 0.185, 0.024, M("Ink"), (62, 0, 0)), ball((0.42, -2.605, 1.485), (0.06, 0.03, 0.05), M("Glossy Sun"), detail=14)]
out += [curve([(0.42, -2.605, 1.485), (0.42 + math.cos(a) * 0.18, -2.6 + math.sin(a) * 0.085, 1.49 + math.sin(a) * 0.16)], 0.016, "Ink", 8) for a in (0.2, 2.94, 4.71)]
out += [curve([(-0.62, -2.88, 1.43), (-0.62, -2.88, 1.6)], 0.045, "Note White", 14), curve([(-0.62, -2.88, 1.48), (-0.62, -2.88, 1.545)], 0.048, "Cork", 14), box((-0.38, -2.86, 1.45), (0.24, 0.2, 0.012), "Note Mint", 0, (4, 0, 24)), box((-0.4, -2.85, 1.462), (0.2, 0.17, 0.01), "Note White", 0, (4, 0, -12))]
out += [box((0, -2.93, 2.1), (0.34, 0.03, 0.09), "Shiny Chrome", 0.012), curve([(0, -2.93, 2.1), (0, -2.9, 2.3)], 0.01, "Ink", 6)]                    # mirror, and a sock instead of a scented tree
out += [curve([(0.1, -2.91, 2.06), (0.11, -2.91, 1.98)], 0.005, "Ink", 5), tube([(0.11, -2.91, 1.99), (0.11, -2.91, 1.86), (0.17, -2.92, 1.8)], [0.038, 0.035, 0.03], M("Note Pink"), 10), curve([(0.11, -2.91, 1.97), (0.11, -2.91, 1.945)], 0.041, "Glossy Red", 10)]
out += [ball((0, -2.5, 2.3), (0.13, 0.13, 0.035), M("LampGlow"), detail=14), ball((0.02, -2.86, 1.5), (0.075, 0.095, 0.075), M("Goosey"), detail=18), tube([(0.02, -2.78, 1.51), (0.02, -2.73, 1.56)], [0.04, 0.008], M("Goosey"), 8), box((0.02, -2.86, 1.44), (0.17, 0.2, 0.025), "Glossy Sun", 0.01)]
nod += [tube([(0.02, -2.92, 1.53), (0.02, -2.95, 1.62), (0.02, -2.94, 1.7)], [0.034, 0.026, 0.028], M("Goosey"), 10), ball((0.02, -2.95, 1.73), (0.06, 0.066, 0.058), M("Goosey"), detail=18), ball((0.02, -2.96, 1.742), (0.063, 0.062, 0.021), M("Ink"), detail=18), tube([(0.02, -3.0, 1.72), (0.02, -3.065, 1.708)], [0.03, 0.01], M("Beak"), 10)]
nod += [ball((0.02 + s * 0.03, -3.013, 1.746), (0.016, 0.01, 0.015), M("Goosey"), detail=10) for s in (-1, 1)] + [ball((0.02 + s * 0.03, -3.022, 1.746), 0.007, M("Ink"), detail=8) for s in (-1, 1)]
# --- lashed to the roof: a rolled rug, two boxes and a horn
out += [curve([(-0.55, -1.1, 3.32), (-0.55, 1.5, 3.32)], 0.17, "Glossy Dark", 20)] + [ring((-0.55, y, 3.32), 0.172, 0.022, M("Glossy Sun"), (90, 0, 0)) for y in (-0.9, 0.2, 1.3)]
out += [box((0.45, 0.2, 3.42), (0.8, 0.9, 0.5), "Cardboard", 0.03, (0, 0, 9)), box((0.45, 0.2, 3.675), (0.14, 0.92, 0.015), "Tape", 0, (0, 0, 9)), box((0.4, 0.15, 3.83), (0.5, 0.5, 0.3), "Cardboard", 0.03, (0, 0, -14))]
out += [curve([(-0.95, y, 3.1), (-0.6, y, 3.52), (0.1, y, 3.7), (0.75, y, 3.7), (0.98, y, 3.1)], 0.018, "Glossy Teal", 8) for y in (0.02, 0.4)]
# --- ramp
ramp += [box((0, 3.88, 0.225), (1.3, 1.86, 0.06), "Shiny Chrome", 0.015, (-15.6, 0, 0))] + [box((0, 3.2 + i * 0.27, 0.45 - i * 0.0755), (1.16, 0.05, 0.03), "Glossy Teal", 0.01, (-15.6, 0, 0)) for i in range(6)]
# --- desk, computer, mug and cork board
out += [box((0, -1.62, 1.22), (1.5, 0.54, 0.06), "Wood", 0.02), box((-0.68, -1.62, 0.85), (0.08, 0.5, 0.7), "Glossy Teal", 0.02), box((0.68, -1.62, 0.85), (0.08, 0.5, 0.7), "Glossy Teal", 0.02),
        box((0, -1.77, 1.56), (0.86, 0.13, 0.56), "Glossy Cream", 0.05), box((0, -1.708, 1.57), (0.74, 0.02, 0.44), "Ink", 0.01), box((0, -1.74, 1.27), (0.1, 0.08, 0.1), "Glossy Cream", 0.02), box((0, -1.7, 1.258), (0.34, 0.2, 0.03), "Glossy Cream", 0.012),
        box((0, -1.47, 1.265), (0.46, 0.16, 0.03), "Glossy Cream", 0.01), ball((0.34, -1.48, 1.265), (0.035, 0.055, 0.025), M("Glossy Cream"), detail=14), curve([(-0.5, -1.5, 1.25), (-0.5, -1.5, 1.36)], 0.05, "Glossy Red", 18),
        box((0.62, -1.7, 1.45), (0.2, 0.34, 0.4), "Glossy Cream", 0.03), box((0, -1.87, 2.25), (1.7, 0.03, 0.6), "Cork", 0.01), box((0, -1.875, 2.25), (1.78, 0.03, 0.68), "Glossy Teal", 0.012)]
out += [box((x, -1.845, z), (0.24, 0.01, 0.18), m, 0, (0, t, 0)) for x, z, m, t in ((-0.55, 2.32, "Note White", 6), (-0.2, 2.2, "Note Mint", -5), (0.2, 2.33, "Note White", 3), (0.56, 2.2, "Note Pink", -8))]
out += [ball((0, 0.5, 2.78), (0.16, 0.5, 0.04), M("LampGlow"), detail=14)]
for o in out + ramp:
    if o.location.length: bpy.context.view_layer.objects.active = o
# The wheels and the ramp move, so they are parts of their own.
pivot(join(out, "Truck"), (0, 0, 0)); pivot(join(ramp, "Ramp"), (0, 3.02, 0.47)); pivot(join(nod, "Nod"), (0.02, -2.92, 1.53))
for name, (middle, parts) in wheels.items(): pivot(join(parts, name), middle)
export(OUT)
preview(PICTURE, (0, -0.6, 1.5), 11.5, 30, 1.8); preview(PICTURE.replace(".png", "_b.png"), (0, 0, 1.5), 11, 150, 2.0)
preview(PICTURE.replace(".png", "_c.png"), (0, -2.8, 1.75), 4.2, 14, 0.25)
