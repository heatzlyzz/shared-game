@tool
extends "res://world/lib/joke.gd"
## A board with three dials: how deep, how hungry, how late.


func _build() -> void:
	kit.box("wood", Vector3(1.02, 0.46, 0.03), Vector3(0, 0, 0.015), WALNUT, 0.012)
	kit.box("metal", Vector3(0.96, 0.4, 0.01), Vector3(0, 0, 0.034), BRASS.darkened(0.35), 0.004)
	for i in 3:
		var at := Vector3(-0.32 + i * 0.32, 0.04, 0.04)
		var out := Transform3D(Basis(Vector3.RIGHT, PI / 2), at)
		kit.lathe_at("metal", PackedVector2Array([Vector2(0.115, 0), Vector2(0.135, 0.016), Vector2(0.12, 0.034), Vector2(0.108, 0.022)]), out, BRASS, 28)
		kit.lathe_at("paint", PackedVector2Array([Vector2(0.115, 0.012), Vector2(0, 0.0125)]), out, Color("fff6df"), 28)
		for k in 7:
			var a := deg_to_rad(-120.0 + k * 40.0)
			kit.box("paint", Vector3(0.007, 0.02, 0.003), at + Vector3(sin(a) * 0.09, cos(a) * 0.09, 0.015), RED if k > 4 else IRON, 0.0, Vector3(0, 0, -rad_to_deg(a)))
		var turned: float = [-120.0, 118.0, 20.0][i]
		var way := deg_to_rad(turned)
		kit.box("paint", Vector3(0.01, 0.085, 0.004), at + Vector3(sin(way), cos(way), 0) * 0.034 + Vector3(0, 0, 0.018), RED, 0.0, Vector3(0, 0, -turned))
		kit.ball("metal", 0.012, at + Vector3(0, 0, 0.02), BRASS, Vector3(1, 1, 0.6), 8)
		words(["DEPTH: 0", "HUNGER", "BEDTIME"][i], at + Vector3(0, -0.175, 0.0), 0.042, CREAM)
