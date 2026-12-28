class_name Gait
extends RefCounted
## Decides where feet go. A foot on the floor stays where it is while the body moves on, so it never slides.
## Everything is in the space of the character: +Z is forward, and the floor is at 0.

## One full step takes this many meters, and each foot is on the floor for this part of it.
var stride := 1.0
var duty := 0.6
## How high feet are lifted, and how far the toes point up on landing and down on leaving.
var lift := 0.08
var strike := 0.35
var push := 0.8
## Feet land a bit less far ahead when running.
var behind := 0.0
## Heels off the floor, all the time.
var tiptoe := 0.0
## The heel never comes up further than this while the toes are on the floor.
var steepest := 1.2
## The ankle never comes up further than this, so it stays well below the hip.
var highest := 1.0
## From the ankle: how far to the ball of the foot, how far to the heel, and how high the ankle is.
var ball := 0.1
var heel := 0.075
var ankle := 0.1
## A leg can not stretch further than this over the floor, away from where the foot stands at rest.
var longest := 1.0
## How many feet may be in the air to stand nicely again.
var most_at_once := 1

## Where in the step the first foot is: it lands at 0.
var phase := 0.0
## 0 standing, 1 walking.
var amount := 0.0
## Where each foot stands, how far it is turned, and how far it is through the air (below 0 is on the floor).
var spots := PackedVector3Array()
var turns := PackedFloat32Array()
var flights := PackedFloat32Array()
var homes := PackedVector3Array()
## When each foot lands, as a part of the step.
var delays := PackedFloat32Array()

var _starts := PackedVector3Array()
var _start_turns := PackedFloat32Array()
## What is shown: it follows the plan without ever jumping.
var _tips := PackedFloat32Array()
var _ankles := PackedVector3Array()
var _way := Vector3.BACK
var _was_walking := false


func _init(feet: PackedVector3Array, when: PackedFloat32Array) -> void:
	homes = feet
	delays = when
	spots = feet.duplicate()
	_starts = feet.duplicate()
	for i in feet.size():
		turns.append(0.0)
		_start_turns.append(0.0)
		flights.append(-1.0)


## "move" is how far the body went in this frame, "turn" how far it turned.
func update(delta: float, move: Vector3, turn: float) -> void:
	var far := move.length()
	var is_walking := far > 0.12 * delta
	if is_walking:
		_way = _way.lerp(move / far, minf(1.0, delta * 12.0)) if _was_walking else move / far
	amount = move_toward(amount, 1.0 if is_walking else 0.0, delta * 5.0)
	var long := stride * lerpf(0.65, 1.0, amount)
	if is_walking:
		if not _was_walking:
			phase = fposmod(duty - delays[0], 1.0)
		phase = fposmod(phase + far / long, 1.0)
	_was_walking = is_walking
	var in_air := 0
	for flight in flights:
		in_air += int(flight >= 0.0)
	var back := Basis(Vector3.UP, -turn)
	for i in spots.size():
		spots[i] = back * (spots[i] - move)
		_starts[i] = back * (_starts[i] - move)
		turns[i] -= turn
		_start_turns[i] -= turn
		var goal := homes[i]
		if is_walking:
			var air := (fposmod(phase - delays[i], 1.0) - duty) / (1.0 - duty)
			if flights[i] < 0.0 and (air >= 0.0 and air < 0.75 or spots[i].distance_to(goal) > minf(long, longest * 0.98)):
				_lift_off(i)
			if flights[i] >= 0.0:
				# Never faster than this, or a foot that starts late would jump ahead.
				flights[i] = clampf(air, flights[i], flights[i] + delta * 8.0) if air >= 0.0 else flights[i] + delta * 8.0
				goal += _way * long * (duty * (0.5 - behind) + (1.0 - duty) * (1.0 - minf(1.0, flights[i])))
		elif flights[i] >= 0.0:
			flights[i] += delta * 3.6
		elif in_air < most_at_once and (spots[i].distance_squared_to(goal) > 0.0009 or absf(turns[i]) > 0.3):
			_lift_off(i)
			in_air += 1
		if flights[i] >= 1.0:
			flights[i] = -1.0
			spots[i] = goal
			turns[i] = 0.0
		elif flights[i] >= 0.0:
			var eased := smoothstep(0.0, 1.0, flights[i])
			spots[i] = _starts[i].lerp(goal, eased)
			turns[i] = _start_turns[i] * (1.0 - eased)
		# After a sudden start, stop or turn the foot comes along instead of being left behind.
		var off := spots[i] - homes[i]
		if off.length() > longest:
			spots[i] = homes[i] + off.limit_length(longest)
	_show(delta, move, back)


