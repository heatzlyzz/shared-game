extends SceneTree
var SR := 44100
var L: PackedFloat32Array
var R: PackedFloat32Array
var wrap := false
var stereo := false
var rng := RandomNumberGenerator.new()

func begin(sec: float) -> void:
	SR = 44100; wrap = false; stereo = false
	L = PackedFloat32Array(); L.resize(int(sec * SR)); R = PackedFloat32Array()
func begin_loop(frames: int) -> void:
	SR = 32000; wrap = true; stereo = true
	L = PackedFloat32Array(); L.resize(frames); R = PackedFloat32Array(); R.resize(frames)

func mix(g: PackedFloat32Array, t: float, amp := 1.0, pan := 0.0) -> void:
	var n := L.size(); var s := int(t * SR)
	var gl := amp * (cos((pan + 1.0) * PI / 4.0) * 1.414 if stereo else 1.0)
	var gr := amp * sin((pan + 1.0) * PI / 4.0) * 1.414
	for i in g.size():
		var k := s + i
		if wrap: k = posmod(k, n)
		elif k >= n or k < 0: continue
		L[k] += g[i] * gl
		if stereo: R[k] += g[i] * gr

func tail(g: PackedFloat32Array, sec := 0.012) -> PackedFloat32Array:
	var m := mini(int(sec * SR), g.size())
	for i in m: g[g.size() - 1 - i] *= float(i) / m
	return g
func hz(m: float) -> float: return 440.0 * pow(2.0, (m - 69.0) / 12.0)

# harmonic tone; dec 0 = held
func tone(dur: float, f0: float, f1: float, harm: Array, atk := 0.004, dec := 6.0, vib := 0.0, vibd := 0.0) -> PackedFloat32Array:
	var n := int(dur * SR); var g := PackedFloat32Array(); g.resize(n)
	var ph := 0.0; var ratio := pow(f1 / f0, 1.0 / n); var f := f0
	for i in n:
		var t := float(i) / SR
		ph += TAU * f * (1.0 + vibd * sin(TAU * vib * t) * minf(1.0, t * 5.0)) / SR
		f *= ratio
		var v := 0.0
		for h in harm.size():
			var a: float = harm[h]
			if a != 0.0: v += a * sin(ph * (h + 1)) * (exp(-dec * h * 0.5 * t))
		g[i] = v * minf(1.0, t / atk) * exp(-dec * t)
	return tail(g)

func modal(dur: float, modes: Array) -> PackedFloat32Array: # [freq, amp, decay]
	var n := int(dur * SR); var g := PackedFloat32Array(); g.resize(n)
	for m: Array in modes:
		var w: float = TAU * m[0] / SR; var a: float = m[1]; var d: float = exp(-float(m[2]) / SR)
		for i in n:
			g[i] += a * sin(w * i); a *= d
	return tail(g)

# filtered noise. kind 0 low 1 band. hump: smooth swell; otherwise attack and decay
func hiss(dur: float, f0: float, f1: float, q: float, kind: int, atk := 0.002, dec := 20.0, hump := false) -> PackedFloat32Array:
	var n := int(dur * SR); var g := PackedFloat32Array(); g.resize(n)
	var a := 0.0; var b := 0.0; var k := 1.0 / q
	for i in n:
		var x := float(i) / n; var t := float(i) / SR
		var fc := f0 * pow(f1 / f0, sin(PI * x) if hump else x)
		var c := tan(PI * fc / SR)
		var v := rng.randf_range(-1, 1)
		var a1 := 1.0 / (1.0 + c * (c + k)); var v3 := v - b
		var v1 := a1 * a + c * a1 * v3; var v2 := b + c * v1
		a = 2.0 * v1 - a; b = 2.0 * v2 - b
		var e := pow(sin(PI * x), 2.0) if hump else minf(1.0, t / atk) * exp(-dec * t)
		g[i] = (v2 if kind == 0 else v1 * k) * e
	return tail(g)

func path(p: Array, t: float) -> float:
	if t <= p[0][0]: return p[0][1]
	for i in range(1, p.size()):
		if t < p[i][0]: return lerpf(p[i - 1][1], p[i][1], (t - p[i - 1][0]) / (p[i][0] - p[i - 1][0]))
	return p[-1][1]

# band-limited saw through a resonant low-pass: brass, wah, rooster
func reed(dur: float, fp: Array, cp: Array, q: float, ep: Array, vib := 0.0, vibd := 0.0, growl := 0.0) -> PackedFloat32Array:
	var n := int(dur * SR); var g := PackedFloat32Array(); g.resize(n)
	var ph := 0.5; var a := 0.0; var b := 0.0; var k := 1.0 / q
	var f := 0.0; var c := 0.0; var e := 0.0
	for i in n:
		var t := float(i) / SR
		if i % 8 == 0:
			f = path(fp, t) * (1.0 + vibd * sin(TAU * vib * t))
			c = tan(PI * minf(path(cp, t), SR * 0.4) / SR)
		e = path(ep, t)
		var dt := f / SR
		ph += dt
		if ph >= 1.0: ph -= 1.0
		var v := 2.0 * ph - 1.0
		if ph < dt: var u := ph / dt; v -= u + u - u * u - 1.0
		elif ph > 1.0 - dt: var u := (ph - 1.0) / dt; v -= u * u + u + u + 1.0
		v *= 1.0 - growl * (0.5 + 0.5 * sin(TAU * 38.0 * t))
		var a1 := 1.0 / (1.0 + c * (c + k)); var v3 := v - b
		var v1 := a1 * a + c * a1 * v3; var v2 := b + c * v1
		a = 2.0 * v1 - a; b = 2.0 * v2 - b
		g[i] = v2 * e
	return tail(g)

func string_pluck(f: float, dur: float, bright: float, damp: float) -> PackedFloat32Array:
	var n := int(dur * SR); var g := PackedFloat32Array(); g.resize(n)
	# loop delay = whole samples + averaging filter (0.5) + linear interpolation
	var want := SR / f - 0.5; var d := int(want); var fr := want - d
	var ring := PackedFloat32Array(); ring.resize(d + 1)
	var lp := 0.0; var mean := 0.0
	for i in d + 1:
		lp += bright * (rng.randf_range(-1, 1) - lp); ring[i] = lp; mean += lp / (d + 1)
	for i in d + 1: ring[i] -= mean
	var p := 0; var last := 0.0; var sz := d + 1; var fb := exp(-damp / f)
	for i in n:
		var older := ring[p]                    # d+1 samples ago
		var newer := ring[(p + 1) % sz]         # d samples ago
		var y := newer * (1.0 - fr) + older * fr
		var o := fb * 0.5 * (y + last); last = y
		ring[p] = o; p = (p + 1) % sz
		g[i] = o * minf(1.0, i / 40.0)
	return tail(g, 0.03)

func bell(f: float, dur: float, d := 5.0) -> PackedFloat32Array:
	return modal(dur, [[f, 1.0, d], [f * 2.0, 0.35, d * 1.6], [f * 3.01, 0.18, d * 2.5], [f * 5.4, 0.07, d * 5.0]])

func _comb(x: PackedFloat32Array, ms: float, fb: float, out: PackedFloat32Array) -> void:
	var d := int(ms * SR / 1000.0); var z := PackedFloat32Array(); z.resize(d)
	var p := 0; var lp := 0.0; var n := x.size()
	for r in (2 if wrap else 1):
		var last: bool = r == 1 or not wrap
		for i in n:
			var y := z[p]
			lp += 0.45 * (y - lp)
			z[p] = x[i] + lp * fb
			p += 1
			if p == d: p = 0
			if last: out[i] += y * 0.25
func room(wet: float, fb := 0.7) -> void:
	for ch in (2 if stereo else 1):
		var x := R if ch == 1 else L
		var out := PackedFloat32Array(); out.resize(x.size())
		for ms: float in ([31.3, 37.9, 42.1, 47.3] if ch == 1 else [29.7, 37.1, 41.1, 43.7]): _comb(x, ms, fb, out)
		for i in x.size(): x[i] += out[i] * wet
		if ch == 1: R = x
		else: L = x

func loud(x: PackedFloat32Array) -> float: # loudest 200 ms, bass counted less
	var w := mini(int(0.2 * SR), x.size()); var hop := maxi(1, w / 4); var hp := 0.0
	var c := 1.0 - exp(-TAU * 150.0 / SR); var acc := PackedFloat64Array(); acc.resize(x.size() + 1)
	for i in x.size():
		hp += c * (x[i] - hp); var y := x[i] - hp; acc[i + 1] = acc[i] + y * y
	var best := 0.0; var s := 0
	while s + w <= x.size(): best = maxf(best, (acc[s + w] - acc[s]) / w); s += hop
	return sqrt(best)

