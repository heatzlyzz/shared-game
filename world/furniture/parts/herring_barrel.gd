@tool
extends "res://world/lib/joke.gd"
## A barrel big enough to hide in, if you do not mind the smell. Two tails stick out of it.


func _build() -> void:
	const STAVES := 18
	for i in STAVES:
		var a := TAU * i / STAVES
		var paint := OAK.lerp(WALNUT, 0.25 + 0.3 * float((i * 7) % 5) / 5.0)
		kit.sheet("wood", 2, 10, func(u: float, v: float) -> Vector3:
			var turned := a - (u - 0.5) * TAU / STAVES * 0.97
			var r := lerpf(0.32, 0.385, sin(PI * v)) + 0.004 * float(i % 2)
			return Vector3(sin(turned) * r, v * 0.95, cos(turned) * r), paint)
	kit.lathe("wood", PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.31, 0.95), Vector2(0.3, 0.86), Vector2(0, 0.86)]), Vector3.ZERO, DARK_WOOD, 28)
	for band: Array in [[0.08, 0.338], [0.3, 0.379], [0.62, 0.379], [0.84, 0.338]]:
		kit.lathe("metal", PackedVector2Array([Vector2(band[1], 0), Vector2(band[1] + 0.012, 0.004), Vector2(band[1] + 0.012, 0.046), Vector2(band[1], 0.05)]), Vector3(0, band[0], 0), IRON.lightened(0.18), 32)
	# the lid, pushed to one side
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.325, 0), Vector2(0.33, 0.02), Vector2(0.32, 0.04), Vector2(0, 0.042)]), Vector3(-0.05, 0.955, -0.045), OAK, 28)
	kit.box("wood", Vector3(0.5, 0.03, 0.07), Vector3(-0.05, 1.008, -0.045), WALNUT, 0.008, Vector3(0, 20, 0))
	for i in 2:
		group([Vector3(0.21, 0.95, 0.15), Vector3(0.09, 0.95, 0.24)][i], Vector3(-24 + i * 10, 60 - i * 75, 8 - i * 20), 1.0, func():
			kit.lathe("gloss", PackedVector2Array([Vector2(0.05, 0), Vector2(0.042, 0.06), Vector2(0.018, 0.13), Vector2(0, 0.135)]), Vector3.ZERO, Color("8fb2c4"), 16)
			for side: float in [-1.0, 1.0]:
				kit.ball("gloss", 0.05, Vector3(side * 0.034, 0.165, 0), Color("a9c6d4"), Vector3(0.45, 1.05, 0.16), 12))
	sign_board("HERRING\nand nobody else", Vector3(0, 0.47, 0.405), Vector2(0.38, 0.19), 0.055, Vector3(0, 0, 3))
