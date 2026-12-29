@tool
extends "res://world/lib/joke.gd"
## Half a lifeboat with cushions in it. The captain does not trust furniture that cannot swim.

const LONG := 1.02


func _build() -> void:
	# planks of the hull, from the keel up, each lapped over the one below
	var paints: Array[Color] = [Color("a8442f"), Color("a8442f"), Color("f2ead8"), Color("f2ead8"), Color("f2ead8"), TEAL]
	for row in paints.size():
		for face: float in [0.0, 1.0]:
			kit.sheet("paint", 30, 1, func(u: float, v: float) -> Vector3:
				var around := u if face == 0.0 else 1.0 - u
				return _hull(around, (row + v * 1.12) / paints.size(), 0.014 - 0.03 * face - 0.012 * v), paints[row])
	# the rail along the top
	for i in 24:
		var a := _hull(i / 24.0, 1.0, 0.012)
		var b := _hull((i + 1) / 24.0, 1.0, 0.012)
		kit.rod("wood", a, b, 0.027, WALNUT, 10)
	for u: float in [0.0, 1.0]:
		var top := _hull(u, 1.0, 0.0)
		kit.box("wood", Vector3(0.07, top.y + 0.06, 0.07), Vector3(top.x, (top.y + 0.06) / 2.0, 0.42), WALNUT, 0.016)
		kit.ball("metal", 0.035, Vector3(top.x, top.y + 0.085, 0.42), BRASS, Vector3.ONE, 12)
	# the seat
	kit.box("wood", Vector3(LONG * 1.8, 0.3, 0.07), Vector3(0, 0.17, 0.4), OAK, 0.012)
	for x: float in [-0.6, -0.2, 0.2, 0.6]:
		kit.box("wood", Vector3(0.012, 0.28, 0.075), Vector3(x, 0.17, 0.401), WALNUT, 0.0)
	words("S.S. NAP", Vector3(0, 0.18, 0.4365), 0.13, CREAM)
	for i in 3:
		kit.box("cloth", Vector3(0.57, 0.15, 0.68), Vector3((i - 1) * 0.58, 0.375, 0.09), [Color("d8604a"), Color("efe3c6"), Color("d8604a")][i], 0.06)
		kit.box("cloth", Vector3(0.52, 0.36, 0.15), Vector3((i - 1) * 0.54, 0.62, -0.215 + 0.03 * absf(i - 1.0)), [Color("efe3c6"), Color("d8604a"), Color("efe3c6")][i], 0.06, Vector3(-12, (1 - i) * 9.0, 0))
		kit.ball("cloth", 0.02, Vector3((i - 1) * 0.54, 0.64, -0.128 + 0.03 * absf(i - 1.0)), BRASS, Vector3(1, 1, 0.5), 10)
	kit.pillow(Vector2(0.36, 0.34), 0.13, Vector3(-0.68, 0.6, 0.02), BLUE, Vector3(-16, 38, 6))
	# one oar for steering, one for changing the channel
	kit.rod("wood", Vector3(-1.13, 0.06, 0.3), Vector3(-1.02, 1.14, -0.22), 0.02, OAK, 10)
	kit.box("paint", Vector3(0.14, 0.36, 0.022), Vector3(-1.0, 1.28, -0.29), RED, 0.01, Vector3(-25, 0, -5))
	kit.box("paint", Vector3(0.143, 0.07, 0.026), Vector3(-1.0, 1.3, -0.3), CREAM, 0.01, Vector3(-25, 0, -5))
	# fenders made of old tires
	for x: float in [-0.45, 0.45]:
		var at := _hull(0.5 + x * 0.42, 0.62, 0.05)
		kit.lathe_at("leather", PackedVector2Array([Vector2(0.065, -0.03), Vector2(0.12, -0.035), Vector2(0.135, 0), Vector2(0.12, 0.035), Vector2(0.065, 0.03), Vector2(0.065, -0.03)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at + Vector3(0, 0, 0.0)), IRON, 20)
		kit.rod("fabric", at + Vector3(0, 0.1, 0), _hull(0.5 + x * 0.42, 1.0, 0.03), 0.008, Color("d9c49a"), 6)


## Around the back of the boat from one end of the seat to the other, and up the planks.
func _hull(u: float, v: float, out: float) -> Vector3:
	var turned := lerpf(-1.0, 1.0, u)
	var wide := lerpf(0.86, LONG, pow(v, 0.6)) + out
	var deep := lerpf(0.3, 0.42, pow(v, 0.6)) + out
	var x := wide * signf(turned) * (1.0 - pow(1.0 - absf(turned), 1.9))
	var z := lerpf(-deep, 0.4, pow(absf(turned), 3.4))
	return Vector3(x, 0.03 + v * (0.74 + 0.14 * turned * turned), z)
