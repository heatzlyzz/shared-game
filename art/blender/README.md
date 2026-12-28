# Our Blender models

Each script builds one model from scratch and saves it as a .glb the game loads. To rebuild one:

    blender --background --factory-startup --python art/blender/dog.py -- gameplay/models/dog.glb preview.png
