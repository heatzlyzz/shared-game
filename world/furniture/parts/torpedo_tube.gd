@tool
extends "res://world/lib/joke.gd"
## Two torpedo tubes in the bow. The upper one keeps the marmalade cold. The lower one is open, and just about as wide
## as a burglar. +Z is the side of the room.

const STEEL := Color("7f949b")


func _build() -> void:
	kit.box("paint", Vector3(1.3, 1.95, 0.12), Vector3(0, 0.975, -0.34), STEEL.darkened(0.3), 0.03)
	for x: float in [-0.61, 0.61]:
		kit.box("paint", Vector3(0.1, 1.95, 0.3), Vector3(x, 0.975, -0.2), STEEL.darkened(0.15), 0.025)
		for i in 7:
			kit.ball("metal", 0.017, Vector3(x, 0.16 + i * 0.27, -0.045), BRASS, Vector3(1, 1, 0.5), 8)
	# the open one below
	var low := Vector3(0, 0.55, -0.34)
	_tube(low, 0.42)
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.378, 0.6), Vector2(0.366, 0.02), Vector2(0, 0.01)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), low), Color("20262a"), 40)
	for band in 3: # stripes inside
		kit.lathe_at("paint", PackedVector2Array([Vector2(0.381, 0.12 + band * 0.17), Vector2(0.376, 0.14 + band * 0.17), Vector2(0.381, 0.16 + band * 0.17)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), low), STEEL.darkened(0.45), 40)
	kit.box("cloth", Vector3(0.46, 0.1, 0.34), low + Vector3(0, -0.31, 0.4), Color("d8b25a"), 0.05) # somebody left a cushion
	# its door swung open to the left
	group(Vector3(-0.46, 0.55, 0.28), Vector3(0, -76, 0), 1.0, func():
		_door(Vector3(-0.42, 0, 0), 0.42))
	# the closed one above
	var high := Vector3(0, 1.44, -0.34)
	_tube(high, 0.36)
	_door(high + Vector3(0, 0, 0.62), 0.36)
	sign_board("MARMALADE\ndo not launch", Vector3(0, 1.0, 0.31), Vector2(0.4, 0.15), 0.047, Vector3(0, 0, -2))
	# pressure pipes on both sides
	for side: float in [-1.0, 1.0]:
		kit.rod("metal", Vector3(side * 0.52, 0.0, -0.02), Vector3(side * 0.52, 1.95, -0.02), 0.028, Color("b0703c"), 12)
		for y: float in [0.3, 1.02, 1.7]:
			kit.lathe("metal", PackedVector2Array([Vector2(0.028, 0), Vector2(0.044, 0.008), Vector2(0.044, 0.034), Vector2(0.028, 0.042)]), Vector3(side * 0.52, y, -0.02), BRASS, 14)
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.05, -0.012), Vector2(0.066, 0), Vector2(0.05, 0.012), Vector2(0.05, -0.012)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0.52, 1.36, 0.05)), RED, 20)


func _tube(at: Vector3, wide: float) -> void:
	kit.lathe_at("paint", PackedVector2Array([Vector2(wide, 0), Vector2(wide, 0.56), Vector2(wide + 0.045, 0.57), Vector2(wide + 0.045, 0.62), Vector2(wide - 0.035, 0.62), Vector2(wide - 0.035, 0.5)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), STEEL, 44)
	kit.lathe_at("metal", PackedVector2Array([Vector2(wide - 0.008, 0.2), Vector2(wide + 0.02, 0.21), Vector2(wide + 0.02, 0.26), Vector2(wide - 0.008, 0.27)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), BRASS, 44)


## A round door with a hand wheel. Its middle is "at" and it faces +Z.
func _door(at: Vector3, wide: float) -> void:
	kit.lathe_at("paint", PackedVector2Array([Vector2(0, -0.03), Vector2(wide, -0.03), Vector2(wide + 0.02, 0), Vector2(wide - 0.03, 0.03), Vector2(wide * 0.6, 0.05), Vector2(0, 0.06)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), at), STEEL.lightened(0.1), 40)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		kit.ball("metal", 0.02, at + Vector3(cos(a) * wide * 0.84, sin(a) * wide * 0.84, 0.035), BRASS, Vector3(1, 1, 0.6), 8)
	var ring := Transform3D(Basis(Vector3.RIGHT, PI / 2), at + Vector3(0, 0, 0.13))
	kit.lathe_at("paint", PackedVector2Array([Vector2(0.13, -0.014), Vector2(0.158, 0), Vector2(0.13, 0.014), Vector2(0.118, 0), Vector2(0.13, -0.014)]), ring, RED, 28)
	for i in 4:
		var a := TAU * i / 4.0 + 0.3
		kit.rod("paint", at + Vector3(0, 0, 0.13), at + Vector3(cos(a) * 0.13, sin(a) * 0.13, 0.13), 0.011, RED, 8)
	kit.rod("metal", at + Vector3(0, 0, 0.04), at + Vector3(0, 0, 0.15), 0.024, BRASS, 12)
