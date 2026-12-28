class_name ItemKinds
extends RefCounted
## Every kind of stolen item. "size" is the box it collides with, and it fits the model closely.
## The models themselves are built in shared/items/item_models.gd, one function per kind.

const ALL := {
	"lamp": {"name": "lamp", "mass": 1.2, "size": Vector3(0.27, 0.45, 0.27)},
	"vase": {"name": "vase", "mass": 1.0, "size": Vector3(0.23, 0.42, 0.23)},
	"clock": {"name": "alarm clock", "mass": 0.8, "size": Vector3(0.28, 0.37, 0.16)},
	"globe": {"name": "globe", "mass": 1.0, "size": Vector3(0.28, 0.4, 0.27)},
	"teddy": {"name": "teddy bear", "mass": 0.4, "size": Vector3(0.32, 0.4, 0.27)},
	"trophy": {"name": "trophy", "mass": 1.6, "size": Vector3(0.32, 0.42, 0.18)},
	"radio": {"name": "radio", "mass": 1.4, "size": Vector3(0.37, 0.31, 0.17)},
	"plant": {"name": "cactus", "mass": 1.1, "size": Vector3(0.32, 0.45, 0.2)},
	"duck": {"name": "rubber duck", "mass": 0.3, "size": Vector3(0.23, 0.3, 0.275)},
	"gnome": {"name": "garden gnome", "mass": 1.3, "size": Vector3(0.24, 0.455, 0.22)},
	"gumball": {"name": "gumball machine", "mass": 1.8, "size": Vector3(0.25, 0.45, 0.26)},
	"flamingo": {"name": "lawn flamingo", "mass": 0.6, "size": Vector3(0.36, 0.455, 0.22)},
	"toilet": {"name": "royal toilet", "mass": 2.0, "size": Vector3(0.24, 0.42, 0.275)},
	"fishbowl": {"name": "goldfish", "mass": 1.5, "size": Vector3(0.28, 0.28, 0.275)},
}
