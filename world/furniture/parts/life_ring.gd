@tool
extends "res://world/lib/piece.gd"
## Red and white life ring on the wall.


func _build() -> void:
	for i in 8:
		var arc := func(u: float, v: float) -> Vector3:
			var a := (i + u) * TAU / 8.0
			var b := v * TAU
			var r := 0.25 + 0.075 * cos(b)
			return Vector3(cos(a) * r, sin(a) * r, 0.075 + 0.062 * sin(b))
		kit.sheet("paint", 8, 14, arc, Color("d8453e") if i % 2 else Color("f4ecdc"))
	for i in 4:
		var a := (i + 0.25) * TAU / 4.0
		kit.rod("fabric", Vector3(cos(a) * 0.335, sin(a) * 0.335, 0.08), Vector3(cos(a + 1.35) * 0.335, sin(a + 1.35) * 0.335, 0.08), 0.009, CREAM, 8)
