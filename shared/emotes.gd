class_name Emotes
extends RefCounted
## Funny moves, for the crew and for whoever is watching. ALL is what the wheel shows, clockwise from the top.
## Every avatar has one of these. It blends the move in and out, and avatar.gd asks it where everything should go.

## "seconds" is how long it takes, "sound" is played at the start, "every" and "tap" are a sound that comes back.
const ALL := {
	"wave": {"name": "Wave", "seconds": 2.6, "sound": ""},
	"point": {"name": "Point", "seconds": 2.4, "sound": "whoosh"},
	"dance": {"name": "Silent victory dance", "seconds": 7.2, "sound": "", "every": 0.48, "tap": "tiptoe"},
	"chicken": {"name": "Chicken walk", "seconds": 5.6, "sound": "", "every": 0.7, "tap": "squeak"},
	"dead": {"name": "Play dead", "seconds": 40.0, "sound": "", "late": 0.95, "bump": "thud"},
	"facepalm": {"name": "Facepalm", "seconds": 3.0, "sound": "", "late": 0.35, "bump": "bonk"},
	"him": {"name": "It was him!", "seconds": 3.4, "sound": "whoosh"},
	"shush": {"name": "Shush", "seconds": 2.6, "sound": ""},
}
## Nobody chooses these: head over heels down the stairs, forwards or backwards.
const FALLS := {
	"tumble": {"seconds": 2.75, "sound": "whoosh", "every": 0.36, "tap": "bonk"},
	"zip": {"seconds": 12.0, "sound": "whoosh", "every": 0.62, "tap": "squeak"},
	"tumble_back": {"seconds": 2.75, "sound": "whoosh", "every": 0.36, "tap": "bonk"},
	"drop": {"seconds": 9.0, "sound": "slide"},
	"hero": {"seconds": 1.35, "sound": ""},
}
## Work for both hands. Not a funny move: the camera stays where it is.
const WORK := {"snow": {"seconds": 1.75}}
## Then the ball is big enough, and gets patted firm in front of the chest.
const PAT_FROM := 1.15
## When the rolling ends, when they start to get up, and when they stand.
const ROLL_SECONDS := 1.45
const DAZED_UNTIL := 2.05
const UP_AGAIN := 2.6
## A dance makes this much noise with every tap of the feet.
const DANCE_NOISE := 3.2
## Whoever wakes up needs longer to be sure about somebody who lies there like a rug.
const DEAD_DOUBT := 0.45
const RUG_LINES := ["Is that... a rug?", "Did I always have that carpet?", "Barbara? Is this yours?"]
const BLEND_SECONDS := 0.3
## Both arms up beside the head, as far as this body can.
const HANG := Vector4(-0.3, 3.0, -0.2, 0.12)
const FALL_SECONDS := 0.55

## What to show, or "" for nothing.
var goal := ""
## What is shown now, and how much of it.
var id := ""
var mix := 0.0

## Added to the hips, the upper body and the head.
var hips := Vector3.ZERO
var lean := Vector3.ZERO
var head := Vector3.ZERO
## How far each foot is lifted: left, right.
var feet := [Vector3.ZERO, Vector3.ZERO]
## 0 is standing, 1 is flat on the back.
var lying := 0.0
var mood := ""
## On the zipline: how far they tip over to the right (more than 1 is by one hand), and how far the feet swing back.
var tilt := 0.0
var swing := 0.0

var _time := 0.0
var _arms := {"L": Vector4.ZERO, "R": Vector4.ZERO}


## What there is to know about a move, also about a fall.
static func about(id: String) -> Dictionary:
	return ALL.get(id, FALLS.get(id, {}))


## Only moves that exist, for what friends send.
static func clean(from: Variant) -> String:
	return from if from is String and (ALL.has(from) or FALLS.has(from)) else ""


func update(delta: float) -> void:
	if id != goal:
		mix = move_toward(mix, 0.0, delta / BLEND_SECONDS)
		if mix == 0.0:
			id = goal
			_time = 0.0
	elif id != "":
		mix = move_toward(mix, 1.0, delta / BLEND_SECONDS)
	_time += delta
	hips = Vector3.ZERO
	lean = Vector3.ZERO
	head = Vector3.ZERO
	feet = [Vector3.ZERO, Vector3.ZERO]
	var wants_to_lie := 0.0
	mood = ""
	if id != "":
		_pose(_time)
		if id == "dead" and goal == id:
			wants_to_lie = clampf((_time - 0.45) / FALL_SECONDS, 0.0, 1.0)
	lying = move_toward(lying, wants_to_lie, delta / FALL_SECONDS)
	var part := smoothstep(0.0, 1.0, mix)
	hips *= part
	lean *= part
	head *= part
	feet = [feet[0] * part, feet[1] * part]


