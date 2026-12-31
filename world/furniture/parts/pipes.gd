@tool
extends "res://world/lib/joke.gd"
## Pipes along the wall, just under the ceiling, with one leak and one pot under it. Hangs at the height of the middle.

@export var width := 2.4


func _build() -> void:
	var half := width / 2.0
	for row in 3:
		var y := 0.16 - row * 0.15
		var thick: float = [0.05, 0.034, 0.042][row]
		var paint: Color = [Color("b0703c"), Color("8fa39a"), Color("c9483c")][row]
		kit.rod("metal", Vector3(-half, y, 0.08), Vector3(half, y, 0.08), thick, paint, 14)
		for i in maxi(2, roundi(width / 1.1)) + 1:
			var x := lerpf(-half + 0.05, half - 0.05, float(i) / maxi(2, roundi(width / 1.1)))
			kit.lathe_at("metal", PackedVector2Array([Vector2(thick, -0.03), Vector2(thick + 0.018, -0.022), Vector2(thick + 0.018, 0.022), Vector2(thick, 0.03)]), Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(x, y, 0.08)), BRASS, 16)
	for side: float in [-1.0, 1.0]: # brackets
		kit.box("paint", Vector3(0.05, 0.46, 0.03), Vector3(side * half * 0.55, 0.01, 0.015), IRON, 0.008)
	# one bandage, one hand wheel
	for k in 4:
		kit.lathe_at("cloth", PackedVector2Array([Vector2(0.05, -0.03), Vector2(0.062, 0), Vector2(0.05, 0.03)]), Transform3D(Basis(Vector3.FORWARD, PI / 2), Vector3(half * 0.3 + k * 0.045, 0.16, 0.08)), Color("e8cfc0") if k % 2 else CREAM, 14)
	var at := Vector3(-half * 0.25, 0.01, 0.19)
	kit.rod("metal", at + Vector3(0, 0, -0.1), at, 0.014, BRASS, 8)
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.075, -0.01), Vector2(0.096, 0), Vector2(0.075, 0.01), Vector2(0.066, 0), Vector2(0.075, -0.01)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), RED, 22)
	for i in 3:
		var a := TAU * i / 3.0
		kit.rod("paint", at, at + Vector3(cos(a) * 0.075, sin(a) * 0.075, 0), 0.008, RED, 6)