func _show(delta: float, move: Vector3, back: Basis) -> void:
	var is_new := _ankles.is_empty()
	# In the air a foot has to be this much faster than the body.
	var far := maxf(3.5 * delta, 1.5 / (1.0 - duty) * move.length())
	for i in spots.size():
		var tip := _pitch(i)
		if is_new:
			_tips.append(tip)
			_ankles.append(_ankle(i, tip))
			continue
		_tips[i] = move_toward(_tips[i], tip, 13.0 * delta)
		var was := back * (_ankles[i] - move)
		var now := was.move_toward(_ankle(i, _tips[i]), far)
		now.y = maxf(now.y, _clear(_tips[i]))
		_ankles[i] = now


## How high the ankle is when the lowest point of the tipped foot touches the floor.
func _clear(tip: float) -> float:
	return ankle * cos(tip) + (ball if tip > 0.0 else -heel) * sin(tip)


func _lift_off(i: int) -> void:
	flights[i] = 0.0
	_starts[i] = spots[i]
	_start_turns[i] = turns[i]


## How far the foot is tipped: above 0 the heel is up, below 0 the toes.
func pitch(i: int) -> float:
	return _tips[i] if i < _tips.size() else _pitch(i)


func _pitch(i: int) -> float:
	var along := (spots[i].z - homes[i].z) / maxf(0.05, stride * duty * 0.5)
	var tip := push * pow(clampf((-along - 0.1) / 0.9, 0.0, 1.0), 1.4) - strike * clampf((along - 0.4) / 0.6, 0.0, 1.0)
	tip = tip * amount + tiptoe * (1.0 - 0.35 * clampf(-along, 0.0, 1.0))
	if flights[i] > 0.0:
		tip += 0.45 * push * sin(minf(1.0, flights[i] * 1.6) * PI) * (1.0 - flights[i])
	return minf(tip, steepest)


## Where the ankle is, with the foot rolling over its heel and ball.
func ankle_at(i: int) -> Vector3:
	return _ankles[i] if i < _ankles.size() else _ankle(i, _pitch(i))


func _ankle(i: int, tip: float) -> Vector3:
	var from := ball if tip > 0.0 else -heel
	var rolled := Vector3(0, _clear(tip), from + ankle * sin(tip) - from * cos(tip))
	if flights[i] > 0.0:
		# Through the air it turns around the ankle, not around the toes.
		rolled = rolled.lerp(Vector3(0, _clear(tip), 0), smoothstep(0.0, 0.4, flights[i]) * smoothstep(1.0, 0.6, flights[i]))
		rolled.y += lift * sin(PI * pow(flights[i], 0.8)) * maxf(0.35, amount)
	rolled.y = minf(rolled.y, highest)
	return spots[i] + Basis(Vector3.UP, turns[i]) * rolled


func foot_basis(i: int) -> Basis:
	return Basis(Vector3.UP, turns[i]) * Basis(Vector3.RIGHT, pitch(i))


## How high a hip may be for a leg this long to still reach its foot.
static func highest_hip(hip: Vector3, foot: Vector3, length: float) -> float:
	var x := hip.x - foot.x
	var z := hip.z - foot.z
	return foot.y + sqrt(maxf(0.0004, length * length - x * x - z * z))


## Bends a leg at the knee so its end reaches a point. "bend" is 1 for knees forward, -1 for backward.
static func reach(upper: Node3D, lower: Node3D, end: Node3D, to: Vector3, a: float, b: float, turned: Basis, bend := 1.0) -> void:
	var way := to - upper.position
	var far := clampf(way.length(), absf(a - b) + 0.01, a + b - 0.0005)
	way = way.normalized()
	var at_hip := acos(clampf((a * a + far * far - b * b) / (2.0 * a * far), -1.0, 1.0)) * bend
	var at_knee := (PI - acos(clampf((a * a + b * b - far * far) / (2.0 * a * b), -1.0, 1.0))) * bend
	var right := (-way).cross(Vector3.BACK).normalized()
	upper.basis = Basis(right, -way, right.cross(-way)) * Basis(Vector3.RIGHT, -at_hip)
	lower.basis = Basis(Vector3.RIGHT, at_knee)
	if end:
		end.basis = (upper.basis * lower.basis).inverse() * turned


## How far a character really went and turned since the last call, in its own space: [move, turn].
## "speed" is what its mover says, for characters that walk on the spot.
static func moved(who: Node3D, last: Transform3D, speed: float, delta: float) -> Array:
	if who.is_inside_tree() and last != Transform3D.IDENTITY:
		var now := who.global_transform
		var way := now.basis.inverse() * ((now.origin - last.origin) * Vector3(1, 0, 1))
		var turn := angle_difference(last.basis.get_euler().y, now.basis.get_euler().y)
		var far := (now.origin - last.origin).length()
		if far > speed * delta * 0.25 and far < maxf(speed * delta * 4.0, 0.02):
			return [way, turn]
		return [Vector3(0, 0, speed * delta / who.global_basis.z.length()), turn if absf(turn) < 0.4 else 0.0]
	return [Vector3(0, 0, speed * delta), 0.0]
