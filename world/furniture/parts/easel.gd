@tool
extends "res://world/lib/piece.gd"
## Easel with a painting that is almost finished, and a palette.


func _build() -> void:
	for s: float in [-1.0, 1.0]:
		kit.rod("wood", Vector3(s * 0.3, 0, 0.18), Vector3(s * 0.06, 1.62, -0.06), 0.018, OAK)
	kit.rod("wood", Vector3(0, 0, -0.34), Vector3(0, 1.45, -0.05), 0.018, OAK)
	kit.box("wood", Vector3(0.62, 0.035, 0.09), Vector3(0, 0.72, 0.11), OAK, 0.01)
	kit.box("cloth", Vector3(0.6, 0.72, 0.03), Vector3(0, 1.1, 0.055), CREAM, 0.006, Vector3(-8, 0, 0))
	# A portrait of the window at night. The painter has not noticed who is looking in.
	var on := func(x: float, y: float, layer: int) -> Vector3:
		return Vector3(0, 1.1, 0.055) + Vector3(x, y, 0.0162 + layer * 0.0009).rotated(Vector3.RIGHT, deg_to_rad(-8))
	var dab := func(x: float, y: float, w: float, h: float, layer: int, c: Color, tilt := 0.0) -> void:
		kit.box("paper", Vector3(w, h, 0.0012), on.call(x, y, layer), c, 0.0, Vector3(-8, 0, tilt))
	var blob := func(x: float, y: float, w: float, h: float, layer: int, c: Color) -> void:
		kit.ball("paper", 1.0, on.call(x, y, layer), c, Vector3(w, h, 0.0016), 16)
	dab.call(0.0, 0.0, 0.53, 0.64, 0, Color("d98f4e"))
	dab.call(0.0, 0.05, 0.42, 0.46, 1, Color("efe3c4"))
	dab.call(0.0, 0.05, 0.37, 0.41, 2, Color("2d4a7c"))
	blob.call(0.12, 0.19, 0.033, 0.033, 3, Color("f6e08a"))
	blob.call(-0.03, -0.1, 0.125, 0.09, 3, Color("22242c"))
	for i in 3:
		dab.call(-0.03, -0.055 - i * 0.034, 0.17 + i * 0.02, 0.014, 5, CREAM)
	blob.call(-0.03, 0.04, 0.066, 0.076, 5, Color("eab58c"))
	dab.call(-0.03, 0.055, 0.128, 0.034, 7, Color("22242c"))
	for s: float in [-1.0, 1.0]:
		blob.call(-0.03 + s * 0.028, 0.055, 0.014, 0.014, 8, Color("fffaf0"))
		blob.call(-0.026 + s * 0.028, 0.053, 0.006, 0.007, 10, Color("22242c"))
	blob.call(-0.03, 0.028, 0.013, 0.012, 8, Color("d8735a"))
	blob.call(-0.03, 0.11, 0.066, 0.03, 6, Color("22242c"))
	dab.call(0.0, -0.18, 0.46, 0.035, 9, Color("efe3c4"))
	dab.call(0.17, -0.285, 0.07, 0.008, 1, Color("7a2e22"), 6.0)
	kit.cylinder("wood", 0.13, 0.13, 0.012, Vector3(0.2, 0.74, 0.14), Color("c48a52"), 20)
	for i in 5:
		kit.ball("gloss", 0.016, Vector3(0.2, 0.755, 0.14) + Vector3(0.085, 0, 0).rotated(Vector3.UP, i * 1.1), [Color("d8453e"), Color("3f78c8"), Color("f2c53d"), Color("58a35a"), CREAM][i])