func save(nm: String, target_db: float, fin := 0.001, fout := 0.03) -> void:
	var chans: Array[PackedFloat32Array] = [L]
	if stereo: chans.append(R)
	var peak := 0.0; var ld := 0.0
	for x in chans:
		if wrap:
			var m := 0.0
			for v in x: m += v
			m /= x.size()
			for i in x.size(): x[i] -= m
		else:
			var lp := 0.0; var c := 1.0 - exp(-TAU * 25.0 / SR); var n := x.size()
			for i in n:
				lp += c * (x[i] - lp); x[i] -= lp
			var a := int(fin * SR); var z := int(fout * SR)
			for i in a: x[i] *= float(i) / a
			for i in z: x[n - 1 - i] *= smoothstep(0.0, 1.0, float(i) / z)
			# leave no leftover offset, without lifting the silent ends
			var m := 0.0
			for v in x: m += v
			m = m / n * 1.5
			for i in n:
				var u := float(i) / n; x[i] -= m * 4.0 * u * (1.0 - u)
		for v in x: peak = maxf(peak, absf(v))
		ld = maxf(ld, loud(x))
	var gain := db_to_linear(target_db) / ld
	var capped := gain * peak > 0.84
	if capped: gain = 0.84 / peak
	var nch := chans.size(); var frames := L.size(); var bytes := frames * nch * 2
	var f := FileAccess.open("res://world/sounds/%s.wav" % nm, FileAccess.WRITE)
	f.store_buffer("RIFF".to_ascii_buffer()); f.store_32(36 + bytes + (68 if wrap else 0)); f.store_buffer("WAVEfmt ".to_ascii_buffer())
	f.store_32(16); f.store_16(1); f.store_16(nch); f.store_32(SR); f.store_32(SR * nch * 2); f.store_16(nch * 2); f.store_16(16)
	if wrap:
		f.store_buffer("smpl".to_ascii_buffer()); f.store_32(60)
		for v in [0, 0, 1000000000 / SR, 60, 0, 0, 0, 1, 0, 0, 0, 0, frames - 1, 0, 0]: f.store_32(v)
	f.store_buffer("data".to_ascii_buffer()); f.store_32(bytes)
	var d := PackedByteArray(); d.resize(bytes)
	for c in nch:
		var x := chans[c]
		for i in frames: d.encode_s16((i * nch + c) * 2, clampi(roundi(x[i] * gain * 32767.0 + rng.randf_range(-0.4, 0.4) * float(wrap)), -32768, 32767))
	f.store_buffer(d); f.close()
	print("%s %.2fs%s  [%d ms]" % [nm, float(frames) / SR, " PEAK-LIMITED %.1f dB under target" % (target_db - linear_to_db(ld * gain)) if capped else "", Time.get_ticks_msec()])

func _init() -> void:
	var only := OS.get_cmdline_user_args()
	for nm in ["camera_shutter", "pick_up", "put_down", "bump_soft", "bump_hard", "whoosh", "footsteps", "tick", "door", "perfect", "close", "wrong", "downgrade", "upgrade", "sunrise", "button", "night_ambience", "sneaky_music", "snore", "mumble", "alert", "caught", "slipper_step", "dog_growl", "dog_bark", "dog_happy", "treat_crunch", "hover", "unlock", "locked", "cash", "computer", "camera_switch", "truck_start", "menu_music", "street_music", "tension_music", "window", "switch", "rustle", "creak", "whistle", "honk", "squeak", "alarm", "rain", "thunder", "cuckoo", "toy_drum", "slide", "thud", "snow_step", "mountain_wind", "mitten_music", "level_up", "music_box"]:
		if only.is_empty() or nm in only:
			rng.seed = hash(nm); call("mk_" + nm)
	quit()

func mk_camera_shutter() -> void:
	begin(0.5)
	for h in [[0.0, 1.0], [0.085, 0.8]]:
		mix(hiss(0.05, 3500, 1800, 0.8, 1, 0.0005, 110), h[0], 1.6 * h[1])
		mix(modal(0.09, [[2350, 0.3, 90], [3720, 0.2, 120], [940, 0.4, 100], [310, 0.5, 70]]), h[0], 0.6 * h[1])
	for i in 9: mix(hiss(0.018, 2400 + i * 90, 2000, 2.0, 1, 0.001, 160), 0.17 + i * 0.021, 0.35) # film winding on
	save("camera_shutter", -18)
func mk_pick_up() -> void:
	begin(0.24)
	mix(tone(0.17, 330, 640, [1.0, 0.25, 0.08], 0.006, 16), 0.012, 0.7)
	mix(hiss(0.12, 900, 2600, 1.0, 1, 0.02, 25), 0, 0.4)
	save("pick_up", -20)
func mk_put_down() -> void:
	begin(0.26)
	mix(modal(0.24, [[196, 1.0, 30], [412, 0.55, 42], [733, 0.3, 60], [1260, 0.12, 90]]), 0)
	mix(hiss(0.05, 1400, 500, 0.7, 0, 0.001, 90), 0, 0.8)
	mix(modal(0.12, [[230, 0.3, 45], [470, 0.2, 60]]), 0.075, 0.5) # tiny settle
	save("put_down", -20)
func mk_bump_soft() -> void:
	begin(0.3)
	mix(modal(0.28, [[118, 1.0, 22], [205, 0.6, 32], [370, 0.3, 50]]), 0)
	mix(hiss(0.09, 800, 250, 0.7, 0, 0.003, 45), 0, 1.0)
	save("bump_soft", -22)
func mk_bump_hard() -> void:
	begin(0.62)
	mix(tone(0.3, 150, 62, [1.0, 0.3], 0.002, 13), 0, 1.1)
	mix(modal(0.4, [[178, 0.8, 16], [297, 0.7, 20], [521, 0.55, 26], [887, 0.35, 34], [1530, 0.2, 50]]), 0)
	mix(hiss(0.12, 4200, 600, 0.7, 0, 0.0007, 38), 0, 1.4)
	for h in [[0.15, 0.4, 1.15], [0.25, 0.26, 1.3], [0.32, 0.17, 1.22], [0.37, 0.1, 1.4]]:
		mix(modal(0.14, [[340 * h[2], 0.7, 38], [610 * h[2], 0.6, 45], [1090 * h[2], 0.35, 60]]), h[0], h[1])
	save("bump_hard", -15)
func mk_whoosh() -> void:
	begin(0.42)
	mix(hiss(0.42, 350, 2100, 1.3, 1, 0, 0, true), 0)
	mix(hiss(0.3, 1500, 5000, 0.9, 1, 0, 0, true), 0.06, 0.35)
	save("whoosh", -20)
func mk_footsteps() -> void:
	for k in 4:
		begin(0.24)
		var p: float = [1.0, 0.93, 1.07, 0.97][k]
		mix(modal(0.2, [[128 * p, 0.8, 34], [236 * p, 0.5, 44], [455 * p, 0.2, 66]]), 0)
		mix(hiss(0.07, 900 * p, 350, 0.7, 0, 0.004, 60), 0, 0.9)
		var toe: float = [0.066, 0.078, 0.058, 0.072][k]
		mix(modal(0.1, [[310 * p, 0.25, 60], [520 * p, 0.12, 80]]), toe, 0.7)
		mix(hiss(0.08, 1500 * p, 700, 0.7, 0, 0.008, 50), toe, 0.45)
		save("footstep_%d" % (k + 1), -27)
func mk_tick() -> void:
	begin(0.12)
	mix(modal(0.11, [[1180, 1.0, 60], [1940, 0.5, 85], [3150, 0.2, 130], [590, 0.4, 55]]), 0)
	mix(hiss(0.015, 4000, 2500, 0.8, 1, 0.0004, 250), 0, 0.6)
	save("tick", -21)
func mk_door() -> void:
	begin(1.15)
	var fp := []
	for i in 40: fp.append([i * 0.018, (62 + 55 * sin(i / 39.0 * PI) + 18 * i / 39.0) * rng.randf_range(0.93, 1.07)])
	var cr := reed(0.7, fp, [[0, 700], [0.35, 1250], [0.7, 850]], 9.0, [[0, 0], [0.1, 0.5], [0.3, 0.9], [0.5, 0.6], [0.68, 0]])
	mix(cr, 0.0, 0.16)
	mix(modal(0.35, [[92, 1.0, 17], [171, 0.7, 24], [318, 0.4, 36]]), 0.76)
	mix(hiss(0.1, 1300, 300, 0.7, 0, 0.001, 45), 0.76, 1.1)
	for t in [0.72, 0.845]: mix(modal(0.05, [[1650, 0.3, 130], [2740, 0.2, 170]]), t, 0.8)
	room(0.35, 0.55)
	save("door", -20, 0.005)