## Where an arm goes: forward, out, elbow forward, elbow in. "usual" is what it would do otherwise.
func arm(side: String, usual: Vector4) -> Vector4:
	return usual.lerp(_arms[side], smoothstep(0.0, 1.0, mix)) if id != "" else usual


## 1 when this hand has slipped off the zipline: the one on the low side.
func free_hand(side: String) -> float:
	return smoothstep(1.05, 1.3, tilt if side == "L" else -tilt)


## Falls over backwards, everything at once, around the heels.
func lie_down(parts: Array) -> void:
	if id.begins_with("tumble"):
		_roll(parts)
		return
	if lying <= 0.0:
		return
	# Falls faster and faster, and bounces once.
	var fallen := lying * lying
	var bounce := 0.05 * absf(sin((_time - 0.45 - FALL_SECONDS) * 9.0)) * exp(-(_time - 0.45 - FALL_SECONDS) * 6.0) if lying >= 1.0 else 0.0
	var tilt := Transform3D(Basis(Vector3.RIGHT, -PI / 2.0 * fallen), Vector3(0, 0.3 * fallen + bounce, 0.75 * fallen))
	for part: Node3D in parts:
		part.transform = tilt * part.transform


## Two somersaults, flat on the back with stars before the eyes, and up again.
func _roll(parts: Array) -> void:
	var way := 1.0 if id == "tumble" else -1.0
	var flat := way * TAU * 2.0 - PI / 2.0
	var rolled := 1.0 - pow(1.0 - clampf(_time / ROLL_SECONDS, 0.0, 1.0), 1.5)
	var up := smoothstep(DAZED_UNTIL, UP_AGAIN, _time)
	var angle := lerpf(flat * rolled, way * TAU * 2.0, up)
	# Rolls as a ball, with a hop for every bump.
	var low := smoothstep(0.0, 0.25, _time) * (1.0 - up)
	var hop := 0.13 * absf(sin(_time * 7.5)) * (1.0 - rolled)
	var middle := Vector3(0, 0.62, 0)
	var tilt := Transform3D(Basis(Vector3.RIGHT, angle), middle + Vector3(0, hop - 0.33 * low, 0)) * Transform3D(Basis.IDENTITY, -middle)
	for part: Node3D in parts:
		part.transform = tilt * part.transform


