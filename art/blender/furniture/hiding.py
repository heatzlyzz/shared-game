"""What is around you while you hide: inside a wardrobe, under a bed, under a desk.
The eye is at (0, 0, eye height) and looks to -Y. Only the one who hides sees this."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import furn
from furn import *

PALETTE.update({"shade": ((0.30, 0.18, 0.11), 0.7), "shade_light": ((0.42, 0.26, 0.16), 0.7), "dust": ((0.52, 0.49, 0.47), 1.0), "gum": ((0.95, 0.45, 0.62), 0.5), "mint_gum": ((0.45, 0.85, 0.66), 0.5)})


def cloth(x0, x1, z0, z1, y, mats, waves=3, deep=0.035, bands=1, lean=0.0):
    """Something hanging, with soft folds. Several mats make stripes across."""
    out, n = [], 26
    for b in range(bands):
        a0, a1 = z1 + (z0 - z1) * b / bands, z1 + (z0 - z1) * (b + 1) / bands
        grid = []
        for j in range(5):
            z = a0 + (a1 - a0) * j / 4
            t = (z1 - z) / (z1 - z0)
            grid += [Vector((x0 + (x1 - x0) * i / n + lean * t + 0.02 * t * math.sin(i), y + deep * (0.4 + 0.6 * t) * math.sin(i / n * math.tau * waves + b * 0.12), z)) for i in range(n + 1)]
        w = n + 1
        faces = [(j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i) for j in range(4) for i in range(n)]
        out += [mesh(grid, faces, mats[b % len(mats)], fix=False), mesh([p + Vector((0, 0.004, 0)) for p in grid], [tuple(reversed(f)) for f in faces], mats[b % len(mats)], fix=False)]
    return out


def hanger(x, y, z, turn):
    return [rope(curve([(x, y, z + 0.0), (x, y, z + 0.05), (x + 0.02, y, z + 0.085), (x, y, z + 0.11), (x - 0.022, y, z + 0.09)], 4), 0.004, "steel", 6),
            rope([Vector((x - 0.17, y - turn, z - 0.06)), Vector((x, y, z)), Vector((x + 0.17, y + turn, z - 0.06))], 0.011, "wood_light", 8)]


def wardrobe():
    """Doors left ajar, with coats on both sides. The eye is 1.3 up."""
    p = []
    for s in (-1, 1):
        a, b = sorted((s * 0.215, s * 0.86))
        y = -0.40
        p += [box(a, a + 0.07, y - 0.025, y + 0.012, 0.1, 2.05, "shade", 0.008), box(b - 0.07, b, y - 0.025, y + 0.012, 0.1, 2.05, "shade", 0.008)]
        p += [box(a, b, y - 0.024, y + 0.01, z, z + 0.08, "shade", 0.008) for z in (0.1, 0.92, 1.0, 1.97)]
        # Slats to peek through
        for i in range(17):
            z = 1.115 + i * 0.052
            p.append(box(a + 0.065, b - 0.065, y - 0.028, y + 0.02, z, z + 0.011, "shade_light" if i % 3 else "shade", 0.003, rot=(38, 0, 0)))
        for i in range(14):
            z = 0.21 + i * 0.052
            p.append(box(a + 0.065, b - 0.065, y - 0.028, y + 0.02, z, z + 0.011, "shade_light" if i % 3 else "shade", 0.003, rot=(38, 0, 0)))
        near = a if s > 0 else b
        p += [ball((near + s * 0.035, y + 0.022, 1.0), (0.012, 0.012, 0.012), "brass"), cyl((near + s * 0.035, y + 0.012, 1.06), 0.009, 0.05, "brass", 0.002, 12)]
    p += [box(-0.9, 0.9, -0.44, 0.1, 2.0, 2.08, "shade", 0.01), box(-0.9, 0.9, -0.44, 0.1, 0.0, 0.1, "shade", 0.01), rope([(-0.9, -0.2, 1.78), (0.9, -0.2, 1.78)], 0.014, "brass", 10)]
    p += hanger(-0.36, -0.2, 1.66, 0.03) + cloth(-0.56, -0.235, 0.62, 1.62, -0.22, ["red", "cream"], 2, 0.03, 9, 0.03) + [rope(curve([(-0.27, -0.22, 1.58), (-0.215, -0.235, 1.42), (-0.205, -0.24, 1.2), (-0.215, -0.235, 1.02)], 5), [0.03] * 0 or 0.035, "red", 14), ball((-0.216, -0.235, 1.0), (0.038, 0.038, 0.03), "cream")]
    p += hanger(0.42, -0.29, 1.66, -0.03) + cloth(0.25, 0.6, 0.45, 1.6, -0.29, ["mustard"], 3, 0.03, 1, -0.02) + [ball((0.262, -0.312, z), (0.014, 0.006, 0.014), "wood_dark") for z in (0.85, 1.05, 1.25, 1.45)]
    p += hanger(-0.62, -0.12, 1.66, 0.0) + cloth(-0.86, -0.5, 0.5, 1.6, -0.12, ["teal"], 3, 0.03) + cloth(0.55, 0.88, 0.5, 1.6, -0.12, ["sky"], 3, 0.03)
    # A tie, and a lavender bag against moths
    p += [mesh([(0.235, -0.27, 1.7), (0.262, -0.27, 1.7), (0.274, -0.272, 1.3), (0.2485, -0.272, 1.25), (0.223, -0.272, 1.3)], [(0, 1, 2, 3, 4)], "teal_dark"), mesh([(0.262, -0.268, 1.7), (0.235, -0.268, 1.7), (0.223, -0.27, 1.3), (0.2485, -0.27, 1.25), (0.274, -0.27, 1.3)], [(0, 1, 2, 3, 4)], "teal_dark")]
    p += [rope([(-0.1, -0.2, 1.775), (-0.1, -0.2, 1.67)], 0.003, "cream", 5), ball((-0.1, -0.2, 1.64), (0.026, 0.02, 0.034), "pink"), ball((-0.1, -0.2, 1.675), (0.012, 0.012, 0.008), "cream")]
    return p


def bed():
    """Under the mattress: slats, the edge of the quilt and what rolled in here. The eye is 0.24 up."""
    p = [box(-1.6, 1.6, -0.30, -0.25, 0.335, 0.47, "shade", 0.012), box(-1.6, 1.6, -0.24, 0.3, 0.43, 0.47, "white", 0.01)]
    p += [box(x - 0.045, x + 0.045, -0.26, 0.3, 0.375, 0.392, "shade_light", 0.005) for x in [-1.35 + i * 0.27 for i in range(11)]]
    # Springs between the slats
    for x in (-0.675, -0.405, -0.135, 0.135, 0.405, 0.675):
        p.append(rope([Vector((x + math.cos(i * 0.9) * 0.022, -0.17 + math.sin(i * 0.9) * 0.022, 0.432 - i * 0.0014)) for i in range(28)], 0.0028, "steel", 5))
    # The quilt hangs down in front, uneven, with a corner turned up
    colors = ["teal", "mustard", "cream", "red", "teal_light", "sky"]
    for i in range(16):
        a, b = -1.44 + i * 0.18, -1.26 + i * 0.18

        def low(x):
            return 0.305 + 0.012 * math.sin(x * 9) - 0.05 * min(1, abs(x) / 1.1) ** 2 + 0.03 * math.exp(-((x - 0.24) / 0.12) ** 2)
        row = [a + (b - a) * k / 6 for k in range(7)]
        y = [-0.335 - 0.012 * math.sin(x * 16) for x in row]
        grid = [Vector((x, yy, 0.5)) for x, yy in zip(row, y)] + [Vector((x, yy - 0.01, low(x))) for x, yy in zip(row, y)]
        faces = [(k, k + 1, k + 8, k + 7) for k in range(6)]
        p += [mesh(grid, faces, colors[(i * 5) % 6], fix=False), mesh([g + Vector((0, 0.004, 0)) for g in grid], [tuple(reversed(f)) for f in faces], colors[(i * 5) % 6], fix=False), rope(grid[7:], 0.007, "cream", 6)]
        p += [rope([(x, yy + 0.007, low(x) + 0.025), (x + 0.012, yy + 0.007, low(x) + 0.026)], 0.0018, "white", 4) for x, yy in zip(row[::1], y[::1])]
    # One leg of the bed
    p += [box(0.62, 0.71, -0.33, -0.24, 0.0, 0.42, "shade", 0.014, 2), cyl((0.665, -0.285, 0.0), 0.055, 0.02, "shade_light", 0.005, 16)]
    # Dust bunnies with ears, a sock, a marble and one slipper
    rng = random.Random(4)
    for x, y, r in ((-0.42, -0.36, 0.034), (-0.34, -0.42, 0.02), (0.36, -0.44, 0.026)):
        p += [ball((x + rng.uniform(-r, r) * 0.5, y + rng.uniform(-r, r) * 0.5, r * 0.75 + rng.uniform(0, r * 0.4)), (r * rng.uniform(0.6, 0.9), r * 0.7, r * rng.uniform(0.5, 0.8)), "dust", detail=8) for _ in range(5)]
        p += [ball((x + s * r * 0.35, y, r * 2.0), (r * 0.17, r * 0.14, r * 0.5), "dust", (0, s * 14, 0), detail=8) for s in (-1, 1)] + [ball((x + s * r * 0.3, y + r * 0.86, r * 1.05), (r * 0.12, r * 0.08, r * 0.16), "black", detail=8) for s in (-1, 1)]
    p += [rope(curve([(-0.62, -0.50, 0.022), (-0.54, -0.47, 0.024), (-0.50, -0.42, 0.022), (-0.55, -0.37, 0.02)], 5), 0.021, "mustard", 10), ball((-0.55, -0.37, 0.02), (0.024, 0.024, 0.02), "red")]
    p += [ball((0.2, -0.40, 0.013), 0.013, "teal_light"), box(0.40, 0.52, -0.60, -0.36, 0.004, 0.022, "red_dark", 0.009, 2), box(0.40, 0.52, -0.60, -0.47, 0.02, 0.066, "red", 0.028, 3), ball((0.46, -0.605, 0.065), (0.017, 0.015, 0.015), "cream")]
    return p


def desk():
    """Between the drawers, under the top. The eye is 0.42 up."""
    p = [box(-0.95, 0.95, -0.42, 0.3, 0.70, 0.745, "shade", 0.01), box(-0.95, 0.95, -0.43, -0.39, 0.63, 0.75, "shade_light", 0.012)]
    for s in (-1, 1):
        a, b = sorted((s * 0.35, s * 0.9))
        p += [box(a, b, -0.40, 0.3, 0.05, 0.71, "shade", 0.012)]
        near = s * 0.35
        p += [box(*sorted((near - s * 0.012, near + s * 0.01)), -0.36, 0.25, z, z + 0.012, "shade_light", 0.003) for z in (0.24, 0.44)]
        p += [box(a + 0.02, b - 0.02, -0.425, -0.395, z, z + 0.18, "shade_light", 0.008, 2) for z in (0.08, 0.28, 0.48)] + [knob((a + b) / 2, -0.43, z + 0.09) for z in (0.08, 0.28, 0.48)]
    # Generations of chewing gum
    for x, y, c in ((-0.26, -0.408, "gum"), (-0.2, -0.412, "mint_gum"), (0.1, -0.41, "gum"), (0.29, -0.408, "mint_gum"), (0.23, -0.412, "gum")):
        p += [ball((x, y, 0.628), (0.018, 0.015, 0.013), c), ball((x + 0.012, y + 0.006, 0.622), (0.011, 0.012, 0.009), c)]
    # The cable of the lamp, a secret note, a paper ball and a wheel of the chair
    p += [rope(curve([(0.3, -0.36, 0.70), (0.3, -0.37, 0.56), (0.25, -0.38, 0.50), (0.29, -0.39, 0.42), (0.32, -0.38, 0.2), (0.3, -0.42, 0.01), (0.16, -0.52, 0.008)], 7), 0.0055, "black", 8)]
    p += [box(-0.342, -0.336, -0.385, -0.29, 0.46, 0.56, "mustard", 0.002), box(-0.337, -0.334, -0.375, -0.30, 0.53, 0.536, "red", 0.0005), box(-0.337, -0.334, -0.375, -0.32, 0.505, 0.511, "red", 0.0005)]
    rng = random.Random(2)
    p += [ball((-0.24, -0.47, 0.034), (0.036, 0.033, 0.033), "cream", detail=6), ball((-0.13, -0.56, 0.022), (0.024, 0.022, 0.021), "cream", detail=6), rope([(0.05, -0.5, 0.008), (0.19, -0.54, 0.008)], 0.006, "mustard", 6), ball((0.045, -0.499, 0.008), (0.012, 0.007, 0.007), "pink")]
    p += [rope([(-0.24 + math.cos(a) * 0.036, -0.47 + math.sin(a) * 0.02, 0.034 + math.sin(a * 2) * 0.02) for a in [i * 0.7 for i in range(9)]], 0.0015, "dust", 4)]
    return p


out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
name = os.path.splitext(os.path.basename(out))[0]
reset()
whole = merge({"hide_wardrobe": wardrobe, "hide_bed": bed, "hide_desk": desk}[name](), "Around")
clay.export(out)
scene = bpy.context.scene
eye = {"hide_wardrobe": 1.3, "hide_bed": 0.24, "hide_desk": 0.42}[name]
furn._shoot(bounds([whole]), picture, 0)
scene.camera.location, scene.camera.rotation_euler, scene.camera.data.angle = (0, 0, eye), (math.radians(90), 0, math.pi), math.radians(95)
scene.camera.data.clip_start = 0.03
scene.render.resolution_x, scene.render.resolution_y = 960, 540
bpy.ops.render.render(write_still=True)
