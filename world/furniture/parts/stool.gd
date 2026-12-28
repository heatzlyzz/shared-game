@tool
extends "res://world/lib/piece.gd"
## Round stool, 0.5 high.

@export var seat := Color("c9483c")


func _build() -> void:
	for i in 3:
		kit.rod("wood", Vector3(0.16, 0.0, 0).rotated(Vector3.UP, i * TAU / 3.0), Vector3(0.09, 0.45, 0).rotated(Vector3.UP, i * TAU / 3.0), 0.02, WALNUT)
	kit.cylinder("wood", 0.17, 0.17, 0.035, Vector3(0, 0.43, 0), OAK, 24)
	kit.lathe("fabric", PackedVector2Array([Vector2(0.16, 0.465), Vector2(0.165, 0.48), Vector2(0.13, 0.5), Vector2(0, 0.503)]), Vector3.ZERO, seat, 24)
