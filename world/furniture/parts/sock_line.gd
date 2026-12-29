@tool
extends "res://world/lib/joke.gd"
## Washing on a line below the ceiling: jerseys, socks, and what a captain wears under his trousers.
## "Washing" hangs from the line and swings.

@export var width := 2.4

var washing: Node3D


func _build() -> void:
	for side: float in [-1.0, 1.0]:
		kit.box("wood", Vector3(0.04, 0.24, 0.04), Vector3(side * width / 2.0, -0.12, 0), WALNUT, 0.008)
	washing = Node3D.new()
	washing.name = "Washing"
	washing.position.y = -0.2
	add_child(washing, false, Node.INTERNAL_MODE_BACK)
	_built.append(washing)
	var hung := MeshKit.new(7)
	hung.rod("fabric", Vector3(-width / 2.0, 0, 0), Vector3(width / 2.0, 0, 0), 0.006, CREAM, 6)
	var count := floori(width / 0.4)
	for i in count:
		var x := (i - (count - 1) / 2.0) * 0.4
		var paint: Color = [RED, BLUE, TEAL, YELLOW, PINK][i % 5]
		for pin: float in [-0.08, 0.08]:
			hung.box("wood", Vector3(0.014, 0.06, 0.022), Vector3(x + pin, 0.0, 0), OAK, 0.003)
		match i % 3:
			0: # a striped jersey
				for band in 7:
					hung.box("cloth", Vector3(0.25, 0.042, 0.035), Vector3(x, -0.05 - band * 0.04, 0), CREAM if band % 2 else BLUE, 0.01)
				for side: float in [-1.0, 1.0]:
					for band in 4:
						hung.box("cloth", Vector3(0.085, 0.045, 0.032), Vector3(x + side * (0.135 + band * 0.016), -0.06 - band * 0.036, 0), CREAM if band % 2 else BLUE, 0.01, Vector3(0, 0, side * 24.0))
			1: # two socks that are not a pair
				for k in 2:
					var c: Color = paint if k == 0 else YELLOW
					var sx := x - 0.07 + 0.14 * k
					for band in 4:
						hung.box("cloth", Vector3(0.075, 0.05, 0.03), Vector3(sx, -0.05 - band * 0.047, 0), c if band % 2 == 0 else CREAM, 0.01)
					hung.box("cloth", Vector3(0.125, 0.055, 0.032), Vector3(sx + 0.026, -0.235, 0), c, 0.02)
			2: # long johns with anchors, well, dots
				hung.box("cloth", Vector3(0.23, 0.13, 0.04), Vector3(x, -0.09, 0), PINK, 0.02)
				for side: float in [-1.0, 1.0]:
					hung.box("cloth", Vector3(0.1, 0.13, 0.038), Vector3(x + side * 0.065, -0.19, 0), PINK, 0.016, Vector3(0, 0, side * 4.0))
					hung.box("cloth", Vector3(0.108, 0.02, 0.042), Vector3(x + side * 0.07, -0.25, 0), CREAM, 0.006, Vector3(0, 0, side * 4.0))
				for k in 5:
					hung.ball("cloth", 0.014, Vector3(x - 0.08 + k * 0.04, -0.07 - 0.035 * (k % 2), 0.021), RED, Vector3(1, 1, 0.3), 8)
	hung.commit(washing)
