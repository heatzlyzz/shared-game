@tool
extends "res://world/lib/piece.gd"
## A ship's lantern on a chain. The origin is on the ceiling, so it swings around that.

@export var drop := 0.7


func _build() -> void:
	kit.cylinder("metal", 0.05, 0.05, 0.02, Vector3(0, -0.02, 0), BRASS)
	for k in floori((drop - 0.1) / 0.045):
		kit.box("metal", Vector3(0.022, 0.05, 0.007), Vector3(0, -0.045 - k * 0.045, 0), BRASS, 0.003, Vector3(0, 90 * (k % 2), 0))
	var at := Vector3(0, -drop, 0)
	kit.lathe("metal", PackedVector2Array([Vector2(0, 0.1), Vector2(0.03, 0.09), Vector2(0.05, 0.05), Vector2(0.13, 0.015), Vector2(0.135, 0.0), Vector2(0.11, 0.0)]), at, BRASS, 24)
	kit.lathe("shade", PackedVector2Array([Vector2(0.085, 0.0), Vector2(0.105, -0.07), Vector2(0.105, -0.13), Vector2(0.085, -0.2)]), at, Color("f6cf86"), 24)
	kit.lathe("metal", PackedVector2Array([Vector2(0.09, 0), Vector2(0.125, -0.012), Vector2(0.12, -0.05), Vector2(0, -0.055)]), at + Vector3(0, -0.2, 0), BRASS, 24)
	for i in 6:
		var a := TAU * i / 6.0
		var way := Vector3(cos(a), 0, sin(a))
		kit.rod("metal", at + way * 0.115, at + way * 0.125 + Vector3(0, -0.1, 0), 0.006, BRASS, 6)
		kit.rod("metal", at + way * 0.125 + Vector3(0, -0.1, 0), at + way * 0.112 + Vector3(0, -0.21, 0), 0.006, BRASS, 6)
	kit.ball("glow", 0.035, at + Vector3(0, -0.1, 0), Color(1.0, 0.74, 0.4), Vector3(1, 1.4, 1), 12)
