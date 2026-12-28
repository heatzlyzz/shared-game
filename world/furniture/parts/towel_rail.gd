@tool
extends "res://world/lib/piece.gd"
## Brass towel rail with a hanging towel. Origin on the wall at rail height.

@export var width := 0.7
@export var towel := Color("e0b7a0")


func _build() -> void:
	kit.rod("metal", Vector3(-width / 2, 0, 0.08), Vector3(width / 2, 0, 0.08), 0.01, BRASS)
	for side: float in [-1.0, 1.0]:
		kit.rod("metal", Vector3(width / 2 * side, 0, 0), Vector3(width / 2 * side, 0, 0.08), 0.01, BRASS)
		kit.cylinder("metal", 0.026, 0.026, 0.01, Vector3(width / 2 * side, 0, 0), BRASS, 16, Vector3(90, 0, 0))
	var cloth := func(u: float, v: float) -> Vector3:
		var a := v * 2.0 - 1.0
		var y := 0.013 - maxf(absf(a) - 0.04, 0.0) * 0.62
		return Vector3((u - 0.5) * width * 0.62, y, 0.08 + 0.018 * clampf(a * 12.0, -1, 1) + 0.006 * sin(u * 22.0) * absf(a))
	kit.sheet("fabric", 24, 36, cloth, towel)
