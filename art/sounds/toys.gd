extends "res://art/sounds/gen.gd"
## The house things burglars mess with (gameplay/gadget.gd): toilet, washer, piano, harp, television, and what pizza does.

func _init() -> void:
	var only := OS.get_cmdline_user_args()
	for nm: String in ["flush", "washer", "piano_note", "harp", "tv_babble", "burp"]:
		if only.is_empty() or nm in only:
			rng.seed = hash(nm)
			call("mk_" + nm)
	quit()

func mk_flush() -> void: # a lever, a rush of water, and a long gurgle down the pipe
	begin(4.6)
	mix(modal(0.16, [[520, 0.7, 40], [1180, 0.4, 60]]), 0.0, 0.7)
	mix(hiss(3.0, 500, 1500, 0.7, 0, 0.18, 0.7, true), 0.12, 1.1); mix(hiss(2.2, 1900, 900, 0.8, 1, 0.2, 1.2), 0.2, 0.6)
	for i in 46:
		var t := 1.0 + 2.7 * pow(rng.randf(), 0.8); var f := rng.randf_range(170, 420) * (1.3 - t * 0.12)
		mix(tone(0.09, f, f * rng.randf_range(1.3, 1.9), [1.0, 0.2], 0.01, 16.0), t, 0.42)
	for i in 5: mix(tone(0.2, 120 + i * 14, 260 + i * 22, [1.0, 0.4, 0.15], 0.02, 7.0), 3.05 + i * 0.2, 0.6 - i * 0.08)
	room(0.12, 0.4); save("flush", -17, 0.002, 0.4)

func mk_washer() -> void: # one turn of the drum: rumble, slosh, and the sock with a coin in it
	begin(2.2)
	mix(tone(2.1, 58, 58, [1.0, 0.7, 0.4, 0.25], 0.15, 0.25, 6.0, 0.03), 0.0, 0.7); mix(hiss(2.1, 300, 420, 0.7, 0, 0.2, 0.3), 0.0, 0.5)
	for t: float in [0.0, 0.5, 0.99, 1.49]: mix(modal(0.2, [[92, 1.0, 20], [205, 0.5, 30]]), t + 0.1, 1.0); mix(hiss(0.34, 700, 1500, 0.9, 1, 0.1, 6.0, true), t + 0.2, 0.35)
	for t: float in [0.31, 1.32]: mix(modal(0.1, [[2300, 0.4, 60], [3900, 0.2, 80]]), t, 0.25)
	save("washer", -21, 0.12, 0.2)

func mk_piano_note() -> void: # middle C; the game plays it higher for the other notes
	begin(1.5)
	for d: float in [-0.6, 0.0, 0.7]:
		mix(tone(1.45, hz(60) + d, hz(60) + d, [1.0, 0.55, 0.3, 0.2, 0.12, 0.07, 0.04], 0.003, 2.6), 0.0, 0.34)
	mix(modal(0.06, [[180, 0.6, 90], [900, 0.2, 120]]), 0.0, 0.5); mix(hiss(0.02, 3200, 1500, 0.8, 1, 0.0006, 170), 0.0, 0.25)
	room(0.14, 0.4); save("piano_note", -17, 0.001, 0.25)

func mk_harp() -> void:
	begin(2.4)
	for i in 14: mix(string_pluck(hz([60, 62, 64, 67, 69, 72, 74, 76, 79, 81, 84, 86, 88, 91][i]), 1.4, 0.5, 2.0), i * 0.052, 0.5)
	room(0.2, 0.6); save("harp", -18, 0.001, 0.4)

func mk_tv_babble() -> void: # a man far away gets very excited about a fish
	begin(2.9)
	var t := 0.05
	while t < 2.5:
		var long := rng.randf_range(0.08, 0.2); var f := rng.randf_range(125, 175) * (1.0 + 0.3 * smoothstep(1.2, 2.3, t))
		mix(reed(long, [[0, f], [long, f * rng.randf_range(0.85, 1.2)]], [[0, 700], [long * 0.4, rng.randf_range(900, 2100)], [long, 700]], 3.0, [[0, 0], [0.02, 1.0], [long * 0.7, 0.8], [long, 0]]), t, 0.6)
		t += long + (0.02 if rng.randf() < 0.75 else 0.16)
	mix(hiss(2.8, 3000, 3000, 0.7, 1, 0.1, 0.1), 0.0, 0.05)
	save("tv_babble", -24, 0.02, 0.1)

func mk_burp() -> void:
	begin(1.0)
	mix(reed(0.85, [[0, 78], [0.25, 104], [0.6, 84], [0.85, 62]], [[0, 300], [0.2, 950], [0.5, 640], [0.85, 260]], 2.6, [[0, 0], [0.05, 1.0], [0.55, 0.85], [0.85, 0]], 0.0, 0.0, 0.75), 0.0, 1.0)
	room(0.1, 0.4); save("burp", -15, 0.004, 0.1)
