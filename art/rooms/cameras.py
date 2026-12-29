"""Puts the photo cameras that house_check.gd found into the two houses that houses.py does not make.
python art/rooms/cameras.py"""
import json
import math
import re


JOKES = json.load(open("art/rooms/jokes.json"))


def jokes(text, pieces):
    """Funny things for the empty floors: [piece, x, z, yaw]. What an earlier run put there goes first."""
    text = re.sub(r'\[ext_resource [^\n]*id="joke_\w+"\]\n', "", text)
    text = re.sub(r'\n\[node name="\w+" parent="Furniture" instance=ExtResource\("joke_\w+"\)\]\ntransform = [^\n]*\n', "", text)
    lines = "".join('[ext_resource type="PackedScene" path="res://world/furniture/%s.tscn" id="joke_%s"]\n' % (p[0], p[0]) for p in pieces)
    text = re.sub(r"(?=\[ext_resource )", lambda m: lines, text, count=1)
    for name, x, z, yaw in pieces:
        c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
        text = text.rstrip("\n") + '\n\n[node name="%s" parent="Furniture" instance=ExtResource("joke_%s")]\ntransform = Transform3D(%.6g, 0, %.6g, 0, 1, 0, %.6g, 0, %.6g, %g, 0, %g)\n' % (name.title().replace("_", ""), name, c, s, -s, c, x, z)
    return text


def place(house, folder):
    for room, found in json.load(open("art/rooms/cameras.json")).get(house, {}).items():
        path = folder + re.sub(r"(?<!^)([A-Z])", r"_\1", room).lower() + ".tscn"
        text = open(path, encoding="utf-8").read()
        for name, at in (("PhotoCamera", found["camera"]), ("PhotoTarget", found["target"])):
            text, count = re.subn(r'(\[node name="%s"[^\n]*\n)transform = [^\n]*' % name, lambda m: m[1] + "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %s)" % ", ".join("%g" % v for v in at), text)
            assert count == 1, (path, name)
        # places the camera cannot see are no good
        spots = re.findall(r'\[node name="(\w+)"[^\n]*parent="Spots"', text)
        for name in found["hidden"]:
            if name in spots and len(spots) > (4 if room == "LivingRoom" else 3):
                spots.remove(name)
                text = re.sub(r'\[node name="%s"[^\n]*parent="Spots".*?(?=\n\[|\Z)\n?' % name, "", text, flags=re.S)
        text = jokes(text, JOKES.get(house, {}).get(room, []))
        open(path, "w", newline="\n", encoding="utf-8").write(text)


if __name__ == "__main__":
    place("cottage", "world/house/rooms/")
    place("chalet", "world/house/mountain/")