func mk_perfect() -> void:
	begin(1.6)
	var seq := [72, 76, 79, 84]
	for i in 4:
		mix(bell(hz(seq[i]), 1.0, 5.0), i * 0.095, 0.7)
		mix(tone(0.3, hz(seq[i] - 12), hz(seq[i] - 12), [0.6, 0.2], 0.005, 9), i * 0.095, 0.5)
	for m in [76, 79, 88]: mix(bell(hz(m), 1.1, 4.0), 0.38, 0.4)
	for i in 6: mix(bell(hz([96, 100, 103, 108, 103, 108][i]), 0.35, 14), 0.5 + i * 0.07, 0.09)
	room(0.4); save("perfect", -17, 0.001, 0.2)
func mk_close() -> void:
	begin(0.9)
	mix(tone(0.22, hz(67), hz(67), [0.8, 0.1, 0.25, 0.03, 0.1], 0.008, 6), 0, 0.7)
	mix(tone(0.55, hz(66.3), hz(65.7), [0.8, 0.1, 0.25, 0.03, 0.1], 0.012, 4.5, 6.0, 0.018), 0.2, 0.75)
	mix(tone(0.5, hz(58), hz(58), [0.6, 0.2], 0.01, 6), 0.2, 0.4)
	room(0.25, 0.6); save("close", -19, 0.001, 0.1)
func wah(t: float, m0: float, m1: float, d: float, amp: float, vib := 0.0) -> void:
	mix(reed(d, [[0, hz(m0 - 0.6)], [0.05, hz(m0)], [d * 0.55, hz(m0)], [d, hz(m1)]], [[0, 350], [d * 0.35, 1700], [d, 380]], 2.6, [[0, 0], [0.025, 1], [d * 0.7, 0.8], [d, 0]], 5.8, vib), t, amp)
func mk_wrong() -> void:
	begin(1.25)
	wah(0.0, 51, 51, 0.2, 0.5); wah(0.0, 57, 57, 0.2, 0.35)
	wah(0.24, 50, 43, 0.75, 0.55, 0.01); wah(0.24, 56, 48, 0.75, 0.35, 0.01)
	mix(tone(0.5, 190, 95, [0.7, 0.4, 0.2], 0.004, 5, 13, 0.16), 0.62, 0.35) # spring wobble
	room(0.25, 0.6); save("wrong", -17, 0.002, 0.12)
func mk_downgrade() -> void:
	begin(2.35)
	for i in 3: wah(i * 0.33, 58 - i, 57.7 - i, 0.31, 0.6)
	wah(0.99, 55, 52.5, 1.15, 0.65, 0.022)
	room(0.3, 0.6); save("downgrade", -17, 0.002, 0.15)
func mk_upgrade() -> void:
	begin(1.7)
	var sc := [60, 64, 67, 69, 72, 76, 79, 81, 84, 88]
	for i in 10:
		mix(tone(0.25, hz(sc[i]), hz(sc[i]), [0.7, 0.3, 0.12], 0.004, 11), i * 0.058, 0.35 + i * 0.03)
		mix(bell(hz(sc[i] + 12), 0.5, 9), i * 0.058, 0.16)
	for m in [72, 79, 84, 88]: mix(bell(hz(m), 1.0, 4.5), 0.6, 0.38)
	for i in 14: mix(bell(hz([96, 98, 100, 103, 105, 108][rng.randi() % 6]), 0.3, 16), 0.45 + i * 0.06, 0.1 * (1.0 - i / 18.0))
	mix(hiss(0.7, 2500, 7000, 1.2, 1, 0, 0, true), 0.05, 0.14)
	room(0.4); save("upgrade", -17, 0.001, 0.2)
func mk_sunrise() -> void:
	begin(3.9)
	# cock - a - doodle - DOOO: note, start, length
	for c in [[67, 0.0, 0.17], [72, 0.21, 0.13], [76, 0.37, 0.15]]:
		mix(reed(c[2], [[0, hz(c[0] - 3)], [0.05, hz(c[0])], [c[2], hz(c[0] - 1)]], [[0, 1200], [0.06, 2600], [c[2], 1500]], 3.0, [[0, 0], [0.015, 1], [c[2] - 0.03, 0.8], [c[2], 0]], 0, 0, 0.35), c[1], 0.45)
	mix(reed(0.95, [[0, hz(74)], [0.12, hz(79.3)], [0.55, hz(79)], [0.95, hz(69)]], [[0, 1300], [0.2, 3200], [0.6, 2600], [0.95, 900]], 3.0, [[0, 0], [0.03, 1], [0.6, 0.85], [0.95, 0]], 8.5, 0.018, 0.3), 0.56, 0.5)
	# the band answers: ta ta-ta TAAA
	var chord := func(t: float, d: float, notes: Array, a: float) -> void:
		for m: int in notes:
			mix(reed(d, [[0, hz(m - 0.4)], [0.04, hz(m)], [d, hz(m)]], [[0, 700], [0.06, 2600], [d, 1300]], 1.0, [[0, 0], [0.015, 1], [d * 0.75, 0.75], [d, 0]], 5.5, 0.004), t, a)
	chord.call(1.62, 0.2, [60, 64, 67], 0.26); chord.call(1.86, 0.11, [60, 64, 67], 0.24); chord.call(1.98, 0.11, [60, 65, 69], 0.24)
	chord.call(2.11, 1.2, [48, 60, 67, 72, 76], 0.24)
	for i in 5: mix(bell(hz([84, 88, 91, 96, 100][i]), 0.9, 6), 2.13 + i * 0.07, 0.14)
	for t in [1.62, 1.86, 1.98, 2.11]: mix(tone(0.25, 130, 65, [1.0, 0.2], 0.003, 14), t, 0.45)
	room(0.35, 0.65); save("sunrise", -17, 0.002, 0.25)
func mk_button() -> void:
	begin(0.11)
	mix(tone(0.09, 620, 880, [1.0, 0.2], 0.002, 40), 0, 0.8)
	mix(hiss(0.012, 3000, 2000, 0.8, 1, 0.0005, 250), 0, 0.4)
	save("button", -23, 0.001, 0.015)

func mk_night_ambience() -> void:
	begin_loop(16 * 32000)
	var n := L.size()
	# wind: noise run round the loop twice so the filter meets its own start
	for ch in 2:
		var x := PackedFloat32Array(); x.resize(n)
		for i in n: x[i] = rng.randf_range(-1, 1)
		var a := 0.0; var b := 0.0; var h := 0.0; var d := L if ch == 0 else R
		for r in 2:
			for i in n:
				var u := TAU * i / n
				var c := TAU * (260.0 + 110.0 * sin(u * 2.0 + 1.0) + 60.0 * sin(u * 3.0)) / 32000.0
				a += c * (x[i] - a); b += c * (a - b); h += 0.012 * (b - h)
				if r == 1: d[i] += (b - h) * (0.55 + 0.25 * sin(u + ch * 0.6) + 0.2 * sin(u * 3.0 + 2.0))
		if ch == 0: L = d
		else: R = d
	# crickets: each has its own pitch, place and rhythm
	for c in [[4300.0, 0.05, -0.65, 0.8, 3], [4720.0, 0.032, 0.55, 1.0667, 4], [3950.0, 0.018, 0.1, 1.6, 3]]:
		var cnt := roundi(16.0 / c[3])
		for k in cnt:
			if rng.randf() < 0.18: continue
			var t: float = k * c[3] + rng.randf_range(-0.04, 0.04); var amp: float = c[1] * rng.randf_range(0.7, 1.0)
			for p in int(c[4]):
				var g := PackedFloat32Array(); g.resize(int(0.022 * SR))
				for i in g.size():
					g[i] = pow(sin(PI * i / g.size()), 2.0) * sin(TAU * c[0] * (1.0 + 0.01 * i / g.size()) * i / SR)
				mix(g, t + p * 0.036, amp, c[2])
	# clock down the hall
	for s in 16:
		var p := 1.0 if s % 2 == 0 else 0.84
		mix(modal(0.09, [[820 * p, 0.7, 70], [1390 * p, 0.3, 95], [410 * p, 0.4, 60]]), s + 0.35, 0.045, 0.3)
	room(0.35, 0.72)
	save("night_ambience", -26)

