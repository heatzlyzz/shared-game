class_name ItemKinds
extends RefCounted
## Every kind of stolen item. "size" is the box it collides with, and it fits the model closely.
## The models are made in Blender: art/blender/items/<kind>.py makes shared/items/<kind>.glb.

const ALL := {
	"lamp": {"name": "lamp", "mass": 1.2, "size": Vector3(0.27, 0.45, 0.27)},
	"vase": {"name": "mended vase", "mass": 1.0, "size": Vector3(0.23, 0.42, 0.23)},
	"clock": {"name": "mantel clock", "mass": 1.5, "size": Vector3(0.37, 0.257, 0.125)},
	"globe": {"name": "globe", "mass": 1.0, "size": Vector3(0.27, 0.388, 0.25)},
	"teddy": {"name": "teddy bear", "mass": 0.4, "size": Vector3(0.28, 0.38, 0.23)},
	"trophy": {"name": "trophy", "mass": 1.6, "size": Vector3(0.315, 0.455, 0.18)},
	"radio": {"name": "radio", "mass": 1.4, "size": Vector3(0.362, 0.31, 0.145)},
	"plant": {"name": "cactus", "mass": 1.1, "size": Vector3(0.28, 0.43, 0.19)},
	"duck": {"name": "decoy duck", "mass": 0.7, "size": Vector3(0.355, 0.248, 0.15)},
	"gnome": {"name": "garden gnome", "mass": 1.7, "size": Vector3(0.214, 0.452, 0.2)},
	"gumball": {"name": "gumball machine", "mass": 1.8, "size": Vector3(0.226, 0.43, 0.236)},
	"flamingo": {"name": "lawn flamingo", "mass": 0.8, "size": Vector3(0.328, 0.455, 0.212)},
	"toilet": {"name": "plumbing trophy", "mass": 1.9, "size": Vector3(0.212, 0.414, 0.262)},
	"fishbowl": {"name": "goldfish", "mass": 1.5, "size": Vector3(0.268, 0.257, 0.268)},
	"goose": {"name": "goose lamp", "mass": 1.2, "size": Vector3(0.285, 0.428, 0.2)},
	"snowglobe": {"name": "snow globe", "mass": 1.6, "size": Vector3(0.262, 0.311, 0.262)},
	"cuckoo": {"name": "cuckoo clock", "mass": 1.5, "size": Vector3(0.236, 0.414, 0.17)},
	"gherkin": {"name": "prize pickle", "mass": 1.7, "size": Vector3(0.224, 0.345, 0.224)},
	"phone": {"name": "telephone", "mass": 1.6, "size": Vector3(0.27, 0.2, 0.195)},
	"couch": {"name": "pink couch", "mass": 40.0, "size": Vector3(1.48, 0.76, 0.62), "is_big": true},
	"piano": {"name": "little piano", "mass": 60.0, "size": Vector3(1.2, 1.06, 0.5), "is_big": true},
	"fish": {"name": "singing fish", "mass": 1.1, "size": Vector3(0.352, 0.232, 0.122)},
}


## What fits into one pair of hands.
static func small() -> Array:
	return ALL.keys().filter(func(kind): return not ALL[kind].has("is_big"))


## What takes two.
static func big() -> Array:
	return ALL.keys().filter(func(kind): return ALL[kind].has("is_big"))
