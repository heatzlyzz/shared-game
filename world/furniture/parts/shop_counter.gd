@tool
extends "res://world/lib/piece.gd"
## Counter of a toy shop with an old till, a bell and sweets. Top at y = 1.0.


func _build() -> void:
	kit.box("paint", Vector3(1.7, 0.92, 0.5), Vector3(0, 0.46, 0), Color("2f7a80"), 0.012)
	kit.box("wood", Vector3(1.8, 0.05, 0.58), Vector3(0, 0.96, 0), OAK, 0.016)
	kit.box("wood", Vector3(1.74, 0.08, 0.54), Vector3(0, 0.04, 0), WALNUT, 0.01)
	for i in 4:
		kit.box("paint", Vector3(0.34, 0.62, 0.02), Vector3(-0.62 + i * 0.413, 0.5, 0.252), Color("f0dcae"), 0.01)
		_star(Vector3(-0.62 + i * 0.413, 0.52, 0.266), Color("d8453e") if i % 2 else Color("e8b23a"))
	var brass := BRASS
	kit.box("metal", Vector3(0.38, 0.14, 0.34), Vector3(0.52, 1.055, -0.05), brass, 0.02)
	kit.box("metal", Vector3(0.34, 0.2, 0.2), Vector3(0.52, 1.2, -0.11), brass, 0.05)
	kit.box("paper", Vector3(0.24, 0.07, 0.01), Vector3(0.52, 1.27, -0.005), CREAM, 0.004)
	for i in 9:
		kit.cylinder("gloss", 0.013, 0.013, 0.012, Vector3(0.42 + 0.1 * (i % 3), 1.125, 0.0 + 0.04 * (i / 3)), CREAM, 10)
	kit.rod("metal", Vector3(0.72, 1.12, -0.1), Vector3(0.78, 1.3, -0.06), 0.01, IRON)
	kit.ball("gloss", 0.022, Vector3(0.78, 1.31, -0.06), Color("d8453e"))
	kit.lathe("metal", PackedVector2Array([Vector2(0.05, 0), Vector2(0.045, 0.025), Vector2(0.01, 0.045), Vector2(0, 0.05)]), Vector3(0.18, 0.985, 0.12), brass, 20)


func _star(at: Vector3, color: Color) -> void:
	for i in 5:
		kit.box("paint", Vector3(0.05, 0.13, 0.012), at + Vector3(0, 0.05, 0).rotated(Vector3.BACK, i * TAU / 5.0), color, 0.005, Vector3(0, 0, i * 72.0))