func _pose(t: float) -> void:
	var rest := Vector4(0.05, 0.12, -0.25, 0.0)
	_arms = {"L": rest, "R": rest}
	match id:
		"tumble", "tumble_back":
			var ball := 1.0 - smoothstep(ROLL_SECONDS - 0.3, ROLL_SECONDS, t)
			var dazed := smoothstep(ROLL_SECONDS, ROLL_SECONDS + 0.2, t) * (1.0 - smoothstep(DAZED_UNTIL, UP_AGAIN, t))
			for side in ["L", "R"]:
				var flail := sin(t * 19.0 + (0.0 if side == "L" else 2.0))
				_arms[side] = Vector4(-0.7, 1.3 + 0.5 * flail, -0.5, 0.2).lerp(Vector4(-0.05, 1.4, -0.15, 0.2), 1.0 - ball)
			lean = Vector3(0.5 * ball, 0, 0)
			feet = [Vector3(0, 0.16, 0.14) * ball, Vector3(0, 0.1, -0.06) * ball]
			head = Vector3(0.2 * ball, 0.0, 0.3 * sin(t * 8.0) * dazed)
			mood = "scared" if t < ROLL_SECONDS else "sleepy"
		"zip":
			# Hangs from the grips. The legs trail behind, and kick the more they tip over.
			var fear := clampf(absf(tilt) * 1.3 - 0.3, 0.0, 1.0)
			var tuck := clampf(-swing * 1.6, 0.0, 1.0)
			var kick := sin(t * lerpf(4.0, 12.0, fear)) * lerpf(0.03, 0.12, fear)
			var i := 0
			for side in ["L", "R"]:
				var free := free_hand(side)
				var way := 1.0 if side == "L" else -1.0
				_arms[side] = HANG.lerp(Vector4(-0.8 + 0.5 * sin(t * 13.0), 1.5 + 0.5 * cos(t * 11.0), -0.7, 0.1), free)
				var trail := Vector3(0.05 * way * fear - tilt * 0.05, 0.05 + kick * way, -0.2 - 0.05 * way - kick * way)
				feet[i] = trail.lerp(Vector3(0, 0.2, 0.3), tuck)
				i += 1
			lean = Vector3(0.05, 0, 0.12 * tilt)
			head = Vector3(-0.12 - 0.2 * tuck, 0.12 * sin(t * 1.7) * (1.0 - fear), 0.18 * tilt)
			mood = "scared" if fear > 0.3 else "happy"
		"drop":
			# Swims in the air.
			for side in ["L", "R"]:
				var turn := t * 15.0 + (0.0 if side == "L" else 2.4)
				_arms[side] = Vector4(-0.9 + 0.8 * sin(turn), 1.7 + 0.6 * cos(turn), -0.4, 0.1)
			var run := sin(t * 15.0)
			lean = Vector3(0.3, 0, 0.1 * sin(t * 9.0))
			feet = [Vector3(0.04, 0.12 + 0.1 * run, 0.16 * run), Vector3(-0.04, 0.12 - 0.1 * run, -0.16 * run)]
			head = Vector3(-0.3, 0, 0)
			mood = "scared"
		"hero":
			# One knee and one fist on the ground, one arm out behind. Then the head comes up, slowly.
			var up := smoothstep(0.95, 1.3, t)
			var look := smoothstep(0.35, 0.6, t)
			hips = Vector3(0, -0.23, -0.06) * (1.0 - up)
			lean = Vector3(0.85, 0.25, 0.0) * (1.0 - up)
			feet = [Vector3(0.05, 0, 0.17) * (1.0 - up), Vector3(-0.05, 0.03, -0.2) * (1.0 - up)]
			head = Vector3(lerpf(0.35, -0.55, look), -0.2, 0) * (1.0 - up)
			_arms["R"] = Vector4(-0.95, 0.1, -0.1, 0.0).lerp(rest, up)
			_arms["L"] = Vector4(0.7, 1.25, -0.1, 0.0).lerp(rest, up)
			mood = "sly"
		"snow":
			# Down on bent knees, both hands around a ball that grows on the ground.
			var turn := t * 9.0
			hips = Vector3(0.03 * sin(turn), -0.27 + 0.015 * sin(turn * 2.0), -0.14)
			lean = Vector3(0.95 + 0.06 * sin(turn), 0.1 * sin(turn), 0)
			head = Vector3(-0.45, -0.08 * sin(turn), 0)
			for side in ["L", "R"]:
				var round_ := turn + (0.0 if side == "L" else PI)
				_arms[side] = Vector4(-1.25 + 0.22 * sin(round_), 0.1 + 0.1 * cos(round_), -0.3 + 0.15 * cos(round_), -0.35)
			var up := smoothstep(PAT_FROM - 0.05, PAT_FROM + 0.28, t)
			var pat := absf(sin((t - PAT_FROM) * 13.0))
			hips *= 1.0 - up
			lean = lean.lerp(Vector3(0.1, 0, 0), up)
			head = head.lerp(Vector3(0.22, 0, 0.05 * pat), up)
			for side in ["L", "R"]:
				_arms[side] = _arms[side].lerp(Vector4(-0.8, 0.12 + 0.22 * pat, -0.8, -0.62), up)
			mood = "happy"
		"wave":
			_arms["L"] = Vector4(-0.45, 1.8, -0.15, 0.3 + 0.55 * sin(t * 10.0))
			lean.z = 0.08 + 0.05 * sin(t * 5.0)
			hips.x = -0.02
			head.z = -0.12
			mood = "happy"
		"point":
			var jab := exp(-fposmod(t, 0.8) * 5.0)
			_arms["L"] = Vector4(-1.5 - 0.12 * jab, 0.05, -0.1 - 0.35 * jab, 0.0)
			_arms["R"] = Vector4(0.2, 0.62, -0.75, -1.2)
			lean = Vector3(0.1 + 0.07 * jab, -0.2, 0)
			head.y = 0.15
			mood = "sly"
		"shush":
			_arms["L"] = Vector4(-1.2, 0.0, -1.4, -0.6)
			lean = Vector3(0.12, 0.12 * sin(t * 2.4), 0)
			hips.y = -0.03
			head = Vector3(0.05, 0.22 * sin(t * 2.4), 0)
			mood = "worried"
		"facepalm":
			var hit := smoothstep(0.15, 0.4, t)
			_arms["L"] = Vector4(-0.9, 0.5, -1.0, 0.0).lerp(Vector4(-1.9, -0.45, -0.75, 0.0), hit)
			lean = Vector3(0.16 * hit, 0.05 * sin(t * 5.0) * hit, 0)
			head = Vector3(0.24 * hit, 0.16 * sin(t * 5.0) * hit, 0)
			hips.y = -0.03 * hit
			mood = "sleepy"
		"him":
			# Points at somebody else with both arms, and looks away.
			var other := smoothstep(1.4, 1.75, t)
			_arms["L"] = Vector4(-0.25, 1.5, -0.05, 0.0).lerp(Vector4(-0.55, 0.2, -1.5, 0.75), other)
			_arms["R"] = Vector4(-1.35, -0.1, -0.35, -0.9).lerp(Vector4(-0.55, 0.2, -1.5, 0.75), other)
			lean = Vector3(0.0, 0.25, -0.1).lerp(Vector3(-0.06, 0, 0), other)
			head = Vector3(0, -0.45, 0).lerp(Vector3(0, 0.22 * sin(t * 9.0), 0.16), other)
			mood = "scared" if other < 0.5 else "worried"
		"dance":
			var beat := t * PI / 0.48
			var way := sin(beat)
			var part := int(t / 1.92) % 2
			hips = Vector3(0.05 * way, -0.045 - 0.03 * cos(beat * 2.0), 0)
			lean = Vector3(0.04, 0.24 * way, -0.1 * way)
			head = Vector3(0.1 * cos(beat * 2.0), 0, 0.12 * way)
			feet = [Vector3(0.02, 0.07, 0.05) * maxf(0.0, -way), Vector3(-0.02, 0.07, 0.05) * maxf(0.0, way)]
			if part == 0:
				# Pumps one fist after the other. Upper arms stay low: higher up, the end of the sleeve shows.
				_arms["L"] = Vector4(-0.3, 1.35 + 0.3 * way, -0.3, 1.35 - 0.3 * way)
				_arms["R"] = Vector4(-0.3, 1.35 - 0.3 * way, -0.3, 1.35 + 0.3 * way)
			else:
				# Rolls the lower arms around each other.
				for side in ["L", "R"]:
					var turn := beat * 1.5 + (0.0 if side == "L" else PI)
					_arms[side] = Vector4(-0.7 + 0.18 * sin(turn), 0.3, -1.05 + 0.25 * cos(turn), -0.25)
			mood = "happy"
		"chicken":
			var step := t * PI / 0.35
			var way := sin(step)
			var flap := sin(t * 17.0) * (1.0 if fposmod(t, 1.9) > 1.2 else 0.25)
			hips = Vector3(0.035 * way, -0.1 + 0.02 * cos(step * 2.0), -0.04)
			lean = Vector3(0.34, 0.1 * way, 0.05 * way)
			# The head stays behind, and then catches up.
			head = Vector3(-0.3 + 0.22 * sin(step * 2.0), 0.3 * signf(sin(t * 2.1)) * smoothstep(0.0, 0.2, absf(sin(t * 2.1))), 0)
			feet = [Vector3(0, 0.1, 0.05) * maxf(0.0, -way), Vector3(0, 0.1, 0.05) * maxf(0.0, way)]
			for side in ["L", "R"]:
				_arms[side] = Vector4(-0.15, 1.15 + 0.35 * flap, -0.3, -1.75)
			mood = "scared"
		"dead":
			# Clutches the heart, sways, and falls. A foot twitches now and then.
			var down := smoothstep(0.45, 1.0, t)
			_arms["L"] = Vector4(-0.8, 0.12, -1.35, -0.55).lerp(Vector4(-0.05, 1.45, -0.15, 0.25), down)
			_arms["R"] = Vector4(0.0, 0.9, -0.3, 0.2).lerp(Vector4(-0.05, 1.45, -0.15, 0.25), down)
			lean = Vector3(-0.12, 0.0, 0.14 * sin(t * 9.0)) * (1.0 - down)
			var twitch := maxf(0.0, sin(t * 21.0)) * float(fposmod(t, 3.6) > 3.1) * down
			feet = [Vector3(0, 0.05 * twitch, 0.04 * twitch), Vector3.ZERO]
			head = Vector3(-0.1, 0.0, 0.2 * down)
			mood = "scared" if t < 0.8 else "asleep"
