"""Faces for the on-screen display: Grandpa, Grandma and Biscuit in each mood, on a see-through background.

Give an output like grandpa_angry.glb or biscuit_nap.glb; the .png file is saved next to it.
"""
import os
import runpy
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
OUT, PICTURE = sys.argv[sys.argv.index("--") + 1:][:2]
who, mood = os.path.splitext(os.path.basename(OUT))[0].split("_")
sys.argv = [sys.argv[0], "--", PICTURE + ".tmp.glb", PICTURE]
runpy.run_path(os.path.join(HERE, {"grandpa": "homeowner.py", "grandma": "homeowner.py", "biscuit": "dog.py"}[who]), {"MOOD": mood, "WHO": who})
from clay import *

target, distance, side, height = {"grandpa": ((0.02, 0, 1.49), 1.75, 0.42, 0.03), "grandma": ((0.02, 0, 1.49), 1.75, 0.42, 0.03), "biscuit": ((0, -0.3, 0.45), 0.9, 0.24, 0.08)}[who]
preview(OUT.replace(".glb", ".png"), target, 1.0)
scene = bpy.context.scene
scene.camera.location = (target[0] + side, target[1] - distance, target[2] + height)
scene.render.film_transparent = True
scene.render.resolution_x = scene.render.resolution_y = 256
scene.render.image_settings.color_mode = "RGBA"
bpy.ops.render.render(write_still=True)
print("SAVED", who, mood)
