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
	kit.quad("glow", Vector2(0.3, 0.16), Vector3(0, -0.002, 0.25), Color(0.9, 0.62, 0.32), Vector3(90, 0, 0))