func mk_sneaky_music() -> void:
	var beat := 14546; begin_loop(64 * beat); var B := beat / 32000.0
	var bass := [[38,45,41,45],[36,45,41,45],[34,41,38,41],[33,40,37,40],[38,45,41,45],[36,45,41,45],[34,41,33,37],[38,45,38,0],
		[31,38,34,38],[31,38,34,36],[38,45,41,45],[38,41,45,41],[40,44,47,44],[40,47,44,40],[33,37,40,43],[45,43,40,37]]
	for b in 16:
		for q in 4:
			if bass[b][q] == 0: continue
			var f := hz(bass[b][q]); var t: float = (b * 4 + q) * B + rng.randf_range(0, 0.006)
			mix(string_pluck(f, 0.42, 0.3, 5.0), t, 0.85 if q % 2 == 0 else 0.68, -0.08)
			mix(tone(0.36, f, f, [0.5, 0.22, 0.1], 0.006, 7), t, 0.5, -0.08)
	var Dm := [62, 65, 69]; var Dc := [60, 65, 69]; var Bb := [62, 65, 68]; var A7 := [61, 64, 67]; var Gm := [62, 67, 70]; var E7 := [62, 64, 68]
	var ch := [Dm, Dc, Bb, A7, Dm, Dc, Bb, Dm, Gm, Gm, Dm, Dm, E7, E7, A7, A7]
	for b in 16:
		for q in [1, 3]:
			var c: Array = A7 if b == 6 and q == 3 else ch[b]
			for m: int in c: mix(string_pluck(hz(m), 0.16, 0.45, 20.0), (b * 4 + q) * B + (m % 3) * 0.004, 0.36, 0.35)
	var mel := [
		[[0,74,.3],[1,77,.3],[1.67,76,.2],[2,74,.3],[3,69,.3]], [[.67,68,.2],[1,69,.3],[2.67,72,.2],[3,69,.3]],
		[[0,70,.3],[1,74,.3],[1.67,72,.2],[2,70,.3],[3,65,.3]], [[.67,64,.2],[1,61,.3],[2.67,63,.2],[3,64,.6]],
		[[0,74,.3],[1,77,.3],[1.67,76,.2],[2,74,.3],[3,69,.3]], [[.67,68,.2],[1,69,.2],[1.67,72,.2],[2,74,.2],[2.67,77,.2],[3,81,.4]],
		[[0,80,.3],[.67,79,.2],[1,77,.4],[2,76,.3],[2.67,73,.2],[3,69,.3]], [[0,74,.5],[2,62,.2],[3,62,.2]],
		[[0,70,.9],[1,74,.6],[2,79,1.3],[3.67,78,.25]], [[0,79,.6],[1,74,.6],[2,70,1.1]],
		[[0,69,.9],[1,74,.6],[2,77,1.3],[3.67,76,.25]], [[0,77,.6],[1,74,.6],[2,69,1.1]],
		[[0,68,.5],[1,71,.5],[2,74,.5],[3,76,.5]], [[0,80,1.2],[1.67,76,.25],[2,74,.4],[3,71,.4]],
		[[0,73,.4],[.67,76,.2],[1,79,.4],[2,76,.4],[2.67,79,.2],[3,82,.5]], [[0,81,.4],[2,69,.2],[2.67,70,.2],[3,71,.2],[3.67,73,.2]]]
	for b in 16:
		for e: Array in mel[b]:
			var t: float = (b * 4 + e[0]) * B; var f := hz(e[1])
			if b < 8 or b >= 14: # tiptoe: pizzicato with a little wooden mallet
				mix(string_pluck(f, 0.4, 0.55, 9.0), t, 0.85, 0.15)
				mix(modal(0.3, [[f, 0.5, 14], [f * 3.93, 0.1, 45]]), t, 0.6, 0.15)
			else: # slinky clarinet-like answer, sliding into each note
				var d: float = e[2] * B + 0.05; var nn := int(d * SR); var g := PackedFloat32Array(); g.resize(nn); var ph := 0.0
				for i in nn:
					var s := float(i) / SR
					ph += TAU * f * (1.0 - 0.045 * exp(-s * 38.0) + 0.006 * sin(TAU * 5.2 * s) * minf(1.0, s * 3.0)) / SR
					g[i] = (sin(ph) + 0.28 * sin(3.0 * ph) + 0.1 * sin(5.0 * ph) + 0.05 * sin(2.0 * ph)) * minf(1.0, s / 0.025) * minf(1.0, (d - s) / 0.05) * (0.75 + 0.25 * exp(-s * 4.0))
				mix(g, t, 0.155, 0.15)
	# brushes: a soft swish each beat, a tap on 2 and 4, a swung skip before 1 and 3
	for q in 64:
		mix(hiss(B * 0.95, 2200, 4200, 0.8, 1, 0, 0, true), q * B - 0.05, 0.10, -0.3)
		if q % 2 == 1:
			mix(hiss(0.13, 3600, 2200, 0.7, 1, 0.003, 32), q * B, 0.34, -0.3)
			mix(hiss(0.04, 5200, 5200, 0.8, 1, 0.002, 70), (q + 0.67) * B, 0.2, -0.3)
	# finger snaps in the answer
	for b in range(8, 14):
		for q in [1, 3]: mix(hiss(0.06, 1900, 1700, 3.5, 1, 0.001, 65), (b * 4 + q) * B, 0.7, 0.5)
	room(0.28, 0.62)
	save("sneaky_music", -20)

func shaky(p: Array, dur: float, amount: float) -> Array: # a pitch path with natural wobble
	var out := []
	for i in int(dur / 0.018) + 2: out.append([i * 0.018, path(p, i * 0.018) * rng.randf_range(1.0 - amount, 1.0 + amount)])
	return out
func mk_snore() -> void:
	begin(2.0)
	# in: a rattle that swells; out: a sleepy little whistle
	mix(reed(0.95, shaky([[0, 48], [0.6, 66], [0.95, 58]], 0.95, 0.06), [[0, 420], [0.6, 950], [0.95, 600]], 4.0, [[0, 0], [0.55, 1], [0.8, 0.8], [0.95, 0]], 0, 0, 0.3), 0.03, 0.3)
	mix(hiss(0.95, 500, 1100, 1.5, 1, 0, 0, true), 0.05, 0.35)
	mix(hiss(0.8, 1400, 900, 1.2, 1, 0, 0, true), 1.12, 0.22)
	var w := tone(0.62, 980, 640, [1.0, 0.06], 0.12, 0.0, 6.5, 0.02)
	for i in w.size(): w[i] *= sin(PI * i / w.size())
	mix(w, 1.22, 0.2)
	save("snore", -23, 0.01, 0.06)
func mk_mumble() -> void:
	begin(0.8)
	var f := shaky([[0, 118], [0.25, 104], [0.45, 112], [0.72, 172]], 0.76, 0.012)
	var e := [[0, 0], [0.07, 0.8], [0.25, 0.6], [0.32, 0.55], [0.5, 1], [0.66, 0.7], [0.76, 0]]
	mix(reed(0.76, f, [[0, 280], [0.28, 330], [0.48, 620], [0.76, 380]], 3.0, e), 0.01, 0.5)
	mix(reed(0.76, f, [[0, 1000], [0.76, 1300]], 5.0, e), 0.01, 0.07)
	mix(hiss(0.3, 700, 900, 1.0, 1, 0, 0, true), 0.48, 0.12)
	save("mumble", -21, 0.01, 0.04)
func mk_alert() -> void:
	begin(0.8)
	mix(tone(0.07, 420, 900, [1.0, 0.3], 0.003, 4), 0, 0.35)
	for m in [76, 82, 87]:
		mix(reed(0.42, [[0, hz(m - 2)], [0.03, hz(m)], [0.42, hz(m)]], [[0, 1500], [0.04, 4200], [0.42, 1400]], 1.2, [[0, 0], [0.008, 1], [0.1, 0.55], [0.42, 0]], 14, 0.012), 0.07, 0.25)
		mix(bell(hz(m + 12), 0.5, 9), 0.07, 0.12)
	mix(hiss(0.06, 5000, 2500, 0.8, 1, 0.001, 60), 0.07, 0.4)
	room(0.25, 0.55); save("alert", -17, 0.001, 0.1)
func mk_caught() -> void:
	begin(2.0)
	mix(tone(0.7, 120, 41, [1.0, 0.35, 0.1], 0.002, 5.5), 0, 0.9)
	mix(hiss(1.3, 6500, 3200, 0.7, 1, 0.001, 5), 0, 0.4)
	for m in [39, 46, 51, 57, 60]: # sour brass chord that sags at the end
		mix(reed(1.45, [[0, hz(m - 1)], [0.04, hz(m)], [0.7, hz(m)], [1.45, hz(m - 5)]], [[0, 700], [0.05, 3000], [0.7, 1300], [1.45, 350]], 1.5, [[0, 0], [0.012, 1], [0.7, 0.7], [1.45, 0]], 6, 0.012), 0, 0.2)
	mix(modal(0.5, [[523, 0.5, 9], [791, 0.4, 11], [1187, 0.3, 14], [1733, 0.2, 18]]), 0.02, 0.3) # dropped-pan clang
	room(0.35, 0.65); save("caught", -14, 0.001, 0.2)
func mk_slipper_step() -> void:
	begin(0.36)
	mix(hiss(0.27, 700, 1700, 0.8, 1, 0, 0, true), 0.0, 0.5)
	mix(modal(0.12, [[135, 0.6, 42], [240, 0.3, 55]]), 0.2, 0.6)
	mix(hiss(0.07, 900, 400, 0.7, 0, 0.004, 55), 0.2, 0.6)
	save("slipper_step", -27, 0.004)
