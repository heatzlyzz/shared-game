@tool
extends "res://world/lib/joke.gd"
## The herring barrel from within. Looks along +Z through a gap between the staves, at eye height 0.62.


func _build() -> void:
	const STAVES := 16
	for i in STAVES:
		var a := TAU * i / STAVES
		if i == 0:
			continue
		kit.sheet("wood", 2, 8, func(u: float, v: float) -> Vector3:
			var turned := a + (u - 0.5) * TAU / STAVES * (0.98 if i > 1 and i < STAVES - 1 else 0.86)
			var r := lerpf(0.3, 0.36, sin(PI * v))
			return Vector3(sin(turned) * r, v * 0.95 - 0.62, cos(turned) * r - 0.33), WALNUT.lerp(DARK_WOOD, 0.3 + 0.3 * float((i * 5) % 4) / 4.0))
	# the missing stave: planks above and below the gap
	for part: Array in [[-0.62, 0.4], [0.13, 0.22]]:
		kit.box("wood", Vector3(0.15, part[1], 0.02), Vector3(0, part[0] + part[1] / 2.0, 0.015), WALNUT.darkened(0.2), 0.004)
	for y: float in [-0.2, 0.17]:
		kit.box("metal", Vector3(0.5, 0.04, 0.008), Vector3(0, y, 0.004), IRON.lightened(0.15), 0.0)
	# a neighbor
	group(Vector3(0.155, -0.05, -0.02), Vector3(6, 208, -8), 0.8, func():
		kit.ball("gloss", 0.085, Vector3(0, 0.02, 0), Color("8fb2c4"), Vector3(0.62, 1.5, 0.75), 18)
		eyes(Vector3(0, 0.085, 0.04), 0.034, 0.024)
		kit.box("gloss", Vector3(0.05, 0.012, 0.02), Vector3(0, 0.035, 0.06), Color("a85a5a"), 0.005, Vector3(0, 0, -6)))
