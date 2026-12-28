@tool
extends "res://world/lib/piece.gd"
## Wall rail with pegs, a coat, a scarf and a hat. Origin is the middle of the rail.

@export var width := 1.5


func _build() -> void:
	kit.box("wood", Vector3(width, 0.12, 0.025), Vector3(0, 0, 0.0125), WALNUT, 0.008)
	var gap := width / 5.2
	for i in 5:
		var x := (i - 2) * gap
		kit.rod("metal", Vector3(x, 0, 0.02), Vector3(x, 0.03, 0.1), 0.008, BRASS)
		kit.ball("metal", 0.015, Vector3(x, 0.032, 0.102), BRASS)
	_cloth(-gap * 2.0, 0.34, 0.66, Color("3b4a5c"))
	_cloth(-gap, 0.12, 0.5, Color("b9862f"))
	_cloth(gap, 0.3, 0.6, Color("6d4a36"))
	kit.lathe("fabric", PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.008), Vector2(0.095, 0.014), Vector2(0.085, 0.1), Vector2(0.05, 0.125), Vector2(0, 0.12)]),
			Vector3(gap * 2.0, 0.0, 0.05), Color("4a4038"), 26, Vector3(80, 0, 0))


func _cloth(x: float, width_low: float, length: float, color: Color) -> void:
	var shape := func(u: float, v: float) -> Vector3:
		var w := lerpf(0.09, width_low, smoothstep(0.0, 0.35, v))
		var a := lerpf(-1.0, 1.0, u)
		var fold := sin(u * TAU * 3.0) * 0.016 * smoothstep(0.1, 0.6, v)
		return Vector3(x + a * w * 0.5, 0.045 - v * length - 0.03 * a * a * (1.0 - v), 0.03 + (1.0 - a * a) * 0.075 + fold)
	kit.sheet("fabric", 28, 16, shape, color)