func mk_dog_growl() -> void:
	begin(1.05)
	var f := shaky([[0, 88], [0.5, 104], [1.0, 82]], 1.02, 0.08); var e := [[0, 0], [0.18, 0.8], [0.6, 1], [0.85, 0.7], [1.02, 0]]
	mix(reed(1.02, f, [[0, 480], [0.5, 760], [1.02, 450]], 3.0, e, 0, 0, 0.6), 0, 0.4)
	mix(reed(1.02, f, [[0, 1500], [0.5, 1900], [1.02, 1400]], 4.0, e, 0, 0, 0.8), 0, 0.08)
	mix(hiss(1.0, 500, 1000, 1.2, 1, 0, 0, true), 0, 0.25)
	save("dog_growl", -21, 0.01, 0.05)
func mk_dog_bark() -> void:
	begin(0.32)
	var e := [[0, 0], [0.012, 1], [0.08, 0.9], [0.17, 0]]
	mix(reed(0.17, shaky([[0, 360], [0.045, 640], [0.17, 330]], 0.17, 0.03), [[0, 900], [0.05, 2300], [0.17, 800]], 3.0, e, 0, 0, 0.3), 0.005, 0.5)
	mix(hiss(0.12, 1600, 1000, 1.2, 1, 0.006, 26), 0, 0.5)
	room(0.15, 0.45); save("dog_bark", -17, 0.001, 0.05)
func mk_dog_happy() -> void:
	begin(1.7)
	for i in 7:
		var out_breath := i % 2 == 0
		mix(hiss(0.15, 1100 if out_breath else 1900, 1700 if out_breath else 2600, 1.4, 1, 0, 0, true), i * 0.165, 0.6 if out_breath else 0.38)
	mix(reed(0.2, [[0, 620], [0.07, 1180], [0.2, 760]], [[0, 1500], [0.07, 3200], [0.2, 1300]], 1.8, [[0, 0], [0.02, 1], [0.1, 0.8], [0.2, 0]], 0, 0, 0.1), 1.2, 0.26)
	mix(hiss(0.17, 1100, 1700, 1.4, 1, 0, 0, true), 1.47, 0.45)
	save("dog_happy", -21, 0.005)
func mk_treat_crunch() -> void:
	begin(0.95)
	for bite in 3:
		var t: float = [0.0, 0.29, 0.56][bite]; var a: float = [1.0, 0.75, 0.55][bite]
		mix(modal(0.08, [[210, 0.5, 60], [390, 0.3, 80]]), t, 0.5 * a)
		for i in 16:
			var at := pow(rng.randf(), 1.6) * 0.14
			mix(hiss(0.03, rng.randf_range(1200, 4200), 1200, 1.6, 1, 0.0006, rng.randf_range(120, 260)), t + at, a * rng.randf_range(0.3, 1.0) * (1.0 - at * 4.0))
	save("treat_crunch", -21, 0.001, 0.05)

# ---- second batch: menus, street, truck, more music ----
# Run with the environment variable SOUND_REPORT=1 to print layer loudness and how the melodies fit their chords.
var _before: PackedFloat32Array
func layer(nm: String) -> void:
	if not OS.has_environment("SOUND_REPORT"): return
	var d := L.duplicate()
	if _before.size() == d.size():
		for i in d.size(): d[i] -= _before[i]
	_before = L.duplicate(); print("   layer %-9s %6.1f dB" % [nm, linear_to_db(loud(d) + 1e-9)])
func fit(nm: String, mel: Array, chords: Array) -> void: # chord notes 0 to 11 for each bar
	if not OS.has_environment("SOUND_REPORT"): return
	var all := []; var inside := 0
	for b in mel.size(): for e: Array in mel[b]: all.append([b, e[0], int(e[1])])
	for i in all.size():
		var a: Array = all[i]; var nx: int = all[(i + 1) % all.size()][2]
		if a[2] % 12 in chords[a[0]]: inside += 1
		else: print("   %s bar %d beat %.2f note %d outside chord, next note %+d%s" % [nm, a[0] + 1, a[1], a[2], nx - a[2], "" if absi(nx - a[2]) <= 2 else "  UNRESOLVED"])
	print("   %s: %d of %d melody notes are chord notes" % [nm, inside, all.size()])
func clarinet(f: float, d: float) -> PackedFloat32Array: # the slinky voice of sneaky_music
	var nn := int(d * SR); var g := PackedFloat32Array(); g.resize(nn); var ph := 0.0
	for i in nn:
		var s := float(i) / SR
		ph += TAU * f * (1.0 - 0.045 * exp(-s * 38.0) + 0.006 * sin(TAU * 5.0 * s) * minf(1.0, s * 2.5)) / SR
		g[i] = (sin(ph) + 0.28 * sin(3.0 * ph) + 0.1 * sin(5.0 * ph) + 0.05 * sin(2.0 * ph)) * minf(1.0, s / 0.025) * minf(1.0, (d - s) / 0.06) * (0.75 + 0.25 * exp(-s * 4.0))
	return g
func vibes(f: float, dur: float, d := 1.5) -> PackedFloat32Array: # vibraphone: soft bar with a slow shimmer
	var g := modal(dur, [[f, 1.0, d], [f * 4.0, 0.16, d * 4.0], [f * 9.2, 0.03, 30.0]])
	for i in g.size(): g[i] *= (1.0 - 0.16 * (1.0 - cos(TAU * 4.3 * i / SR))) * minf(1.0, i / 60.0)
	return tail(g, 0.15)
func metal(f: float, dur: float, d: float) -> PackedFloat32Array:
	return modal(dur, [[f, 1.0, d], [f * 1.59, 0.6, d * 1.3], [f * 2.41, 0.4, d * 1.8], [f * 3.37, 0.2, d * 2.6]])

func mk_hover() -> void:
	begin(0.07)
	mix(modal(0.06, [[1050, 1.0, 90], [1720, 0.35, 130]]), 0.001)
	mix(hiss(0.01, 2800, 1800, 0.8, 1, 0.001, 300), 0, 0.2)
	save("hover", -30, 0.001, 0.015)
func mk_unlock() -> void:
	begin(1.4)
	mix(hiss(0.03, 2600, 1500, 1.0, 1, 0.0006, 150), 0, 0.7) # key turns
	mix(metal(690, 0.12, 48), 0, 0.3)
	mix(metal(520, 0.3, 17), 0.1, 0.85) # shackle springs open
	mix(modal(0.12, [[210, 0.8, 42], [365, 0.5, 55]]), 0.1, 1.1)
	mix(hiss(0.04, 3400, 1500, 0.8, 1, 0.0006, 110), 0.1, 0.9)
	mix(metal(610, 0.14, 34), 0.19, 0.2)
	var seq := [67, 72, 76, 79, 84]
	for i in 5:
		var t: float = [0.34, 0.43, 0.52, 0.61, 0.76][i]
		mix(bell(hz(seq[i]), 0.62, 6.0), t, 0.55 if i < 4 else 0.75)
		mix(tone(0.22, hz(seq[i] - 12), hz(seq[i] - 12), [0.6, 0.2], 0.005, 10), t, 0.4)
	mix(bell(hz(76), 0.6, 6.0), 0.76, 0.35)
	room(0.35, 0.62); save("unlock", -17, 0.001, 0.2)
func mk_locked() -> void:
	begin(0.62)
	for h in [[0.0, 1.0, 1.0], [0.085, 0.6, 1.12], [0.16, 0.9, 0.95], [0.25, 0.45, 1.08]]:
		mix(modal(0.13, [[235 * h[2], 1.0, 40], [430 * h[2], 0.6, 50], [790 * h[2], 0.35, 65], [1340 * h[2], 0.2, 85]]), h[0], 0.8 * h[1])
		mix(hiss(0.04, 1700, 700, 0.8, 1, 0.001, 90), h[0], 0.6 * h[1])
	for p in [[0.0, 50], [0.17, 45]]: mix(tone(0.3, hz(p[1]), hz(p[1] - 0.6), [0.8, 0.4, 0.25, 0.1], 0.008, 9), p[0], 0.5) # nuh-uh
	room(0.15, 0.45); save("locked", -19, 0.001, 0.08)
func mk_cash() -> void:
	begin(1.25)
	for i in 8: # coins tumble
		mix(metal(rng.randf_range(1750, 2700), 0.16, rng.randf_range(26, 42)), 0.03 + i * 0.036 + rng.randf_range(0, 0.012), rng.randf_range(0.14, 0.26))
	mix(modal(0.12, [[190, 1.0, 40], [340, 0.6, 50], [720, 0.3, 70]]), 0.34, 0.7) # drawer
	mix(hiss(0.09, 1300, 600, 0.7, 1, 0.002, 45), 0.34, 0.6)
	mix(bell(hz(88), 0.85, 5.5), 0.4, 0.6); mix(bell(hz(91), 0.7, 6.0), 0.47, 0.32)
	room(0.25, 0.6); save("cash", -18, 0.001, 0.2)
