@tool
extends "res://world/lib/piece.gd"
## Wicker laundry basket with towels spilling out.


func _build() -> void:
	var cane := Color("c0935a")
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.165, 0), Vector2(0.176, 0.02), Vector2(0.196, 0.3), Vector2(0.208, 0.49), Vector2(0.196, 0.49), Vector2(0.186, 0.4), Vector2(0, 0.4)]), Vector3.ZERO, Color("8a6539"), 32)
	# woven canes: every row goes in and out the other way
	var posts := 20
	for row in 17:
		var y := 0.03 + row * 0.0275
		var r := 0.178 + y * 0.064
		for k in posts:
			var a := TAU * k / posts
			var b := TAU * (k + 1) / posts
			var out := 0.009 if (k + row) % 2 == 0 else -0.001
			var next := 0.009 if (k + 1 + row) % 2 == 0 else -0.001
			kit.rod("wood", Vector3(cos(a) * (r + out), y, sin(a) * (r + out)), Vector3(cos(b) * (r + next), y, sin(b) * (r + next)), 0.0125, cane.lightened(0.1 * ((row + k) % 3)), 6)
	for k in 28: # a rolled rim
		var a := TAU * k / 28.0
		var b := TAU * (k + 1) / 28.0
		kit.rod("wood", Vector3(cos(a) * 0.212, 0.502 if k % 2 else 0.512, sin(a) * 0.212), Vector3(cos(b) * 0.212, 0.512 if k % 2 else 0.502, sin(b) * 0.212), 0.017, cane.darkened(0.06 * (k % 2)), 8)
	for s: float in [-1.0, 1.0]: # handles
		for k in 6:
			var a := PI * k / 6.0
			var b := PI * (k + 1) / 6.0
			kit.rod("wood", Vector3(s * (0.215 + sin(a) * 0.045), 0.42 + sin(a) * 0.02, cos(a) * 0.06), Vector3(s * (0.215 + sin(b) * 0.045), 0.42 + sin(b) * 0.02, cos(b) * 0.06), 0.011, cane.darkened(0.12), 8)
	# crumpled washing, a towel over the edge and one odd sock
	for lump: Array in [[-0.07, 0.49, 0.04, 0.11, "f2ead8"], [0.08, 0.5, -0.05, 0.1, "d8664a"], [-0.03, 0.51, -0.09, 0.09, "e8b84a"], [0.05, 0.53, 0.07, 0.08, "f2ead8"], [0.0, 0.56, -0.01, 0.07, "5f9ab0"]]:
		var size: float = lump[3]
		kit.ball("fabric", size, Vector3(lump[0], lump[1], lump[2]), Color(lump[4]), Vector3(1.15, 0.6, 1.0), 20)
		for k in 3: # folds
			var a: float = k * 2.1 + size * 40.0
			kit.rod("fabric", Vector3(lump[0], lump[1] + size * 0.56, lump[2]), Vector3(lump[0] + cos(a) * size * 0.95, lump[1] + size * 0.3, lump[2] + sin(a) * size * 0.8), size * 0.16, Color(lump[4]).darkened(0.06), 8, size * 0.09)
	kit.box("fabric", Vector3(0.15, 0.02, 0.12), Vector3(0.0, 0.53, 0.175), Color("5f9ab0"), 0.008, Vector3(8, 0, 0))
	kit.box("fabric", Vector3(0.15, 0.2, 0.016), Vector3(0.0, 0.435, 0.238), Color("5f9ab0"), 0.007, Vector3(-4, 0, 0))
	for y: float in [0.36, 0.385]:
		kit.box("fabric", Vector3(0.152, 0.012, 0.018), Vector3(0.0, y, 0.242), CREAM, 0.003, Vector3(-4, 0, 0))
	kit.box("fabric", Vector3(0.05, 0.13, 0.02), Vector3(-0.155, 0.47, 0.17), Color("d8453e"), 0.009, Vector3(0, -40, 6))
	kit.box("fabric", Vector3(0.09, 0.045, 0.022), Vector3(-0.165, 0.415, 0.185), Color("d8453e"), 0.01, Vector3(0, -40, 0))
