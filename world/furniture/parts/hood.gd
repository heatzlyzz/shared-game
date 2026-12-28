@tool
extends "res://world/lib/piece.gd"
## Copper cooker hood. Origin on the wall at the hood's lower edge; reaches the ceiling at 2.8.

const COPPER := Color("b87148")


func _build() -> void:
	kit.box("metal", Vector3(0.78, 0.07, 0.5), Vector3(0, 0.035, 0.25), COPPER, 0.01)
	var bell := func(u: float, v: float) -> Vector3:
		var t := v * v * 0.4 + v * 0.6
		var w := lerpf(0.38, 0.14, t)
		var d := lerpf(0.48, 0.26, t)
		var path: Array[Vector2] = [Vector2(-w, 0), Vector2(-w, d), Vector2(w, d), Vector2(w, 0)]
		var i := mini(int(u * 3.0), 2)
		var p := path[i].lerp(path[i + 1], u * 3.0 - i)
		return Vector3(p.x, 0.07 + v * 0.55, p.y)
	kit.sheet("metal", 30, 10, bell, COPPER)
	kit.box("metal", Vector3(0.28, 0.75, 0.26), Vector3(0, 0.98, 0.13), COPPER, 0.006)
	# Brass bands with rivets, and seams where the coppersmith folded the sheets.
	var brass := Color("d9a650")
	for y: float in [0.63, 1.0]:
		kit.box("metal", Vector3(0.292, 0.03, 0.266), Vector3(0, y, 0.133), brass, 0.005)
		for i in 4:
			kit.ball("metal", 0.0055, Vector3(-0.105 + i * 0.07, y, 0.2665), brass, Vector3(1, 1, 0.6), 8)
	for i in 9:
		kit.ball("metal", 0.0085, Vector3(-0.34 + i * 0.085, 0.036, 0.5), brass, Vector3(1, 1, 0.5), 10)
	for s: float in [-1.0, 1.0]:
		for i in 9:
			var a: Vector3 = bell.call((1.0 + 0.5 + s * 0.5) / 3.0, i / 9.0)
			var b: Vector3 = bell.call((1.0 + 0.5 + s * 0.5) / 3.0, (i + 1) / 9.0)
			kit.rod("metal", a, b, 0.006, COPPER.lightened(0.12), 6)
	kit.quad("glow", Vector2(0.3, 0.16), Vector3(0, -0.002, 0.25), Color(0.9, 0.62, 0.32), Vector3(90, 0, 0))