func mk_computer() -> void:
	begin(0.85)
	var sq := [1.0, 0.0, 0.3, 0.0, 0.14]
	mix(tone(0.11, 880, 880, sq, 0.003, 0.0), 0.0, 0.34)
	mix(tone(0.05, 1175, 1175, sq, 0.003, 0.0), 0.72, 0.16)
	for i in 13: # the disk head steps about
		var t: float = 0.17 + i * 0.038 + (0.03 if i > 4 else 0.0) + (0.025 if i > 8 else 0.0)
		var p := rng.randf_range(0.88, 1.15)
		mix(modal(0.035, [[310 * p, 0.8, 110], [760 * p, 0.6, 130], [1480 * p, 0.3, 160]]), t, rng.randf_range(0.5, 0.8))
		mix(hiss(0.02, 2200 * p, 1400, 1.4, 1, 0.001, 170), t, 0.4)
	mix(hiss(0.65, 480, 700, 2.0, 1, 0, 0, true), 0.12, 0.12) # spinning
	save("computer", -21, 0.001, 0.03)
func mk_camera_switch() -> void:
	begin(0.34)
	mix(modal(0.05, [[420, 1.0, 90], [980, 0.4, 120]]), 0, 0.6) # relay click
	mix(tone(0.09, 1500, 420, [1.0, 0.2], 0.002, 14), 0.01, 0.35)
	var g := hiss(0.27, 3200, 1500, 0.7, 1, 0.004, 9)
	for i in g.size(): g[i] *= 0.55 + 0.45 * signf(sin(TAU * 60.0 * i / SR + 1.4 * sin(TAU * 11.0 * i / SR))) * 0.8 # rolling picture
	mix(g, 0.02, 0.6)
	mix(tone(0.13, 988, 988, [1.0, 0.0, 0.2], 0.004, 16), 0.15, 0.22) # picture is back
	save("camera_switch", -21, 0.001, 0.05)
func mk_truck_start() -> void:
	begin(2.6)
	# starter motor: a whine that labours nine times a second
	var fp := []; var ep := []
	for i in 38:
		var t := i * 0.02; var push := sin(TAU * 9.0 * t)
		fp.append([t, 128.0 + 16.0 * push + 14.0 * t]); ep.append([t, 0.0 if i == 0 or i == 37 else 0.65 + 0.35 * push])
	mix(reed(0.74, fp, [[0, 900], [0.74, 1500]], 2.0, ep), 0.02, 0.34)
	for i in 6: mix(modal(0.09, [[150, 0.8, 45], [290, 0.5, 60]]), 0.05 + i * 0.111, 0.4)
	# engine: catches, settles, pulls away, changes gear, fades down the street
	var ef := [[0, 34], [0.16, 88], [0.45, 52], [0.75, 50], [1.25, 92], [1.36, 64], [1.85, 98]]
	var ev := [[0, 0], [0.05, 1.0], [0.3, 0.85], [0.6, 0.7], [0.95, 0.9], [1.25, 0.42], [1.5, 0.2], [1.85, 0]]
	mix(reed(1.85, shaky(ef, 1.85, 0.035), [[0, 500], [0.16, 1500], [0.5, 900], [1.1, 1250], [1.85, 350]], 1.6, ev, 0, 0, 0.35), 0.74, 0.5)
	var low := []
	for p: Array in ef: low.append([p[0], p[1] * 0.5])
	mix(reed(1.85, shaky(low, 1.85, 0.05), [[0, 380], [1.85, 260]], 1.2, ev), 0.74, 0.2)
	mix(hiss(0.3, 700, 350, 0.8, 1, 0.01, 12), 0.76, 0.7) # puff of exhaust
	mix(hiss(1.45, 300, 750, 0.9, 1, 0, 0, true), 1.0, 0.3) # tyres and air
	room(0.15, 0.5); save("truck_start", -18, 0.003, 0.25)

func mk_music_box() -> void:
	begin(3.6)
	# a slow waltz that runs down
	var tune := [79, 76, 72, 74, 77, 71, 72, 67, 72]
	var t := 0.05
	for i in tune.size():
		mix(bell(hz(tune[i]), 1.4, 4.0), t, 0.6)
		if i % 3 == 0: mix(bell(hz([48, 43, 48][i / 3] + 12), 1.6, 3.0), t, 0.35)
		mix(modal(0.03, [[3100, 1.0, 160]]), t, 0.06)
		t += 0.24 + 0.02 * i
	room(0.25, 0.7); save("music_box", -20, 0.001, 0.5)

func mk_menu_music() -> void:
	var beat := 18462; begin_loop(48 * beat); var B := beat / 32000.0 # 104 beats a minute, swung
	# Dm7 Bm7b5 Bbmaj7 A7 | Dm7 G7 C7 Fmaj7 | Bbmaj7 Gm7 Em7b5 A7
	var pcs := [[2,5,9,0],[11,2,5,9],[10,2,5,9],[9,1,4,7],[2,5,9,0],[7,11,2,5],[0,4,7,10],[5,9,0,4],[10,2,5,9],[7,10,2,5],[4,7,10,2],[9,1,4,7]]
	var ch := [[60,65,69],[59,62,69],[58,62,69],[61,64,67],[60,65,69],[59,62,65],[58,64,67],[57,60,64],[58,62,69],[58,62,65],[58,62,67],[55,61,64]]

	var bass := [[38,45,36],[35,41,35],[34,41,34],[33,40,37],[38,45,41],[43,38,35],[36,43,40],[41,45,36],[34,41,38],[43,38,41],[40,46,40],[45,40,37]]
	for b in 12:
		for k in 3:
			var f := hz(bass[b][k]); var t: float = (b * 4 + [0, 2, 3][k]) * B + rng.randf_range(0, 0.008)
			var d: float = [0.95, 0.5, 0.45][k]
			mix(string_pluck(f, d, 0.3, 3.5), t, [0.85, 0.72, 0.58][k], -0.08)
			mix(tone(d * 0.9, f, f, [0.5, 0.22, 0.1], 0.006, 5), t, 0.5, -0.08)
	layer("bass")
	for b in 12:
		for q: float in [1.0, 2.67]: # lazy strum
			for i in 3: mix(string_pluck(hz(ch[b][i]), 0.4, 0.4, 9.0), (b * 4 + q) * B + i * 0.013, 0.42 if q == 1.0 else 0.3, 0.35)
		for i in 3: mix(vibes(hz(ch[b][i]), 2.0, 1.8), b * 4 * B + i * 0.02, 0.05, -0.4)
	layer("chords")
	var mel := [
		[[0,69,1.4],[1.67,72,.3],[2,74,1.3],[3.67,73,.3]], [[0,74,.6],[.67,71,.3],[1,69,1.2],[2.67,65,.3],[3,69,.8]],
		[[0,70,1.4],[1.67,69,.3],[2,65,1.5]], [[.67,64,.3],[1,67,.5],[1.67,69,.3],[2,73,.6],[3,76,.5]],
		[[0,77,1.4],[1.67,76,.3],[2,74,1.3],[3.67,73,.3]], [[0,74,.6],[.67,71,.3],[1,67,1.2],[2.67,70,.3],[3,71,.9]],
		[[0,72,1.4],[1.67,70,.3],[2,67,1.5]], [[.67,64,.3],[1,65,.5],[1.67,69,.3],[2,72,.6],[3,76,.5]],
		[[0,77,.9],[1,74,.6],[1.67,72,.3],[2,70,1.4]], [[0,67,.6],[.67,70,.3],[1,74,.9],[2,77,1.5]],
		[[0,76,1.4],[1.67,74,.3],[2,70,.9],[3,67,.7]], [[0,69,.4],[1,73,.3],[1.67,76,.3],[2,79,.6],[3,76,.3],[3.67,70,.3]]]
	fit("menu_music", mel, pcs)
	for b in 12:
		for e: Array in mel[b]:
			var t: float = (b * 4 + e[0]) * B; var f := hz(e[1])
			if b in [3, 7, 11]: # tiptoe replies
				mix(string_pluck(f, 0.5, 0.55, 7.0), t, 0.8, 0.2)
				mix(modal(0.35, [[f, 0.5, 11], [f * 3.93, 0.09, 45]]), t, 0.55, 0.2)
			else: mix(clarinet(f, e[2] * B + 0.04), t, 0.15, 0.1)
	layer("melody")
	for q in 48:
		mix(hiss(B * 0.95, 1900, 3600, 0.8, 1, 0, 0, true), q * B - 0.05, 0.08, -0.3)
		if q % 2 == 1:
			mix(hiss(0.14, 3400, 2100, 0.7, 1, 0.004, 28), q * B, 0.24, -0.3)
			mix(hiss(0.04, 4800, 4800, 0.8, 1, 0.002, 70), (q + 0.67) * B, 0.13, -0.3)
			mix(hiss(0.06, 1900, 1700, 3.5, 1, 0.001, 65), q * B, 0.45, 0.5) # finger snap
	layer("brushes")
	room(0.3, 0.65); save("menu_music", -20)

