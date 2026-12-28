"""Colours, materials and furniture of the seven houses (see house_kit.Room.furnish for the short words)."""
PAPERS = {"plain": ("99754a", "b5915e", "cca35c", 0)}
BASE = {"paper": "plain", "floor": "floor_oak", "trim": "e6dcc6", "curtain": "8c3b32", "rug": [("1f2b45", "78211f", "b85c33")]}
LOOKS = {h: {k: BASE for k in "living hall study kitchen dining bedroom bathroom sewing guest garden lamp boat ball work pantry sauna fish map star".split()} for h in "townhouse manor lighthouse mansion toyworks igloo observatory".split()}
TEXT = {}
