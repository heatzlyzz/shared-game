"""Puts the photo cameras that house_check.gd found into the two houses that houses.py does not make.
python art/rooms/cameras.py"""
import json
import re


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
        open(path, "w", newline="\n", encoding="utf-8").write(text)


if __name__ == "__main__":
    place("cottage", "world/house/rooms/")
    place("chalet", "world/house/mountain/")