func mk_street_music() -> void:
	var beat := 30000; begin_loop(32 * beat); var B := beat / 32000.0 # 64 beats a minute
	# Dm7 Bbmaj7 Fmaj7 C7 | Gm7 Dm7 Bbmaj7 A7sus4
	var pcs := [[2,5,9,0],[10,2,5,9],[5,9,0,4],[0,4,7,10],[7,10,2,5],[2,5,9,0],[10,2,5,9],[9,2,4,7]]
	var ch := [[60,65],[62,65],[60,64],[58,64],[58,65],[57,65],[58,62],[62,67]]
	var root := [38, 34, 41, 36, 43, 38, 34, 33]; var up := [45, 41, 36, 43, 38, 45, 41, 40]
	for b in 8:
		for p in [[0.0, root[b], 1.9, 1.0], [2.5, up[b], 1.2, 0.6]]:
			var f := hz(p[1])
			mix(string_pluck(f, p[2], 0.2, 2.2), (b * 4 + p[0]) * B, 0.6 * p[3], -0.05)
			mix(tone(p[2], f, f, [0.5, 0.25, 0.1], 0.02, 2.2), (b * 4 + p[0]) * B, 0.55 * p[3], -0.05)
	layer("bass")
	for b in 8:
		for i in 2: mix(vibes(hz(ch[b][i]), 3.0, 1.3), (b * 4 + 1.0 + i * 1.5) * B, 0.17, -0.35)
	layer("chords")
	var mel := [[[0,69],[1.5,72],[3,76]], [[0,74],[2,70]], [[0,72],[1.5,69],[3,65]], [[0,67],[2,64]],
		[[0,70],[1.5,74],[3,77]], [[0,74],[2,69]], [[0,65],[1.5,70],[3,72]], [[0,74],[1.5,76],[3,67]]]
	fit("street_music", mel, pcs)
	for b in 8: for e: Array in mel[b]: mix(vibes(hz(e[1]), 3.0, 1.35), (b * 4 + e[0]) * B, 0.42, 0.15)
	layer("melody")
	room(0.45, 0.76); save("street_music", -23)

func mk_tension_music() -> void:
	var beat := 12000; begin_loop(48 * beat); var B := beat / 32000.0 # 160 beats a minute
	# Dm Dm Eb Dm | Gm Gm Dm Dm | Bb7 Bb7 A7b9 A7b9
	var Dm := [2, 5, 9]; var Eb := [3, 7, 10]; var Gm := [7, 10, 2]; var Bb := [10, 2, 5, 8]; var A := [9, 1, 4, 7, 10]
	var pcs := [Dm, Dm, Eb, Dm, Gm, Gm, Dm, Dm, Bb, Bb, A, A]
	var root := [38, 38, 39, 38, 43, 43, 38, 38, 34, 34, 33, 33]
	for b in 12:
		for q in 8: # low pulsing plucks in eighths, with a half-step twitch at the end
			var f := hz(root[b] + [0, 0, 7, 0, 12, 7, 0, 1][q]); var a: float = [1.0, 0.6, 0.75, 0.6, 0.95, 0.65, 0.7, 0.7][q]
			mix(string_pluck(f, 0.24, 0.4, 9.0), (b * 4 + q * 0.5) * B, 0.9 * a, -0.15)
			mix(tone(0.2, f, f, [0.5, 0.3, 0.15], 0.004, 13), (b * 4 + q * 0.5) * B, 0.5 * a, -0.15)
	layer("plucks")
	for h in 24: # heartbeat: lub-dub every two beats
		for p in [[0.0, 1.0], [0.24, 0.65]]:
			mix(tone(0.2, 105, 52, [1.0, 0.45, 0.15], 0.004, 15), h * 2 * B + p[0], 0.6 * p[1])
	layer("heartbeat")
	var mel := [
		[[2,81],[2.5,81],[3,80]], [[0,81],[2.5,77],[3,76],[3.5,77]], [[0,79],[2,79],[2.5,79],[3,82]], [[0,81],[2.5,74],[3,73],[3.5,74]],
		[[0,82],[2,82],[2.5,82],[3,81]], [[0,82],[2.5,79],[3,78],[3.5,79]], [[0,77],[2,81],[2.5,81],[3,80]], [[0,81],[1.5,77],[2.5,74],[3,73],[3.5,74]],
		[[0,80],[1,77],[2,80],[3,77]], [[0,82],[1,80],[2,77],[3,74]], [[0,73],[.5,76],[1,79],[1.5,82],[2,79],[2.5,76],[3,73],[3.5,76]], [[0,79],[.5,82],[1,85],[2,85],[3,85]]]
	fit("tension_music", mel, pcs)
	for b in 12:
		for e: Array in mel[b]:
			var f := hz(e[1]); var t: float = (b * 4 + e[0]) * B
			mix(string_pluck(f, 0.3, 0.5, 10.0), t, 0.95, 0.25)
			mix(modal(0.25, [[f, 0.5, 16], [f * 3.93, 0.07, 50]]), t, 0.62, 0.25)
	layer("melody")
	for b in 12: # a thin held string that shivers
		var g := reed(4 * B, [[0, hz([69,69,70,69,70,70,69,69,68,68,67,67][b])]], [[0, 1100], [2 * B, 1900], [4 * B, 1100]], 0.8, [[0, 0], [0.12, 0.7], [2 * B, 1], [4 * B - 0.1, 0.6], [4 * B, 0]], 6.5, 0.006)
		for i in g.size(): g[i] *= 0.7 + 0.3 * sin(TAU * 10.6667 * i / SR)
		mix(g, b * 4 * B, 0.09, -0.4)
	layer("string")
	for q in 48:
		mix(modal(0.05, [[1180, 0.6, 90], [1940, 0.3, 120], [590, 0.4, 80]]), q * B, 0.32 if q % 2 == 0 else 0.22, 0.45) # clock
		mix(hiss(0.04, 4200, 3200, 0.8, 1, 0.002, 80), (q + 0.5) * B, 0.16, -0.35)
	layer("ticks")
	room(0.2, 0.55); save("tension_music", -19)


func mk_window() -> void: # a wooden sash sliding up, and a knock at the top
	begin(0.8)
	for i in 5: mix(hiss(0.13, 700 + i * 120, 1000 + i * 150, 1.4, 1, 0.03, 14), i * 0.085, 0.5)
	mix(reed(0.42, [[0.0, 210.0], [0.42, 330.0]], [[0.0, 900.0], [0.42, 1500.0]], 3.0, [[0.0, 0.0], [0.1, 0.4], [0.42, 0.0]], 23.0, 0.05), 0.02, 0.35)
	mix(modal(0.25, [[180, 1.0, 26], [395, 0.6, 40], [820, 0.3, 70]]), 0.47, 1.1)
	save("window", -19, 0.004)
func mk_switch() -> void:
	begin(0.12)
	mix(modal(0.07, [[2100, 0.7, 120], [1150, 0.6, 100], [420, 0.5, 80]]), 0.0, 1.0)
	mix(modal(0.05, [[2900, 0.4, 150], [1500, 0.4, 130]]), 0.028, 0.7)
	save("switch", -23, 0.0005, 0.02)
func mk_rustle() -> void: # coats on hangers, or a blanket
	begin(0.6)
	for i in 6: mix(hiss(0.14, 1500 + 500 * sin(i * 2.1), 2300, 0.8, 1, 0.04, 16), i * 0.07, 0.4 + 0.25 * sin(i * 1.7))
	mix(modal(0.2, [[150, 0.8, 30], [330, 0.3, 45]]), 0.36, 0.6)
	save("rustle", -23, 0.01, 0.06)
func mk_creak() -> void: # an old floorboard
	begin(0.65)
	mix(reed(0.5, [[0.0, 95.0], [0.2, 150.0], [0.5, 118.0]], [[0.0, 700.0], [0.25, 1500.0], [0.5, 900.0]], 5.0, [[0.0, 0.0], [0.05, 0.9], [0.3, 0.6], [0.5, 0.0]], 31.0, 0.12, 0.6), 0.0, 1.0)
	mix(modal(0.2, [[170, 0.8, 24], [350, 0.4, 40]]), 0.02, 0.5)
	save("creak", -18, 0.004, 0.05)
func mk_squeak() -> void: # rubber toy: in and out
	begin(0.42)
	mix(tone(0.13, 900, 1750, [1.0, 0.35, 0.2], 0.008, 4.0, 40.0, 0.02), 0.0, 1.0)
	mix(tone(0.17, 1500, 1000, [1.0, 0.3, 0.12], 0.01, 7.0, 36.0, 0.02), 0.16, 0.6)
	save("squeak", -19, 0.003, 0.05)
