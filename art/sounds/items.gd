extends "res://art/sounds/gen.gd"
## What every stolen item sounds like: picked up ("lift"), put down ("set") and bumped or dropped ("hit").
## Run: godot --headless --path . --script res://art/sounds/items.gd -- vase teddy

const LEVEL := {"lift": -21.0, "set": -20.0, "hit": -16.5}
## How hard each of them is, for the strength of the knock.
const FORCE := {"lift": 0.35, "set": 0.65, "hit": 1.0}

func names() -> Array:
	return ["lamp", "vase", "clock", "globe", "teddy", "trophy", "radio", "plant", "duck", "gnome", "gumball", "flamingo", "toilet", "fishbowl", "goose", "snowglobe", "cuckoo", "gherkin", "phone", "couch", "piano", "fish"]

func _init() -> void:
	var only := OS.get_cmdline_user_args()
	for nm: String in names():
		if only.is_empty() or nm in only:
			for what: String in ["lift", "set", "hit"]:
				rng.seed = hash(nm + what)
				call("of_" + nm, what, FORCE[what])
				save("item_%s_%s" % [nm, what], LEVEL[what], 0.001, 0.06)
	quit()

# --- what things are made of. "s" is how small it is: higher is smaller. ---

func wooden(t: float, s := 1.0, amp := 1.0) -> void:
	mix(modal(0.26, [[190 * s, 1.0, 32], [415 * s, 0.6, 42], [760 * s, 0.35, 58], [1310 * s, 0.14, 90]]), t, amp)
	mix(hiss(0.04, 1700, 500, 0.7, 0, 0.0008, 100), t, amp * 0.7)
func china(t: float, s := 1.0, amp := 1.0) -> void:
	mix(modal(0.5, [[1180 * s, 0.8, 15], [2140 * s, 0.6, 19], [3370 * s, 0.4, 26], [4890 * s, 0.22, 36], [640 * s, 0.5, 40]]), t, amp * 0.7)
	mix(hiss(0.02, 5200, 2600, 0.8, 1, 0.0005, 160), t, amp * 0.7)
func glassy(t: float, s := 1.0, amp := 1.0) -> void:
	mix(modal(0.75, [[1720 * s, 0.7, 8], [2930 * s, 0.55, 10], [4410 * s, 0.35, 14], [6150 * s, 0.15, 22]]), t, amp * 0.6)
	mix(hiss(0.012, 7000, 4000, 0.8, 1, 0.0004, 220), t, amp * 0.5)
func metallic(t: float, s := 1.0, amp := 1.0, ring := 5.0) -> void:
	mix(modal(0.9, [[620 * s, 0.8, ring], [1493 * s, 0.6, ring * 1.4], [2570 * s, 0.4, ring * 2.0], [3920 * s, 0.25, ring * 3.0], [5310 * s, 0.1, ring * 5.0]]), t, amp * 0.6)
	mix(hiss(0.015, 6000, 3000, 0.8, 1, 0.0004, 200), t, amp * 0.5)
func stony(t: float, s := 1.0, amp := 1.0) -> void:
	mix(modal(0.16, [[340 * s, 1.0, 55], [810 * s, 0.6, 70], [1530 * s, 0.35, 95], [2480 * s, 0.2, 130]]), t, amp)
	mix(hiss(0.05, 2600, 900, 0.7, 0, 0.0006, 75), t, amp * 0.9)
func hollow(t: float, s := 1.0, amp := 1.0) -> void: # plastic
	mix(modal(0.2, [[430 * s, 1.0, 34], [690 * s, 0.7, 40], [1240 * s, 0.3, 60]]), t, amp)
	mix(hiss(0.03, 3200, 1500, 0.9, 1, 0.0006, 120), t, amp * 0.6)
func soft(t: float, amp := 1.0) -> void: # cloth and stuffing
	mix(hiss(0.2, 520, 180, 0.7, 0, 0.012, 20), t, amp * 1.4)
	mix(hiss(0.13, 2200, 900, 0.6, 1, 0.015, 30), t + 0.01, amp * 0.25)
	mix(tone(0.12, 130, 70, [1.0, 0.2], 0.008, 22), t, amp * 0.6)
