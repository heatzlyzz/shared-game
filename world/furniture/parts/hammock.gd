@tool
extends "res://world/lib/joke.gd"
## A sailor's bed: striped canvas between two posts. Whoever sleeps in it lies with the head at -Z, see Sleeper.
## The canvas hangs from "Cloth", so that it can swing.

const LONG := 1.12
const HIGH := 1.42
const LOW := 0.62

var cloth: Node3D


func _build() -> void:
	for end: float in [-1.0, 1.0]:
		var z := end * (LONG + 0.2)
		kit.box("wood", Vector3(0.86, 0.09, 0.16), Vector3(0, 0.045, z), WALNUT, 0.02)
		kit.lathe("wood", PackedVector2Array([Vector2(0.06, 0), Vector2(0.06, 0.12), Vector2(0.045, 0.2), Vector2(0.05, 0.8), Vector2(0.042, 1.5), Vector2(0.07, 1.54), Vector2(0.075, 1.6), Vector2(0.03, 1.66), Vector2(0, 1.665)]), Vector3(0, 0.08, z), OAK, 16)
		for side: float in [-1.0, 1.0]:
			kit.rod("wood", Vector3(side * 0.34, 0.08, z), Vector3(side * 0.03, 0.6, z), 0.026, WALNUT, 10)
		# where the rope is wound around the post
		for k in 5:
			kit.lathe("fabric", PackedVector2Array([Vector2(0.05, 0), Vector2(0.066, 0.012), Vector2(0.05, 0.024)]), Vector3(0, HIGH - 0.04 + k * 0.021, z), Color("d9c49a"), 14)
	kit.box("wood", Vector3(0.09, 0.07, LONG * 2.0 + 0.4), Vector3(0, 0.05, 0), WALNUT, 0.015)
	# slippers that wait on the floor, and a mug that never quite falls over
	for side: float in [-1.0, 1.0]:
		kit.box("cloth", Vector3(0.1, 0.05, 0.25), Vector3(-0.27 + side * 0.075, 0.028, 0.35 + side * 0.03), BLUE, 0.022, Vector3(0, 8.0 * side, 0))
		kit.box("cloth", Vector3(0.106, 0.05, 0.11), Vector3(-0.27 + side * 0.075, 0.062, 0.41 + side * 0.03), RED, 0.024, Vector3(0, 8.0 * side, 0))
	group(Vector3(0.02, 1.72, LONG + 0.21), Vector3(10, 24, -12), 1.0, func():
		kit.lathe("cloth", PackedVector2Array([Vector2(0.1, 0), Vector2(0.105, 0.05), Vector2(0.15, 0.09), Vector2(0.14, 0.115), Vector2(0, 0.13)]), Vector3.ZERO, Color("f6f0e0"), 24)
		kit.lathe("cloth", PackedVector2Array([Vector2(0.103, 0), Vector2(0.108, 0.045)]), Vector3.ZERO, Color("23365c"), 24)
		kit.box("gloss", Vector3(0.17, 0.012, 0.08), Vector3(0, -0.005, 0.12), IRON, 0.005, Vector3(18, 0, 0))
		kit.ball("metal", 0.026, Vector3(0, 0.052, 0.112), GOLD, Vector3(1, 1, 0.5), 12))
	sign_board("SNORE\nTO PORT", Vector3(0, 1.22, LONG + 0.29), Vector2(0.4, 0.24), 0.075, Vector3(0, 0, -4))
	cloth = Node3D.new()
	cloth.name = "Cloth"
	cloth.position.y = HIGH
	add_child(cloth, false, Node.INTERNAL_MODE_BACK)
	_built.append(cloth)
	var canvas := MeshKit.new(5)
	for band in 9:
		for face: float in [0.0, 1.0]:
			canvas.sheet("cloth", 3, 26, func(u: float, v: float) -> Vector3:
				var p := trough((band + (u if face == 0.0 else 1.0 - u)) / 9.0, v)
				return p + Vector3(0, -0.012 * face, 0), Color("f1e6cc") if band % 2 == 0 else Color("3f6fa5"))
	for end: float in [-1.0, 1.0]:
		canvas.rod("wood", Vector3(-0.34, trough(0, 0.5 + end * 0.5).y, end * LONG * 0.9), Vector3(0.34, trough(1, 0.5 + end * 0.5).y, end * LONG * 0.9), 0.022, OAK, 10)
		for k in 7:
			var x := -0.3 + 0.1 * k
			canvas.rod("fabric", Vector3(x, trough(0.5 + x / 0.68, 0.5 + end * 0.5).y, end * LONG * 0.9), Vector3(0, 0, end * (LONG + 0.15)), 0.007, Color("d9c49a"), 6)
	# a patch that somebody else must have sewn on, because it has a goose
	canvas.box("cloth", Vector3(0.012, 0.16, 0.18), Vector3(-0.345, LOW - HIGH + 0.2, 0.32), RED, 0.004, Vector3(6, 0, 12))
	canvas.commit(cloth)


## A point of the canvas, seen from where it hangs: u across, v along.
static func trough(u: float, v: float) -> Vector3:
	var along := v * 2.0 - 1.0
	var across := u * 2.0 - 1.0
	var sag := 1.0 - along * along
	var wide := lerpf(0.34, 0.37, sag)
	var deep := lerpf(0.02, 0.3, sag)
	return Vector3(across * wide, lerpf(-0.18, LOW - HIGH, sag) + deep * pow(absf(across), 2.4), along * LONG * 0.9)
