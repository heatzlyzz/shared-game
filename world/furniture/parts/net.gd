@tool
extends "res://world/lib/piece.gd"
## Fishing net on the wall with floats, a starfish and a shell.

@export var width := 1.6


func _build() -> void:
	var spot := func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * width * (1.0 - 0.18 * v), 0.4 - v * 0.62 - 0.22 * (1.0 - pow(absf(u - 0.5) * 2.0, 2.0)) * (0.3 + v), 0.03 + 0.03 * sin(u * 9.0) * v)
	var across := 14
	var down := 7
	for i in across + 1:
		for k in down + 1:
			if i < across:
				kit.rod("fabric", spot.call(float(i) / across, float(k) / down), spot.call(float(i + 1) / across, float(k) / down), 0.004, Color("c9b489"), 5)
			if k < down:
				kit.rod("fabric", spot.call(float(i) / across, float(k) / down), spot.call(float(i) / across, float(k + 1) / down), 0.004, Color("c9b489"), 5)
	for i in 5:
		kit.ball("gloss", 0.045, spot.call(0.1 + 0.2 * i, 0.0) + Vector3(0, 0, 0.03), [Color("d8553f"), Color("4fb0a8"), Color("e8b23a")][i % 3])
	for i in 5:
		kit.box("plaster", Vector3(0.045, 0.13, 0.025), spot.call(0.33, 0.6) + Vector3(0, 0, 0.03) + Vector3(0, 0.05, 0).rotated(Vector3.BACK, i * TAU / 5.0), Color("ef8a4a"), 0.012, Vector3(0, 0, i * 72.0))
