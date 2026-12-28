@tool
extends "res://world/lib/piece.gd"
## Floor globe in a wooden cradle, 0.93 m tall.


func _build() -> void:
	var ball := PackedVector2Array()
	for k in 13:
		var a := PI * (k / 12.0 - 0.5)
		ball.append(Vector2(cos(a), sin(a)) * 0.21)
	kit.lathe("globe", ball, Vector3(0, 0.72, 0), Color("3f7486"), 36, Vector3(0, 0, 23))
	kit.lathe("wood", PackedVector2Array([Vector2(0.225, 0.7), Vector2(0.29, 0.7), Vector2(0.295, 0.715), Vector2(0.29, 0.73), Vector2(0.225, 0.73), Vector2(0.225, 0.7)]), Vector3.ZERO, OAK, 40)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var out := Vector3(cos(a), 0, sin(a))
		kit.rod("wood", out * 0.24, out * 0.26 + Vector3.UP * 0.7, 0.014, WALNUT, 12, 0.022)
	kit.rod("wood", Vector3(0.17, 0.22, 0.17), Vector3(-0.17, 0.22, -0.17), 0.011, WALNUT)
	kit.rod("wood", Vector3(-0.17, 0.22, 0.17), Vector3(0.17, 0.22, -0.17), 0.011, WALNUT)
