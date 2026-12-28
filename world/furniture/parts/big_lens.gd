@tool
extends "res://world/lib/piece.gd"
## The lamp of the lighthouse: rings of glass around a warm light, on an iron foot. 2.1 high.


func _build() -> void:
	kit.lathe("metal", PackedVector2Array([Vector2(0.55, 0), Vector2(0.55, 0.06), Vector2(0.34, 0.1), Vector2(0.24, 0.3), Vector2(0.24, 0.5), Vector2(0.42, 0.62), Vector2(0.5, 0.66), Vector2(0.5, 0.72), Vector2(0, 0.72)]), Vector3.ZERO, Color("37505c"), 40)
	for i in 10:
		kit.ball("metal", 0.022, Vector3(0.5, 0.07, 0).rotated(Vector3.UP, i * TAU / 10.0), BRASS)
	for i in 9: # stacked prisms, widest in the middle
		var t := (i - 4) / 4.0
		var r := 0.42 * sqrt(1.0 - 0.62 * t * t)
		var y := 1.3 + t * 0.5
		kit.lathe("glass", PackedVector2Array([Vector2(r, -0.052), Vector2(r + 0.055, 0.0), Vector2(r, 0.052)]), Vector3(0, y, 0), Color(0.75, 0.93, 0.95), 40)
		kit.lathe("metal", PackedVector2Array([Vector2(r - 0.012, -0.007), Vector2(r + 0.012, 0), Vector2(r - 0.012, 0.007)]), Vector3(0, y + 0.057, 0), BRASS, 40)
	for i in 6:
		var way := Vector3(0.46, 0, 0).rotated(Vector3.UP, i * TAU / 6.0)
		kit.rod("metal", way + Vector3(0, 0.7, 0), way + Vector3(0, 1.9, 0), 0.014, BRASS)
	kit.lathe("metal", PackedVector2Array([Vector2(0.5, 0), Vector2(0.5, 0.05), Vector2(0.2, 0.16), Vector2(0.06, 0.2), Vector2(0, 0.24)]), Vector3(0, 1.88, 0), BRASS, 40)
	kit.ball("glow", 0.11, Vector3(0, 1.3, 0), Color(1.0, 0.84, 0.5), Vector3(1, 1.5, 1))
