"""The player's burglar. Cosmetics are separate parts named Hat_*, Face_* and Back_*.

Materials Shirt, Stripe, Pants and Glove are recolored in Godot by the chosen outfit.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *

OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
reset()
shirt = material("Shirt", (0.13, 0.13, 0.17), 0.9)
stripe = material("Stripe", (0.94, 0.93, 0.9), 0.9)
pants = material("Pants", (0.16, 0.18, 0.27), 0.9)
glove = material("Glove", (0.1, 0.1, 0.12), 0.7)
skin = material("Skin", (0.93, 0.7, 0.55), 0.55)
blush = material("Blush", (0.93, 0.52, 0.45), 0.55)
white = material("White", (1, 1, 1), 0.25)
dark = material("Dark", (0.05, 0.05, 0.07), 0.3)
red = material("Red", (0.85, 0.16, 0.16), 0.6)
gold = material("Gold", (1.0, 0.76, 0.22), 0.25, 0.7)
teal = material("Teal", (0.16, 0.55, 0.56), 0.6)
sack = material("Sack", (0.72, 0.55, 0.34), 0.95)
yellow = material("Yellow", (1.0, 0.8, 0.2), 0.6)
pink = material("Pink", (0.97, 0.45, 0.66), 0.6)
brown = material("Brown", (0.42, 0.25, 0.14), 0.9)
glass = material("Lens", (0.1, 0.1, 0.16), 0.08)
BAND = 0.075

# --- body ---
top = melt([ball((0, 0, 0.72), (0.23, 0.2, 0.2)), ball((0, -0.02, 0.8), (0.215, 0.195, 0.19)), ball((0, 0, 0.98), (0.17, 0.14, 0.15)),
            ball((0.15, 0, 1.02), 0.08), ball((-0.15, 0, 1.02), 0.08)], shirt, 0.011, 10, 0.5)
stripes(top, stripe, BAND)
head = melt([ball((0, 0, 1.33), (0.215, 0.2, 0.21)), ball((0.09, -0.08, 1.27), 0.11), ball((-0.09, -0.08, 1.27), 0.11),
             ball((0.21, 0.01, 1.32), (0.03, 0.045, 0.055)), ball((-0.21, 0.01, 1.32), (0.03, 0.045, 0.055))], skin, 0.01, 7, 0.4)
body = [top, head, ring((0, 0, 1.12), 0.09, 0.035, shirt), ring((0, 0, 0.6), 0.2, 0.028, dark, stretch=(1, 0.9, 1)),
        ball((0, -0.2, 0.6), (0.045, 0.016, 0.035), gold), ball((0, -0.225, 1.3), (0.04, 0.04, 0.036), blush)]
for s in (-1, 1):
    body += [ball((s * 0.08, -0.168, 1.375), (0.05, 0.042, 0.056), white), ball((s * 0.074, -0.205, 1.375), (0.023, 0.014, 0.028), dark),
             ball((s * 0.066, -0.219, 1.387), 0.008, white), ball((s * 0.145, -0.152, 1.285), (0.03, 0.016, 0.02), blush)]
body.append(tube([(-0.055, -0.19, 1.232), (0.0, -0.203, 1.212), (0.075, -0.183, 1.246)], [0.007, 0.009, 0.005], dark))
pivot(join(body, "Body"), (0, 0, 0))

for s, name in ((1, "LegL"), (-1, "LegR")):
    leg = tube([(s * 0.1, 0, 0.62), (s * 0.105, 0, 0.35), (s * 0.105, 0, 0.1)], [0.105, 0.09, 0.085], pants)
    shoe = melt([ball((s * 0.105, -0.04, 0.05), (0.075, 0.125, 0.05)), ball((s * 0.105, -0.11, 0.055), (0.072, 0.065, 0.055))], glove, 0.01, 5, 0.5)
    pivot(join([leg, shoe, ball((s * 0.105, -0.05, 0.016), (0.08, 0.135, 0.016), white)], name), (s * 0.1, 0, 0.55))
for s, name in ((1, "ArmL"), (-1, "ArmR")):
    arm = tube([(s * 0.17, 0, 1.03), (s * 0.255, -0.01, 0.89), (s * 0.275, -0.05, 0.72)], [0.068, 0.06, 0.062], shirt)
    stripes(arm, stripe, BAND)
    hand = melt([ball((s * 0.278, -0.065, 0.66), (0.052, 0.056, 0.06)), ball((s * 0.245, -0.1, 0.675), (0.02, 0.024, 0.036))], glove, 0.008, 4, 0.6)
    pivot(join([arm, hand, ring((s * 0.276, -0.055, 0.708), 0.055, 0.014, glove, (-14, 0, 0))], name), (s * 0.18, 0, 1.02))


def part(name, pieces):
    pivot(join(pieces, name), (0, 0, 0))


# --- hats ---
dome = melt([ball((0, 0.015, 1.44), (0.222, 0.21, 0.175))], shirt, 0.012, 3, 0.5)
part("Hat_beanie", [dome, ring((0, 0.01, 1.435), 0.208, 0.034, shirt, (5, 0, 0)), ball((0, 0.02, 1.63), 0.045, stripe)])
cone = tube([(0, 0.01, 1.48), (0.0, 0.02, 1.66), (0.0, 0.03, 1.85)], [0.135, 0.075, 0.012], pink)
stripes(cone, yellow, 0.055, slant=(0.7, 0, 0))
part("Hat_party", [cone, ball((0, 0.03, 1.86), 0.04, teal)])
cap = melt([ball((0, 0.015, 1.45), (0.218, 0.208, 0.155))], red, 0.012, 3, 0.5)
part("Hat_propeller", [cap, ball((0, -0.17, 1.455), (0.13, 0.12, 0.014), yellow, (10, 0, 0)), tube([(0, 0.015, 1.58), (0, 0.015, 1.67)], [0.012, 0.012], dark),
                       ball((0.1, 0.015, 1.67), (0.1, 0.03, 0.008), yellow, (18, 0, 0)), ball((-0.1, 0.015, 1.67), (0.1, 0.03, 0.008), teal, (-18, 0, 0)),
                       ball((0, 0.015, 1.68), 0.02, red)])
bpy.ops.mesh.primitive_cylinder_add(radius=0.165, depth=0.3, location=(0, 0.02, 1.66), vertices=48)
hat = bpy.context.object
hat.modifiers.new("b", "BEVEL").width = 0.015
bpy.ops.object.modifier_apply(modifier="b")
hat.data.materials.append(dark)
bpy.ops.object.shade_auto_smooth()
part("Hat_top", [hat, ball((0, 0.02, 1.515), (0.28, 0.27, 0.014), dark), ring((0, 0.02, 1.55), 0.158, 0.02, red, stretch=(1, 1, 1.6))])
points = [ring((0, 0.01, 1.51), 0.17, 0.026, gold, stretch=(1, 1, 1.8))]
for i in range(8):
    a = math.tau * i / 8
    x, y = math.sin(a) * 0.17, 0.01 + math.cos(a) * 0.17
    points += [tube([(x, y, 1.51), (x * 1.06, y * 1.06, 1.585), (x * 1.12, y * 1.12, 1.655)], [0.045, 0.03, 0.008], gold),
               ball((x * 1.13, y * 1.13, 1.665), 0.017, red if i % 2 else teal)]
part("Hat_crown", points + [ball((0, 0.01, 1.52), (0.155, 0.155, 0.07), red)])
hen = melt([ball((0, 0.04, 1.62), (0.15, 0.18, 0.11)), ball((0, -0.09, 1.72), (0.07, 0.07, 0.09)), ball((0, 0.2, 1.68), (0.06, 0.08, 0.09))], white, 0.01, 6, 0.5)
part("Hat_chicken", [hen, ball((0, -0.17, 1.725), (0.02, 0.035, 0.018), yellow), ball((0, -0.155, 1.69), (0.015, 0.014, 0.025), red)]
     + [ball((0, -0.1 + i * 0.03, 1.815 - abs(i) * 0.008), (0.013, 0.022, 0.028), red) for i in (-1, 0, 1)]
     + [ball((s * 0.052, -0.125, 1.745), 0.012, dark) for s in (-1, 1)] + [ball((s * 0.145, 0.05, 1.63), (0.03, 0.1, 0.06), white, (12, 0, 0)) for s in (-1, 1)])

# --- faces ---
band = melt([ball((0, -0.012, 1.375), (0.226, 0.206, 0.068))], dark, 0.008, 3, 0.6)
part("Face_mask", [band] + [ball((s * 0.08, -0.183, 1.375), (0.047, 0.035, 0.048), white) for s in (-1, 1)]
     + [ball((s * 0.074, -0.216, 1.375), (0.022, 0.01, 0.026), dark) for s in (-1, 1)]
     + [ball((s * 0.05, 0.215, 1.33), (0.022, 0.012, 0.06), dark, (0, s * 28, 0)) for s in (-1, 1)])
part("Face_shades", [ball((s * 0.085, -0.212, 1.375), (0.075, 0.02, 0.055), glass) for s in (-1, 1)]
     + [tube([(-0.03, -0.225, 1.39), (0.03, -0.225, 1.39)], [0.01, 0.01], gold)]
     + [tube([(s * 0.155, -0.2, 1.39), (s * 0.225, -0.08, 1.38), (s * 0.225, 0.03, 1.36)], [0.01, 0.01, 0.008], gold) for s in (-1, 1)])
stars = []
for s in (-1, 1):
    verts = [(s * 0.088, -0.245, 1.375), (s * 0.088, -0.215, 1.375)]
    for i in range(10):
        r = 0.085 if i % 2 == 0 else 0.04
        verts.append((s * 0.088 + math.sin(math.tau * i / 10) * r, -0.225, 1.375 + math.cos(math.tau * i / 10) * r))
    faces = [f for i in range(10) for f in ((0, 2 + i, 2 + (i + 1) % 10), (1, 2 + (i + 1) % 10, 2 + i))]
    mesh = bpy.data.meshes.new("star")
    mesh.from_pydata(verts, [], faces)
    obj = bpy.data.objects.new("star", mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(pink)
    stars += [obj, tube([(s * 0.155, -0.2, 1.39), (s * 0.225, -0.08, 1.38), (s * 0.225, 0.03, 1.36)], [0.01, 0.01, 0.008], pink)]
part("Face_stars", stars + [tube([(-0.03, -0.225, 1.39), (0.03, -0.225, 1.39)], [0.01, 0.01], pink)])
part("Face_mustache", [tube([(s * 0.005, -0.23, 1.262), (s * 0.075, -0.222, 1.25), (s * 0.14, -0.18, 1.262), (s * 0.165, -0.165, 1.3)],
                            [0.024, 0.032, 0.016, 0.006], brown) for s in (-1, 1)])

# --- backs ---
bag = melt([ball((0, 0.27, 0.82), (0.21, 0.17, 0.22)), ball((0, 0.24, 1.0), (0.1, 0.09, 0.1)), ball((0, 0.24, 1.1), (0.085, 0.075, 0.045))], sack, 0.012, 7, 0.5)
part("Back_sack", [bag, ring((0, 0.24, 1.04), 0.075, 0.017, red)] + [tube([(0.05, 0.425, 0.89), (-0.05, 0.437, 0.86), (0.05, 0.44, 0.81), (-0.05, 0.43, 0.77)], [0.012] * 4, dark),
     tube([(0, 0.415, 0.93), (0, 0.44, 0.83), (0, 0.425, 0.73)], [0.009] * 3, dark)])
verts, faces = [], []
for i in range(9):
    for j in range(13):
        u, v = j / 12 * 2 - 1, i / 8
        width = 0.17 + 0.2 * v
        verts.append((u * width, 0.13 + 0.17 * v - 0.09 * u * u + 0.022 * math.sin(u * 9) * v, 1.08 - 0.86 * v))
for i in range(8):
    for j in range(12):
        a = i * 13 + j
        faces.append((a, a + 1, a + 14, a + 13))
mesh = bpy.data.meshes.new("cape")
mesh.from_pydata(verts, [], faces)
cape = bpy.data.objects.new("cape", mesh)
bpy.context.collection.objects.link(cape)
select(cape)
mesh.materials.append(red)
solid = cape.modifiers.new("s", "SOLIDIFY")
solid.thickness = 0.014
bpy.ops.object.modifier_apply(modifier="s")
bpy.ops.object.shade_smooth()
part("Back_cape", [cape, ring((0, 0.0, 1.095), 0.12, 0.022, red), ball((0, -0.125, 1.085), (0.03, 0.014, 0.03), gold)])
bear = melt([ball((0, 0.25, 0.82), (0.12, 0.1, 0.13)), ball((0, 0.25, 1.01), (0.105, 0.09, 0.095)), ball((0.08, 0.25, 1.09), 0.036), ball((-0.08, 0.25, 1.09), 0.036),
             ball((0.12, 0.28, 0.86), 0.045), ball((-0.12, 0.28, 0.86), 0.045), ball((0.08, 0.31, 0.72), 0.052), ball((-0.08, 0.31, 0.72), 0.052)], brown, 0.01, 5, 0.5)
part("Back_teddy", [bear, ball((0, 0.335, 0.99), (0.045, 0.03, 0.036), sack), ball((0, 0.364, 1.0), 0.014, dark)] + [ball((s * 0.04, 0.334, 1.035), 0.011, dark) for s in (-1, 1)])

export(OUT)
# picture: default look only
for obj in bpy.data.objects:
    if obj.name.split("_")[0] in ("Hat", "Face", "Back") and obj.name not in ("Hat_beanie", "Face_mask", "Back_sack"):
        obj.hide_render = True
preview(PICTURE, (0, 0, 0.85), 4.4, 30, 0.3)
