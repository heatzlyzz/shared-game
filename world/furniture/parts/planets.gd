@tool
extends "res://world/lib/piece.gd"
## The sun and its planets on wires. The origin is on the ceiling.

@export var drop := 0.6


func _build() -> void:
	kit.cylinder("metal", 0.07, 0.07, 0.025, Vector3(0, -0.025, 0), BRASS)
	kit.rod("metal", Vector3(0, -drop, 0), Vector3.ZERO, 0.008, BRASS, 8)
	kit.ball("glow", 0.15, Vector3(0, -drop, 0), Color(1.0, 0.8, 0.4), Vector3.ONE, 24)
	var worlds: Array = [[0.3, 0.035, Color("b98a5a")], [0.46, 0.05, Color("e8b27a")], [0.62, 0.055, Color("4f9ad0")], [0.78, 0.045, Color("d8553f")], [1.0, 0.1, Color("dca878")], [1.25, 0.085, Color("e8cf8a")]]
	for i in worlds.size():
		var r: float = worlds[i][0]
		var way := Vector3(r, 0, 0).rotated(Vector3.UP, i * 2.2 + 0.4)
		kit.lathe("metal", PackedVector2Array([Vector2(r - 0.004, 0), Vector2(r, 0.004), Vector2(r + 0.004, 0), Vector2(r, -0.004), Vector2(r - 0.004, 0)]), Vector3(0, -drop + 0.12, 0), BRASS, 64)
		kit.rod("metal", Vector3(0, -drop + 0.12, 0) + way, Vector3(0, -drop, 0) + way, 0.003, BRASS, 5)
		kit.ball("gloss", worlds[i][1], Vector3(0, -drop, 0) + way, worlds[i][2], Vector3.ONE, 18)
	var saturn := Vector3(0, -drop, 0) + Vector3(1.25, 0, 0).rotated(Vector3.UP, 5 * 2.2 + 0.4)
	kit.lathe("gloss", PackedVector2Array([Vector2(0.11, 0), Vector2(0.17, 0.003), Vector2(0.17, -0.003), Vector2(0.11, 0)]), saturn, Color("c99a6a"), 36, Vector3(20, 0, 12))
