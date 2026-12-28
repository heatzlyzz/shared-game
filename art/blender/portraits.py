"""Faces for the on-screen display: Grandpa and Biscuit in each mood, on a see-through background.

Give a .glb path named grandpa.glb or biscuit.glb as output; the .png files are saved next to it.
"""
import os
import runpy
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
who = os.path.splitext(os.path.basename(OUT))[0]
folder = os.path.dirname(OUT)
source = {"grandpa": "homeowner.py", "biscuit": "dog.py"}[who]
sys.argv = [sys.argv[0], "--", PICTURE + ".tmp.glb", PICTURE]
runpy.run_path(os.path.join(HERE, source))
from clay import *

scene = bpy.context.scene
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 256
scene.render.image_settings.color_mode = "RGBA"
cam, aim = scene.camera, bpy.data.objects["aim"]


def look(target, distance, side, height):
    aim.location = target
    cam.location = (target[0] + side, target[1] - distance, target[2] + height)


def shoot(mood, extras):
    scene.render.filepath = os.path.join(folder, f"{who}_{mood}.png")
    bpy.ops.render.render(write_still=True)
    for obj in extras:
        bpy.data.objects.remove(obj)


both = (-1, 1)
dark = material("Dark", (0.06, 0.05, 0.06))
white = material("Eye white", (1, 1, 1), 0.2)
if who == "grandpa":
    look((0.02, 0, 1.47), 1.5, 0.38, 0.03)
    skin = material("Skin", (0.96, 0.75, 0.62))
    brow = material("Moustache", (0.78, 0.75, 0.72))
    shut = [ball((s * 0.072, -0.152, 1.442), (0.053, 0.048, 0.054), skin) for s in both]
    shut += [tube([(s * 0.03, -0.197, 1.43), (s * 0.072, -0.206, 1.418), (s * 0.112, -0.188, 1.43)], [0.006, 0.007, 0.006], dark) for s in both]
    shoot("asleep", shut)
    wide = [ball((s * 0.074, -0.158, 1.452), (0.056, 0.05, 0.062), white) for s in both] + [ball((s * 0.068, -0.207, 1.45), 0.017, dark) for s in both]
    shoot("awake", wide)
    angry = [ball((s * 0.074, -0.158, 1.448), (0.055, 0.05, 0.055), white) for s in both] + [ball((s * 0.06, -0.203, 1.44), 0.021, dark) for s in both]
    angry += [tube([(s * 0.018, -0.215, 1.468), (s * 0.08, -0.218, 1.498), (s * 0.135, -0.175, 1.525)], [0.017, 0.02, 0.01], brow) for s in both]
    shoot("angry", angry)
else:
    look((0, -0.3, 0.465), 0.92, 0.26, 0.08)
    fur = material("Fur", (0.82, 0.52, 0.26))
    brown = material("Ears", (0.5, 0.29, 0.14))
    shoot("calm", [])
    lids = [ball((s * 0.055, -0.352, 0.505), (0.031, 0.027, 0.034), fur) for s in both]
    lids += [tube([(s * 0.035, -0.374, 0.503), (s * 0.057, -0.381, 0.494), (s * 0.077, -0.369, 0.503)], [0.004, 0.005, 0.004], dark) for s in both]
    shoot("nap", lids)
    mad = [tube([(s * 0.018, -0.39, 0.522), (s * 0.05, -0.386, 0.54), (s * 0.085, -0.36, 0.56)], [0.01, 0.012, 0.007], brown) for s in both]
    mad += [ball((s * 0.022, -0.452, 0.418), (0.008, 0.007, 0.016), white) for s in both]
    shoot("growl", mad)
    joy = [ball((s * 0.055, -0.352, 0.505), (0.031, 0.027, 0.034), fur) for s in both]
    joy += [tube([(s * 0.033, -0.376, 0.497), (s * 0.057, -0.384, 0.515), (s * 0.079, -0.37, 0.497)], [0.005, 0.006, 0.005], dark) for s in both]
    joy.append(ball((0, -0.44, 0.365), (0.027, 0.02, 0.045), material("Tongue", (1, 0.46, 0.52))))
    shoot("happy", joy)
print("SAVED portraits of", who)