func water(t: float, amp := 1.0, drops := 5) -> void:
	mix(hiss(0.42, 420, 1300, 2.4, 1, 0, 0, true), t, amp * 0.7)
	for i in drops: # each bubble goes up at the end
		var f := rng.randf_range(420, 1050)
		mix(tone(0.07, f, f * rng.randf_range(1.5, 2.1), [1.0, 0.1], 0.006, 28), t + 0.05 + rng.randf() * 0.32, amp * rng.randf_range(0.25, 0.6))
func leaves(t: float, amp := 1.0) -> void:
	for i in 7: mix(hiss(0.05, rng.randf_range(3500, 6500), 3000, 1.0, 1, 0.006, 55), t + i * 0.022 + rng.randf() * 0.012, amp * rng.randf_range(0.2, 0.5))

# --- the items ---

func of_lamp(what: String, f: float) -> void: # china foot, and the little chain that swings
	begin(0.75)
	china(0.02, 0.72, f)
	for i in (3 if what == "lift" else 5): metallic(0.09 + i * 0.055 + rng.randf() * 0.02, 3.2 + rng.randf() * 0.5, 0.22 * f * pow(0.8, i), 22.0)
	if what == "hit": mix(modal(0.4, [[2900, 0.4, 16], [2935, 0.4, 16]]), 0.05, 0.5) # the bulb
func of_vase(what: String, f: float) -> void:
	begin(0.75)
	china(0.01, 0.8, f)
	mix(modal(0.6, [[455, 0.6, 9], [462, 0.5, 9]]), 0.01, 0.6 * f) # it is empty inside
	if what != "lift":
		for i in 4: china(0.1 + 0.075 * i * (1.0 - i * 0.08), 1.25 + i * 0.03, f * 0.4 * pow(0.62, i)) # rattles round on its foot
func of_clock(what: String, f: float) -> void:
	begin(1.0)
	wooden(0.01, 1.0, f)
	for i in 2: mix(modal(0.05, [[2600 + i * 500, 0.6, 130], [4100, 0.3, 160]]), 0.12 + i * 0.16, 0.5)
	mix(bell(hz(79), 0.85, 6.0), 0.03, {"lift": 0.08, "set": 0.16, "hit": 0.5}[what])
	if what == "hit": mix(bell(hz(74), 0.7, 6.5), 0.16, 0.35)
func of_globe(what: String, f: float) -> void: # it always spins a bit
	begin(0.85)
	wooden(0.01, 1.2, f)
	metallic(0.02, 1.9, f * 0.25, 14.0)
	var t := 0.05
	for i in (9 if what == "hit" else 6):
		mix(modal(0.04, [[1500, 0.5, 130], [2350, 0.4, 150]]), t, 0.32 * pow(0.9, i))
		t += 0.04 + i * 0.011
func of_teddy(what: String, f: float) -> void:
	begin(0.8)
	soft(0.0, f)
	if what == "lift": # a small squeeze
		mix(reed(0.24, [[0, 520], [0.1, 700], [0.24, 610]], [[0, 1400], [0.24, 1000]], 1.6, [[0, 0], [0.03, 0.4], [0.17, 0.3], [0.24, 0]]), 0.05, 0.3)
	elif what == "hit": # the growler in the tummy
		mix(reed(0.5, [[0, 240], [0.15, 290], [0.5, 170]], [[0, 500], [0.15, 1100], [0.5, 420]], 2.5, [[0, 0], [0.06, 0.6], [0.32, 0.45], [0.5, 0]], 7.0, 0.03, 0.25), 0.1, 0.5)
func of_trophy(what: String, f: float) -> void:
	begin(1.1)
	metallic(0.01, 1.05, f, {"lift": 9.0, "set": 6.0, "hit": 3.2}[what])
	if what != "lift": stony(0.0, 0.8, f * 0.6)
	if what == "hit": metallic(0.13, 1.4, 0.5, 5.0)
func of_radio(what: String, f: float) -> void: # between two stations
	begin(0.8)
	wooden(0.01, 1.15, f * 0.8)
	hollow(0.015, 1.0, f * 0.4)
	mix(hiss(0.4 if what != "set" else 0.16, 2100, 3400, 1.1, 1, 0.01, 7), 0.07, 0.32)
	mix(toot(0.32, [[0, 700], [0.12, 1900], [0.2, 1150], [0.32, 1500]], [[0, 0], [0.03, 0.3], [0.26, 0.25], [0.32, 0]]), 0.09, 0.3 if what != "set" else 0.0)
