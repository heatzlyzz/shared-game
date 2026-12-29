@tool
extends "res://world/lib/piece.gd"
## Little wooden stool, 0.44 x 0.36. Top at y = 0.48.


func _build() -> void:
	for i in 3:
		kit.box("wood", Vector3(0.44, 0.035, 0.1185), Vector3(0, 0.4625, (i - 1) * 0.1205), [OAK, OAK.lightened(0.07), OAK.darkened(0.05)][i], 0.009)
	for x: float in [-0.16, 0.16]:
		kit.box("wood", Vector3(0.036, 0.03, 0.3), Vector3(x, 0.434, 0), OAK.darkened(0.15), 0.006)
		for z: float in [-0.12, 0.0, 0.12]:
			kit.cylinder("wood", 0.009, 0.009, 0.0022, Vector3(x, 0.478, z), DARK_WOOD, 10)
	for x: float in [-0.16, 0.16]:
		for z: float in [-0.12, 0.12]:
			kit.rod("wood", Vector3(x * 1.15, 0, z * 1.2), Vector3(x, 0.45, z), 0.014, OAK, 10, 0.02)
		kit.rod("wood", Vector3(x * 1.09, 0.18, -0.13), Vector3(x * 1.09, 0.18, 0.13), 0.009, OAK)
	kit.rod("wood", Vector3(-0.17, 0.18, 0), Vector3(0.17, 0.18, 0), 0.009, OAK)
