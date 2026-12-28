@tool
extends "res://world/lib/piece.gd"
## The big telescope: a brass and midnight-blue tube on a fork, pointing up. 2.35 high.


func _build() -> void:
	var blue := Color("2c3f86")
	kit.lathe("metal", PackedVector2Array([Vector2(0.62, 0), Vector2(0.62, 0.08), Vector2(0.5, 0.13), Vector2(0.26, 0.2), Vector2(0.2, 0.55), Vector2(0.28, 0.62), Vector2(0, 0.62)]), Vector3.ZERO, Color("4a5668"), 36)
	kit.lathe("metal", PackedVector2Array([Vector2(0.52, 0.12), Vector2(0.54, 0.145), Vector2(0.5, 0.16)]), Vector3.ZERO, BRASS, 36)
	for s: float in [-1.0, 1.0]:
		kit.box("metal", Vector3(0.09, 0.72, 0.24), Vector3(s * 0.36, 0.92, 0), Color("4a5668"), 0.03)
		kit.cylinder("metal", 0.09, 0.09, 0.05, Vector3(s * 0.4, 1.12, 0) + Vector3(0, -0.025, 0), BRASS, 20)
	kit.box("metal", Vector3(0.8, 0.09, 0.3), Vector3(0, 0.6, 0), Color("4a5668"), 0.03)
	var way := Vector3(0, sin(deg_to_rad(48)), -cos(deg_to_rad(48)))
	var middle := Vector3(0, 1.2, 0)
	for part: Array in [[-0.75, 0.75, 0.24, blue], [0.72, 1.3, 0.27, blue.lightened(0.1)], [-0.95, -0.72, 0.17, BRASS], [-1.1, -0.93, 0.08, IRON], [-0.1, 0.1, 0.262, BRASS], [0.66, 0.74, 0.285, BRASS], [1.27, 1.33, 0.29, BRASS]]:
		kit.rod("metal" if part[3] != blue else "gloss", middle + way * part[0], middle + way * part[1], part[2], part[3], 32)
	kit.rod("gloss", middle + way * 1.325, middle + way * 1.335, 0.25, Color("9fd4ee"), 32)
	kit.rod("metal", middle + way * -0.5 + Vector3(0.2, 0.17, 0), middle + way * 0.3 + Vector3(0.2, 0.17, 0), 0.045, BRASS, 16)
	for i in 6:
		kit.ball("metal", 0.018, middle + way * (0.2 + 0.08 * i) + Vector3(0.12 * sin(i * 2.0), 0.0, 0.0) + way.cross(Vector3.RIGHT) * -0.235, Color("f0d27a"))
	kit.lathe("metal", PackedVector2Array([Vector2(0.12, -0.012), Vector2(0.14, 0), Vector2(0.12, 0.012), Vector2(0.1, 0)]), Vector3(0.47, 1.12, 0), BRASS, 24, Vector3(0, 0, 90))