func of_plant(what: String, f: float) -> void: # a clay pot, and earth that trickles
	begin(0.6)
	stony(0.01, 1.35, f * 0.8)
	mix(modal(0.25, [[720, 0.7, 22], [1290, 0.4, 32]]), 0.01, f * 0.8)
	for i in (12 if what == "hit" else 5): mix(hiss(0.012, rng.randf_range(2500, 5500), 2000, 1.5, 1, 0.001, 180), 0.1 + rng.randf() * 0.32, 0.3)
	leaves(0.03, 0.3)
func of_duck(what: String, f: float) -> void: # wood, but it is still a duck
	begin(0.7)
	wooden(0.01, 1.75, f)
	mix(modal(0.12, [[880, 0.8, 40], [1420, 0.4, 60]]), 0.012, f * 0.6)
	var quacks: int = {"lift": 1, "set": 0, "hit": 2}[what]
	for i in quacks:
		mix(reed(0.17, [[0, 300], [0.05, 390], [0.17, 270]], [[0, 900], [0.05, 2300], [0.17, 1000]], 4.0, [[0, 0], [0.015, 0.8], [0.1, 0.6], [0.17, 0]], 0, 0, 0.35), 0.09 + i * 0.2, 0.55 - i * 0.12)
func of_gnome(what: String, f: float) -> void:
	begin(0.55)
	stony(0.01, 0.72, f * 1.2)
	mix(tone(0.12, 120, 75, [1.0, 0.3], 0.002, 24), 0.01, f * 0.7)
	if what != "lift": stony(0.11, 0.9, f * 0.35)
	mix(hiss(0.1, 3000, 1800, 1.0, 1, 0.01, 30), 0.04, 0.2 * f) # grit under his boots
func of_gumball(what: String, f: float) -> void:
	begin(1.0)
	glassy(0.01, 0.72, f * 0.6)
	metallic(0.01, 0.8, f * 0.4, 12.0)
	var balls: int = {"lift": 13, "set": 16, "hit": 34}[what]
	for i in balls:
		var t := pow(rng.randf(), 1.6) * (0.75 if what == "hit" else 0.4) + 0.03
		var p := rng.randf_range(0.85, 1.3)
		mix(modal(0.05, [[1850 * p, 0.6, 95], [3100 * p, 0.35, 120], [980 * p, 0.3, 90]]), t, 0.5 * (1.0 - t) * rng.randf_range(0.4, 1.0))
func of_flamingo(what: String, f: float) -> void: # hollow plastic on two bendy legs
	begin(0.85)
	hollow(0.01, 0.9, f)
	var f0: float = {"lift": 210.0, "set": 170.0, "hit": 140.0}[what]
	mix(tone(0.65, f0, f0 * 1.12, [1.0, 0.5, 0.4, 0.2, 0.1], 0.003, 6.0, 15.0, 0.22), 0.02, 0.3 + 0.3 * f)
func of_toilet(what: String, f: float) -> void:
	begin(1.35 if what == "hit" else 0.8)
	china(0.01, 0.5, f)
	stony(0.01, 0.8, f * 0.5)
	if what == "lift": water(0.1, 0.35, 3)
	elif what == "set": # the lid claps
		china(0.14, 0.66, 0.35); china(0.2, 0.68, 0.16)
	else: # and it flushes
		mix(hiss(1.1, 500, 1700, 1.0, 1, 0, 0, true), 0.15, 0.7)
		for i in 9: mix(tone(0.09, 200 + i * 14, 330 + i * 10, [1.0, 0.3], 0.008, 22), 0.55 + i * 0.075, 0.4)
func of_fishbowl(what: String, f: float) -> void:
	begin(0.85)
	glassy(0.01, 0.62, f * 0.55)
	water(0.04, 0.5 + 0.6 * f, {"lift": 4, "set": 5, "hit": 11}[what])
