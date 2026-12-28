@tool
extends "res://world/lib/piece.gd"
## A ship's wheel on the wall.


func _build() -> void:
	kit.lathe("wood", PackedVector2Array([Vector2(0.27, -0.025), Vector2(0.34, -0.025), Vector2(0.34, 0.025), Vector2(0.27, 0.025), Vector2(0.27, -0.025)]), Vector3(0, 0, 0.06), OAK, 40, Vector3(90, 0, 0))
	kit.lathe("metal", PackedVector2Array([Vector2(0.295, 0.026), Vector2(0.305, 0.03), Vector2(0.315, 0.026)]), Vector3(0, 0, 0.06), BRASS, 40, Vector3(90, 0, 0))
	for i in 8:
		var way := Vector3.UP.rotated(Vector3.BACK, i * TAU / 8.0)
		kit.rod("wood", way * 0.05 + Vector3(0, 0, 0.06), way * 0.4 + Vector3(0, 0, 0.06), 0.016, WALNUT)
		kit.ball("wood", 0.028, way * 0.43 + Vector3(0, 0, 0.06), OAK, Vector3(1, 1, 1))
	kit.lathe("metal", PackedVector2Array([Vector2(0.08, 0), Vector2(0.08, 0.04), Vector2(0.03, 0.06), Vector2(0, 0.06)]), Vector3(0, 0, 0.045), BRASS, 24, Vector3(90, 0, 0))
