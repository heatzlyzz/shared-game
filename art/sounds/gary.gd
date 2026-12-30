extends "res://art/sounds/funny.gd"
## Grabby Gary, and the voices of things that should not have one.
## Run: godot --headless --path . --script res://art/sounds/gary.gd

func names() -> Array:
	return ["gary", "giggles", "songs"]

func _take(nm: String, words: Array, base: float, throat: float, tremble: float, speed: float, level: float) -> void:
	var g := speak(words, base, throat, tremble, speed, 1.1, 0.12)
	begin(g.size() / 44100.0 + 0.12)
	mix(g, 0.01)
	room(0.1, 0.4)
	save(nm, level, 0.004, 0.05)

func mk_gary() -> void:
	var snickers := [[["hi", .06, 3], ["hi", .06, 5], ["hi", .06, 4], ["hi", .06, 6], ["hyo", .22, 8, 2]], [["mwa", .16, -2, 1], ["ha", .1, 2], ["ha", .1, 3], ["ha", .2, 4, -2]], [["o", .12, 1], ["ho", .1, 4], ["ho", .1, 6], ["ho", .24, 9, 3]]]
	for i in 3: _take("gary_snicker_%d" % (i + 1), snickers[i], 132.0, 1.02, 0.2, 1.05, -21)
	var screams := [[["wA", .1, 8], ["A", .75, 16, 19]], [["i", .1, 12], ["ya", .2, 17, 14], ["ya", .2, 18, 15], ["ya", .3, 19, 8]], [["wo", .12, 5], ["wo", .12, 9], ["wo", .5, 14, 18]]]
	for i in 3: _take("gary_scream_%d" % (i + 1), screams[i], 150.0, 1.1, 0.7, 1.0, -16)

func mk_giggles() -> void:
	var all := [[["hi", .05, 0], ["hi", .05, 3], ["hi", .05, 1], ["hi", .1, 5, 2]], [["ni", .06, 4], ["hi", .05, 6], ["hi", .05, 5], ["hu", .12, 2, 6]], [["i", .08, 2, 7], ["hi", .05, 5], ["hi", .05, 7], ["hi", .12, 9, 4]]]
	for i in 3: _take("giggle_%d" % (i + 1), all[i], 420.0, 1.45, 0.3, 1.15, -23)

func mk_songs() -> void: # la la la, out of a tiny speaker
	var all := [[["la", .2, 0], ["la", .2, 4], ["la", .2, 7], ["la", .5, 12, 12]], [["du", .15, 7], ["bi", .15, 5], ["du", .15, 4], ["ba", .15, 2], ["da", .55, 0, 0]], [["o", .3, 5], ["le", .16, 9], ["la", .16, 7], ["le", .16, 9], ["o", .55, 12, 5]]]
	for i in 3: _take("item_song_%d" % (i + 1), all[i], 235.0, 1.2, 0.6, 0.95, -17)
