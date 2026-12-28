@tool
extends "res://world/lib/piece.gd"
## Little wooden stool, 0.44 x 0.36. Top at y = 0.48.


func _build() -> void:
	kit.box("wood", Vector3(0.44, 0.035, 0.36), Vector3(0, 0.4625, 0), OAK, 0.014)
	for x: float in [-0.16, 0.16]:
		for z: float in [-0.12, 0.12]:
			kit.rod("wood", Vector3(x * 1.15, 0, z * 1.2), Vector3(x, 0.45, z), 0.014, OAK, 10, 0.02)
		kit.rod("wood", Vector3(x * 1.09, 0.18, -0.13), Vector3(x * 1.09, 0.18, 0.13), 0.009, OAK)
	kit.rod("wood", Vector3(-0.17, 0.18, 0), Vector3(0.17, 0.18, 0), 0.009, OAK)
