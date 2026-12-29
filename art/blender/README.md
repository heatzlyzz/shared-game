# Our Blender models

Each script builds one model from scratch and saves it as a .glb the game loads. To rebuild one:

    blender --background --factory-startup --python art/blender/dog.py -- gameplay/models/dog.glb preview.png

street.py builds one piece for each output name (daisies.glb, chalet.glb, ...). The pieces are in street_props.py, snow_town.py, street_shops.py (the high street), street_alps.py (the high street of Mitten Peak) street_gaps.py (between the houses), street_corner.py (sleeping cars, kiosk, bus and toys close to the players) and street_harbor.py (Soggy Bottom). gather() in street_kit.py paints the colors of a detailed piece into its corners, so that it needs few materials.
homeowner.py builds grandpa, or grandma when the output name starts with "grandma". The rooms of the mountain houses come from art/rooms/mountain_house.py.
