@tool
extends "res://world/lib/piece.gd"
## A string of little flags along the wall.

@export var width := 2.4


func _build() -> void:
	var paints: Array[Color] = [Color("d8453e"), Color("e8b23a"), Color("3f9a9a"), Color("f3e6c8"), Color("7a5bb0")]
	var count := roundi(width / 0.24)
	for i in count:
		var a := float(i) / count
		var b := float(i + 1) / count
		var sag := func(t: float) -> float: return -0.16 * (1.0 - pow(2.0 * t - 1.0, 2.0))
		var from := Vector3((a - 0.5) * width, sag.call(a), 0.03)
		var to := Vector3((b - 0.5) * width, sag.call(b), 0.03)
		kit.rod("fabric", from, to, 0.006, CREAM, 5)
		var flag := func(u: float, v: float) -> Vector3:
			return from.lerp(to, 0.08 + 0.84 * lerpf(0.5, u, 1.0 - v)) + Vector3(0, -v * 0.2, 0.012 * sin(v * 5.0 + i))
		kit.sheet("cloth", 6, 6, flag, paints[i % 5])
		kit.sheet("cloth", 6, 6, func(u: float, v: float) -> Vector3: return flag.call(1.0 - u, v) - Vector3(0, 0, 0.002), paints[i % 5])
