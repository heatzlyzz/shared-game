@tool
extends "res://world/lib/joke.gd"
## Admiral Crackers sleeps with one eye open. Unfortunately it is the one under the patch.


func _build() -> void:
	kit.lathe("wood", PackedVector2Array([Vector2(0, 0), Vector2(0.24, 0), Vector2(0.25, 0.03), Vector2(0.2, 0.06), Vector2(0.06, 0.09), Vector2(0.03, 0.16), Vector2(0.028, 1.1), Vector2(0, 1.1)]), Vector3.ZERO, WALNUT, 24)
	kit.rod("wood", Vector3(-0.3, 1.1, 0), Vector3(0.3, 1.1, 0), 0.026, OAK, 12)
	for side: float in [-1.0, 1.0]:
		kit.ball("wood", 0.038, Vector3(side * 0.31, 1.1, 0), WALNUT, Vector3.ONE, 12)
		kit.lathe("metal", PackedVector2Array([Vector2(0, 0), Vector2(0.05, 0.005), Vector2(0.06, 0.06), Vector2(0.054, 0.06), Vector2(0.045, 0.012), Vector2(0, 0.01)]), Vector3(side * 0.25, 1.13, 0.03), BRASS, 18)
		for k in 7:
			kit.ball("cloth", 0.013, Vector3(side * 0.25 + 0.03 * cos(k * 2.4), 1.165 + 0.008 * (k % 2), 0.03 + 0.03 * sin(k * 2.4)), Color("c98a45"), Vector3(1.3, 0.6, 1), 6)
	var red := Color("d5402f")
	group(Vector3(0.0, 1.115, 0), Vector3(-7, -14, 5), 1.0, func():
		# tail feathers
		for i in 5:
			kit.leaf(0.42 - 0.03 * absf(i - 2), 0.07, 0.03, Vector3((i - 2) * 0.022, 0.05, -0.07), [BLUE, red, YELLOW, red, BLUE][i], Vector3(-74, 180 + (i - 2) * 7, 0))
		kit.lathe("cloth", PackedVector2Array([Vector2(0, 0), Vector2(0.075, 0.015), Vector2(0.115, 0.1), Vector2(0.11, 0.19), Vector2(0.085, 0.26), Vector2(0, 0.28)]), Vector3.ZERO, red, 20)
		kit.ball("cloth", 0.088, Vector3(0, 0.12, 0.045), YELLOW, Vector3(0.85, 1.25, 0.9), 16)
		# round, folded wings with rows of feathers
		for side: float in [-1.0, 1.0]:
			for row in 4:
				kit.box("cloth", Vector3(0.026, 0.085, 0.15 - row * 0.012), Vector3(side * (0.113 - 0.004 * row), 0.2 - row * 0.052, -0.015 - row * 0.012), [red.darkened(0.12), YELLOW, TEAL, BLUE][row], 0.012, Vector3(24, side * 5.0, side * -6.0))
			for toe: float in [-0.02, 0.012]:
				kit.rod("paint", Vector3(side * 0.045 + toe, 0.02, 0.02), Vector3(side * 0.045 + toe, -0.02, 0.028), 0.009, IRON, 6)
		# the head, tucked to one side
		group(Vector3(0.0, 0.27, 0.01), Vector3(14, 6, -12), 1.0, func():
			kit.ball("cloth", 0.094, Vector3(0, 0.04, 0), red, Vector3(1, 0.98, 1), 18)
			for side: float in [-1.0, 1.0]:
				kit.ball("paint", 0.046, Vector3(side * 0.047, 0.052, 0.052), Color("fbf3e2"), Vector3(1, 1.05, 0.72), 14)
			kit.box("paint", Vector3(0.05, 0.009, 0.012), Vector3(-0.048, 0.045, 0.087), IRON, 0.004, Vector3(0, -30, 8))
			kit.ball("leather", 0.036, Vector3(0.049, 0.055, 0.062), IRON, Vector3(1, 1.05, 0.72), 14)
			kit.rod("leather", Vector3(0.05, 0.085, 0.07), Vector3(-0.055, 0.125, 0.045), 0.005, IRON, 6)
			kit.rod("leather", Vector3(0.075, 0.05, 0.065), Vector3(0.093, 0.03, -0.01), 0.005, IRON, 6)
			kit.ball("gloss", 0.034, Vector3(0, 0.026, 0.092), Color("33302f"), Vector3(0.8, 0.95, 1.15), 14)
			kit.ball("gloss", 0.02, Vector3(0, -0.005, 0.112), Color("33302f"), Vector3(0.7, 1.3, 0.8), 10)
			# the nightcap
			var last := Vector3(0, 0.1, -0.01)
			for k in 6:
				var next := Vector3(0.02 * k * k * 0.35, 0.115 + 0.032 * k - 0.0045 * k * k, -0.012 - 0.012 * k)
				kit.rod("cloth", last, next, 0.074 - 0.011 * k, BLUE if k % 2 == 0 else CREAM, 14, 0.063 - 0.011 * k)
				last = next
			kit.ball("fabric", 0.026, last, CREAM, Vector3.ONE, 10)
			kit.lathe("fabric", PackedVector2Array([Vector2(0.07, 0), Vector2(0.092, 0.012), Vector2(0.07, 0.028)]), Vector3(0, 0.092, -0.008), CREAM, 18)))
	kit.box("paper", Vector3(0.2, 0.13, 0.006), Vector3(0, 0.74, 0.036), Color("f7edd2"), 0.002, Vector3(0, 0, 4))
	words("DO NOT TEACH\nHIM NEW WORDS", Vector3(0, 0.74, 0.0405), 0.026, DARK_WOOD, Vector3(0, 0, 4))
	# yesterday's newspaper
	kit.lathe("paper", PackedVector2Array([Vector2(0, 0), Vector2(0.17, 0), Vector2(0.17, 0.004), Vector2(0, 0.005)]), Vector3(0, 0.06, 0.0), Color("e9dfc8"), 9)
