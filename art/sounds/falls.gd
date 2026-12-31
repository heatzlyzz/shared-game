extends "res://art/sounds/gary.gd"
## Somebody falls out of a tree, and the owl who had to watch.
## Run: godot --headless --path . --script res://art/sounds/falls.gd

func names() -> Array:
	return ["ouches", "owls"]

func mk_ouches() -> void:
	var all := [[["au", .26, 7, -1]], [["o", .07, 2], ["ho", .09, 5], ["ho", .2, 4, -4]], [["hmmf", .01, 1], ["ai", .24, 6, 0]]]
	for i in 3: _take("ouch_%d" % (i + 1), all[i], 165.0, 1.08, 0.3, 1.0, -21)

func mk_owls() -> void:
	var all := [[["hu", .1, 5], [" hu", .16, 7], ["huuu", .5, 8, 4]], [["hu", .24, 3, 9], [" hu", .08, 8], ["hu", .08, 8], ["huu", .36, 9, 3]]]
	for i in 2: _take("owl_%d" % (i + 1), all[i], 270.0, 0.95, 0.5, 1.0, -22)
