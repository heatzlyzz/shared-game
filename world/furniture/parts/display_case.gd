@tool
extends "res://world/lib/piece.gd"
## A golden egg under glass on a pillar. Please do not touch.


func _build() -> void:
	kit.box("wood", Vector3(0.52, 0.86, 0.52), Vector3(0, 0.45, 0), DARK_WOOD, 0.014)
	kit.box("wood", Vector3(0.6, 0.08, 0.6), Vector3(0, 0.04, 0), WALNUT, 0.016)
	kit.box("wood", Vector3(0.6, 0.06, 0.6), Vector3(0, 0.89, 0), WALNUT, 0.016)
	kit.box("metal", Vector3(0.22, 0.09, 0.012), Vector3(0, 0.62, 0.262), BRASS, 0.004)
	kit.pillow(Vector2(0.34, 0.34), 0.1, Vector3(0, 0.95, 0), Color("8a2f4f"), Vector3(-90, 0, 0))
	kit.ball("metal", 0.09, Vector3(0, 1.08, 0), Color("f0c04a"), Vector3(0.9, 1.2, 0.9), 24)
	kit.box("glass", Vector3(0.5, 0.46, 0.5), Vector3(0, 1.15, 0), Color(0.85, 0.95, 1.0), 0.0)
	for x: float in [-0.25, 0.25]:
		for z: float in [-0.25, 0.25]:
			kit.rod("metal", Vector3(x, 0.92, z), Vector3(x, 1.38, z), 0.009, BRASS, 8)
	for s: float in [-0.25, 0.25]:
		kit.rod("metal", Vector3(-0.25, 1.38, s), Vector3(0.25, 1.38, s), 0.009, BRASS, 8)
		kit.rod("metal", Vector3(s, 1.38, -0.25), Vector3(s, 1.38, 0.25), 0.009, BRASS, 8)