func of_goose(what: String, f: float) -> void: # a china goose that takes it personally
	begin(0.8)
	china(0.01, 0.9, f)
	wooden(0.0, 1.3, f * 0.5)
	if what == "lift": metallic(0.12, 3.6, 0.2, 24.0); metallic(0.18, 3.8, 0.14, 24.0) # the pull chain
	if what == "hit":
		mix(reed(0.32, [[0, 330], [0.07, 470], [0.32, 390]], [[0, 800], [0.08, 2000], [0.32, 900]], 3.0, [[0, 0], [0.02, 0.8], [0.22, 0.6], [0.32, 0]], 0, 0, 0.2), 0.12, 0.5)
func of_snowglobe(what: String, f: float) -> void:
	begin(1.1)
	glassy(0.01, 0.85, f * 0.6)
	wooden(0.0, 1.1, f * 0.5)
	water(0.03, 0.35 * f + 0.15, 3)
	var notes := [84, 88, 91, 96, 95, 91]
	for i in {"lift": 4, "set": 2, "hit": 6}[what]: mix(bell(hz(notes[i]), 0.55, 9.0), 0.1 + i * 0.085, 0.24)
func of_cuckoo(what: String, f: float) -> void:
	begin(1.0)
	wooden(0.01, 1.35, f)
	mix(modal(0.05, [[2300, 0.5, 120], [3600, 0.3, 150]]), 0.09, 0.4)
	if what == "hit":
		for n: Array in [[0.16, 79, 0.5], [0.44, 75, 0.55]]:
			mix(toot(0.24, [[0, hz(n[1]) * 1.03], [0.05, hz(n[1])], [0.24, hz(n[1])]], [[0, 0], [0.03, 0.6], [0.17, 0.5], [0.24, 0]]), n[0], n[2])
	else: # the chains
		for i in 4: metallic(0.1 + i * 0.05, 3.0 + rng.randf(), 0.14, 26.0)
func of_gherkin(what: String, f: float) -> void: # a jar, brine, and something large that turns over
	begin(0.85)
	glassy(0.01, 0.54, f * 0.6)
	water(0.05, 0.3 + 0.35 * f, 3)
	mix(tone(0.2, 170, 95, [1.0, 0.4, 0.2], 0.012, 13), 0.12, 0.45 + 0.4 * f)
	mix(hiss(0.14, 900, 380, 2.0, 1, 0.01, 22), 0.13, 0.5)
func of_phone(what: String, f: float) -> void:
	begin(1.0)
	hollow(0.01, 0.8, f)
	if what != "lift": hollow(0.085, 1.1, f * 0.5) # the horn hops on its hook
	var ding: float = {"lift": 0.14, "set": 0.3, "hit": 0.75}[what]
	mix(bell(1320, 0.9, 5.5), 0.02, ding); mix(bell(1568, 0.8, 6.0), 0.035, ding * 0.7)
func of_couch(what: String, f: float) -> void:
	begin(0.95)
	soft(0.0, 0.7 + 0.6 * f)
	wooden(0.02, 0.6, f * 0.5)
	var p: float = {"lift": 360.0, "set": 270.0, "hit": 320.0}[what]
	mix(tone(0.6, p, p * (1.5 if what == "lift" else 0.85), [1.0, 0.45, 0.3, 0.12], 0.004, 6.0, 15.0, 0.5), 0.06, 0.34)
func of_piano(what: String, f: float) -> void: # nobody can move one without the strings joining in
	begin(1.5)
	wooden(0.0, 0.55, f * 1.1)
	mix(tone(0.25, 120, 58, [1.0, 0.3], 0.003, 14), 0.0, f)
	var strings: Array = {"lift": [48, 55], "set": [43, 50, 58], "hit": [36, 43, 49, 54, 61]}[what]
	for i in strings.size(): mix(string_pluck(hz(strings[i]), 1.4, 0.45, 3.0), 0.03 + i * 0.02, 0.3)
func of_fish(what: String, f: float) -> void: # flap, flap, on a wooden board
	begin(0.8)
	wooden(0.0, 1.25, f * 0.8)
	for i in {"lift": 2, "set": 1, "hit": 5}[what]:
		mix(hiss(0.07, 1500, 380, 1.0, 0, 0.002, 45), 0.09 + i * 0.105, 0.9 - i * 0.12)
		mix(tone(0.06, 230, 120, [1.0, 0.4], 0.003, 35), 0.09 + i * 0.105, 0.5 - i * 0.06)
	if what == "hit": hollow(0.05, 1.5, 0.3)
