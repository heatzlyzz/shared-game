@tool
extends "res://world/lib/joke.gd"
## The patient is stuffed, and so is the waiting list. 1.4 high.


func _build() -> void:
	for x: float in [-0.58, 0.58]:
		for z: float in [-0.32, 0.32]:
			kit.rod("paint", Vector3(x, 0.05, z), Vector3(x, 0.78 if x < 0 else 0.6, z), 0.02, Color("e6ece8"), 10)
			kit.ball("gloss", 0.035, Vector3(x, 0.035, z), IRON, Vector3(1, 1, 0.6), 10)
		for k in 4:
			kit.rod("paint", Vector3(x, 0.36, -0.24 + k * 0.16), Vector3(x, 0.74 if x < 0 else 0.56, -0.24 + k * 0.16), 0.01, Color("e6ece8"), 6)
		kit.rod("paint", Vector3(x, 0.78 if x < 0 else 0.6, -0.32), Vector3(x, 0.78 if x < 0 else 0.6, 0.32), 0.022, Color("e6ece8"), 10)
	kit.box("fabric", Vector3(1.12, 0.13, 0.62), Vector3(0, 0.4, 0), Color("f2efe4"), 0.04)
	kit.pillow(Vector2(0.34, 0.5), 0.15, Vector3(-0.42, 0.53, 0), Color("dfeef2"), Vector3(-70, 90, 0))
	kit.box("fabric", Vector3(0.66, 0.15, 0.66), Vector3(0.22, 0.44, 0), Color("7fb8c4"), 0.05)
	kit.box("fabric", Vector3(0.1, 0.16, 0.67), Vector3(-0.1, 0.445, 0), Color("f2efe4"), 0.04)
	for i in 3:
		kit.box("fabric", Vector3(0.04, 0.153, 0.665), Vector3(0.12 + i * 0.16, 0.442, 0), Color("a9d6dc"), 0.04)
	var fur := Color("b8803f")
	group(Vector3(-0.28, 0.6, 0), Vector3(0, 90, 0), 1.0, func():
		kit.box("fabric", Vector3(0.26, 0.2, 0.26), Vector3(0, -0.03, 0.12), fur, 0.09)
		kit.box("fabric", Vector3(0.31, 0.27, 0.26), Vector3(0, 0.17, 0), fur, 0.115)
		kit.box("fabric", Vector3(0.14, 0.1, 0.1), Vector3(0, 0.13, 0.13), Color("e6c48a"), 0.045)
		kit.box("gloss", Vector3(0.05, 0.035, 0.03), Vector3(0, 0.165, 0.18), IRON, 0.013)
		for x: float in [-1.0, 1.0]:
			kit.box("fabric", Vector3(0.11, 0.11, 0.07), Vector3(x * 0.135, 0.3, 0), fur, 0.034)
			kit.box("fabric", Vector3(0.06, 0.06, 0.03), Vector3(x * 0.135, 0.3, 0.028), Color("e6c48a"), 0.014)
			kit.box("fabric", Vector3(0.1, 0.09, 0.26), Vector3(x * 0.17, -0.02, 0.18), fur, 0.043, Vector3(0, x * -16.0, 0))
		eyes(Vector3(0, 0.21, 0.125), 0.062, 0.026)
		# bandage and thermometer
		kit.box("fabric", Vector3(0.325, 0.06, 0.275), Vector3(0, 0.275, 0), Color("f6f2e8"), 0.024, Vector3(0, 0, 13))
		kit.box("paint", Vector3(0.05, 0.016, 0.01), Vector3(0.07, 0.29, 0.139), RED, 0.0, Vector3(0, 0, 13))
		kit.box("paint", Vector3(0.016, 0.05, 0.01), Vector3(0.07, 0.29, 0.1395), RED, 0.0, Vector3(0, 0, 13))
		kit.rod("gloss", Vector3(0.03, 0.105, 0.17), Vector3(0.12, 0.13, 0.3), 0.011, Color("f2f6f6"), 8)
		kit.ball("gloss", 0.017, Vector3(0.125, 0.131, 0.306), RED, Vector3.ONE, 8))
	# drip with stuffing
	kit.rod("metal", Vector3(-0.5, 0, -0.42), Vector3(-0.5, 1.32, -0.42), 0.012, Color("a9afb4"), 8)
	kit.box("metal", Vector3(0.3, 0.025, 0.2), Vector3(-0.5, 0.014, -0.42), Color("a9afb4"), 0.01)
	kit.rod("metal", Vector3(-0.5, 1.32, -0.42), Vector3(-0.36, 1.34, -0.42), 0.01, Color("a9afb4"), 8)
	kit.pillow(Vector2(0.17, 0.26), 0.1, Vector3(-0.36, 1.19, -0.42), Color("f6f2e8"))
	words("FLUFF", Vector3(-0.36, 1.19, -0.366), 0.036, RED)
	kit.rod("gloss", Vector3(-0.36, 1.07, -0.42), Vector3(-0.3, 0.62, -0.17), 0.007, Color("cfe2e6"), 6)
	sign_board("GET WELL SEW-N", Vector3(0.61, 0.45, 0.0), Vector2(0.5, 0.13), 0.062, Vector3(0, 90, 0))