func mk_alarm() -> void: # a toy-like two-note alarm
	begin(1.3)
	for i in 6: mix(tone(0.17, hz(76 if i % 2 == 0 else 81), hz(76 if i % 2 == 0 else 81), [1.0, 0.0, 0.33, 0.0, 0.18], 0.005, 2.0), i * 0.2, 0.9)
	room(0.12, 0.3); save("alarm", -18, 0.003, 0.08)
func mk_honk() -> void: # two short, nasal toots
	begin(0.75)
	for toot: Array in [[0.0, 330.0, 0.2, 1.0], [0.24, 300.0, 0.32, 0.85]]:
		mix(tone(toot[2], toot[1] * 0.82, toot[1], [0.5, 0.9, 1.0, 0.8, 0.55, 0.35, 0.2], 0.012, 3.0, 24.0, 0.03), toot[0], toot[3])
		mix(hiss(toot[2], 1400.0, 900.0, 2.0, 1, 0.01, 9.0), toot[0], 0.12)
	room(0.12, 0.3); save("honk", -18, 0.004, 0.05)

func mk_whistle() -> void: # "yoo-hoo"
	begin(0.9)
	mix(tone(0.26, 1250, 1720, [1.0, 0.06], 0.03, 3.0), 0.0, 0.8); mix(hiss(0.26, 2400, 3200, 1.0, 1, 0.03, 6), 0.0, 0.08)
	mix(tone(0.4, 1500, 1120, [1.0, 0.06], 0.03, 3.0, 5.0, 0.01), 0.32, 0.8); mix(hiss(0.4, 2800, 2100, 1.0, 1, 0.03, 6), 0.32, 0.08)
	room(0.2, 0.5); save("whistle", -18, 0.004, 0.08)


func mk_rain() -> void: # soft and even, with drops on the window sill
	begin_loop(32000 * 6)
	for k in 6: mix(hiss(1.6, 2600, 2600, 0.5, 0, 0.5, 0.6, true), k, 0.5, 0.5 if k % 2 else -0.5)
	for i in 170: mix(hiss(0.02, rng.randf_range(2200, 5200), 1800, 1.6, 1, 0.001, 150), rng.randf() * 6.0, rng.randf_range(0.1, 0.4), rng.randf_range(-0.9, 0.9))
	save("rain", -25)
func mk_thunder() -> void:
	begin(4.4)
	mix(hiss(0.5, 1600, 200, 0.6, 0, 0.004, 7), 0.0, 1.0)
	for i in 14: mix(hiss(1.0, rng.randf_range(90, 190), 60, 0.8, 0, 0.12, 3.2), 0.1 + i * 0.23 + rng.randf() * 0.12, 1.5 * exp(-i * 0.13))
	room(0.35, 0.7); save("thunder", -13, 0.002, 0.8)


func mk_cuckoo() -> void: # two hollow pipes and a gong
	begin(0.95)
	mix(modal(0.9, [[520, 0.35, 4.0], [1390, 0.14, 7.0], [2240, 0.06, 11.0]]), 0.0, 1.0)
	mix(tone(0.2, hz(79), hz(79) * 0.99, [1.0, 0.12, 0.2], 0.012, 5.0), 0.05, 1.0); mix(hiss(0.2, 1700, 1500, 2.0, 1, 0.01, 12), 0.05, 0.14)
	mix(tone(0.32, hz(75), hz(75) * 0.985, [1.0, 0.12, 0.2], 0.012, 4.5), 0.36, 1.0); mix(hiss(0.3, 1400, 1200, 2.0, 1, 0.01, 10), 0.36, 0.14)
	room(0.14, 0.4); save("cuckoo", -16, 0.002, 0.08)
func mk_toy_drum() -> void: # a tin drum roll and a squeaky toot
	begin(1.5)
	for i in 18: mix(modal(0.09, [[310, 0.7, 46], [690, 0.4, 70], [1900, 0.25, 110]]), i * 0.052, 0.45 + 0.55 * i / 18.0); mix(hiss(0.05, 4200, 3000, 0.8, 1, 0.001, 80), i * 0.052, 0.3)
	mix(modal(0.3, [[290, 1.0, 16], [610, 0.5, 26]]), 0.98, 1.2); mix(tone(0.32, 880, 1175, [0.6, 0.9, 0.7, 0.4, 0.2], 0.01, 4.0, 18.0, 0.02), 0.98, 0.45)
	room(0.1, 0.3); save("toy_drum", -17, 0.002, 0.08)
func mk_slide() -> void: # shoes on ice
	begin(0.9)
	mix(hiss(0.85, 3200, 1500, 2.2, 1, 0.05, 3.2), 0.0, 0.8); mix(tone(0.5, 1300, 700, [1.0, 0.2], 0.05, 5.0, 14.0, 0.02), 0.05, 0.16)
	save("slide", -22, 0.01, 0.15)
func mk_thud() -> void: # somebody against a cupboard
	begin(0.6)
	mix(modal(0.4, [[88, 1.0, 14], [172, 0.7, 20], [365, 0.35, 34]]), 0.0, 1.2); mix(hiss(0.08, 900, 300, 0.8, 0, 0.001, 45), 0.0, 0.7)
	for i in 4: mix(modal(0.12, [[2100 + i * 260, 0.3, 40], [3300 - i * 170, 0.2, 55]]), 0.09 + i * 0.055, 0.22) # the crockery inside
	save("thud", -17, 0.001, 0.08)
func mk_snow_step() -> void: # squeaky fresh snow
	begin(0.34)
	mix(hiss(0.24, 900, 2100, 0.9, 1, 0.04, 9), 0.0, 1.0)
	for i in 16: mix(hiss(0.012, rng.randf_range(1800, 4200), 1500, 1.5, 1, 0.001, 200), 0.02 + rng.randf() * 0.2, rng.randf_range(0.2, 0.6))
	save("snow_step", -23, 0.004, 0.06)
func mk_mountain_wind() -> void:
	begin_loop(32000 * 9)
	for k in 9: mix(hiss(2.4, 260, 620 + 260 * sin(k * 2.4), 1.6, 1, 0.5, 0.6, true), k, 0.7, sin(k * 1.9) * 0.6)
	for k in 3: mix(hiss(3.4, 700, 1150, 7.0, 1, 0.5, 0.6, true), k * 3 + 0.8, 0.16, cos(k * 2.1) * 0.5)
	save("mountain_wind", -27)
func mk_mitten_music() -> void: # a slow music-box waltz with sleigh bells
	var B := 0.5
	begin_loop(int(32000 * B * 3 * 16))
	var chords := [[48, 64, 67], [45, 60, 64], [41, 60, 65], [43, 59, 65], [48, 64, 67], [40, 59, 64], [41, 57, 60], [43, 59, 62], [45, 60, 64], [40, 59, 64], [41, 60, 65], [48, 60, 64], [38, 57, 65], [43, 59, 65], [48, 64, 67], [43, 59, 65]]
	var tune := [[0, 79], [2, 76], [3, 72], [5, 74], [6, 77], [8, 76], [9, 74], [12, 79], [14, 84], [15, 83], [17, 79], [18, 81], [20, 77], [21, 74], [24, 72], [25, 76], [26, 81], [27, 79], [29, 76], [30, 77], [32, 81], [33, 79], [36, 77], [37, 74], [38, 69], [39, 71], [41, 74], [42, 72]]
	for bar in 16:
		var t := bar * 3 * B
		mix(string_pluck(hz(chords[bar][0]), 1.4, 0.35, 5.0), t, 0.9, -0.15)
		for k in 2:
			for note in [1, 2]: mix(string_pluck(hz(chords[bar][note]), 0.8, 0.45, 8.0), t + (k + 1) * B, 0.34, 0.3 if note == 1 else -0.35)
		for k in 6: mix(hiss(0.07, 7200, 6400, 3.0, 1, 0.002, 55), t + k * B / 2, 0.16 if k % 2 == 0 else 0.08, 0.5)
	for note: Array in tune:
		mix(bell(hz(note[1]), 2.2, 3.2), note[0] * B, 0.3, 0.12); mix(bell(hz(note[1] + 12), 1.0, 6.0), note[0] * B + 0.012, 0.07, -0.3)
	room(0.24, 0.72); save("mitten_music", -20)
func mk_level_up() -> void: # a rising run and a sparkle
	begin(1.5)
	for i in 5: mix(bell(hz([67, 72, 76, 79, 84][i]), 0.9, 5.0), i * 0.085, 0.6)
	for i in 8: mix(bell(hz(91 + [0, 3, 5, 8, 5, 10, 8, 12][i]), 0.4, 11.0), 0.45 + i * 0.055, 0.14)
	room(0.18, 0.5); save("level_up", -18, 0.002, 0.15)
