@tool
extends "res://world/lib/piece.gd"
## Steel filing cabinet, 0.48 wide and 1.05 tall. Nothing on top. The middle drawer never quite shuts.

@export var color := Color("6d7f6c")


func _build() -> void:
	kit.box("paint", Vector3(0.45, 1.0, 0.52), Vector3(0, 0.535, 0.275), color.darkened(0.45), 0.004)
	for s: float in [-1.0, 1.0]:
		kit.box("paint", Vector3(0.02, 1.03, 0.555), Vector3(s * 0.23, 0.525, 0.2775), color, 0.006)
		for y: float in [0.06, 0.99]:
			kit.cylinder("metal", 0.008, 0.007, 0.004, Vector3(s * 0.23, y, 0.555), Color("9b9f98"), 8, Vector3(90, 0, 0))
	kit.box("paint", Vector3(0.48, 0.03, 0.56), Vector3(0, 1.035, 0.28), color, 0.008)
	kit.box("paint", Vector3(0.47, 0.045, 0.53), Vector3(0, 0.0225, 0.275), color.darkened(0.35), 0.005)
	for i in 3:
		var y := 0.205 + i * 0.327
		var out := 0.012 if i == 1 else 0.0
		kit.box("paint", Vector3(0.43, 0.312, 0.022), Vector3(0, y, 0.55 + out), color, 0.008)
		kit.box("paint", Vector3(0.36, 0.244, 0.006), Vector3(0, y, 0.5615 + out), color.lightened(0.08), 0.004)
		# A cupped pull with two screws.
		kit.box("metal", Vector3(0.15, 0.012, 0.024), Vector3(0, y + 0.01, 0.573 + out), BRASS, 0.004)
		kit.box("metal", Vector3(0.15, 0.036, 0.005), Vector3(0, y - 0.01, 0.5835 + out), BRASS, 0.002, Vector3(12, 0, 0))
		for s: float in [-1.0, 1.0]:
			kit.ball("metal", 0.005, Vector3(s * 0.085, y + 0.006, 0.566 + out), BRASS, Vector3(1, 1, 0.5), 8)
		kit.box("metal", Vector3(0.13, 0.054, 0.006), Vector3(0, y + 0.078, 0.566 + out), BRASS, 0.002)
		kit.box("paper", Vector3(0.108, 0.036, 0.002), Vector3(0, y + 0.078, 0.57 + out), CREAM, 0.0)
		for line in 2:
			kit.box("paper", Vector3([0.07, 0.05, 0.082][i] - line * 0.02, 0.005, 0.001), Vector3(-0.004, y + 0.085 - line * 0.013, 0.5715 + out), Color("3b3630"), 0.0)
	# One sheet got caught in the middle drawer, and a lock that nobody has the key of.
	kit.box("paper", Vector3(0.12, 0.07, 0.002), Vector3(0.12, 0.365, 0.578), Color("efe6c8"), 0.0, Vector3(6, 0, 7))
	kit.cylinder("metal", 0.013, 0.012, 0.007, Vector3(0.18, 0.975, 0.562), Color("b9bcb4"), 14, Vector3(90, 0, 0))
	kit.box("paint", Vector3(0.003, 0.012, 0.002), Vector3(0.18, 0.975, 0.57), Color("2b2a2c"), 0.0)
