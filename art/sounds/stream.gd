extends "res://art/sounds/funny.gd"
## What the viewers of a stream can do to you: an old phone, and hiccups.

func names() -> Array:
	return ["phone", "hiccups"]

func mk_phone() -> void: # two brass bells and a little hammer
	begin(1.5)
	for i in 26:
		mix(bell(1480.0 if i % 2 == 0 else 1865.0, 0.5, 9.0), 0.02 + i * 0.038, 0.5, -0.1 if i % 2 == 0 else 0.1)
	room(0.12)
	save("phone", -15.0)

func mk_hiccups() -> void:
	var n := 0
	for word: Array in [["hi", 0.07, 5, 13], ["ha", 0.06, 3, 12], ["hu", 0.08, 7, 16]]:
		n += 1
		begin(0.45)
		mix(tail(speak([word], 190.0, 1.12, 0.0, 1.25)), 0.0)
		save("hiccup_%d" % n, -16.0)
