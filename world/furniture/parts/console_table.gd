@tool
extends "res://world/lib/piece.gd"
## Slim hall table, 1.4 x 0.36, with baskets below. Top at y = 0.82.


func _build() -> void:
	kit.box("wood", Vector3(1.4, 0.035, 0.36), Vector3(0, 0.8025, 0), WALNUT, 0.012)
	kit.box("wood", Vector3(1.28, 0.13, 0.28), Vector3(0, 0.72, 0), WALNUT, 0.008)
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.56, 0.1, 0.016), Vector3(0.3 * side, 0.72, 0.142), OAK, 0.006)
		kit.ball("metal", 0.014, Vector3(0.3 * side, 0.72, 0.158), BRASS)
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.12, 0.12]:
			kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.016, 0), Vector2(0.024, 0.06), Vector2(0.016, 0.1), Vector2(0.026, 0.4), Vector2(0.03, 0.66)]), Vector3(x, 0, z), WALNUT, 14)
	kit.box("wood", Vector3(1.22, 0.025, 0.26), Vector3(0, 0.2, 0), WALNUT, 0.008)
	for x: float in [-0.35, 0.0, 0.35]:
		kit.box("fabric", Vector3(0.28, 0.2, 0.22), Vector3(x, 0.315, 0), Color("a37c4c"), 0.02)
