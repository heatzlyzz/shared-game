class_name ZipBalance
extends RefCounted
## How somebody on the zipline tips over. 0 is straight, 1 is all the way over to the right, -1 to the left.
## The further they lean, the faster it goes, and gusts push as well. Leaning against it helps more than leaning along hurts.

const PULL := 1.1
const STEER := 1.1
## The part of STEER that counts for the wrong key.
const WRONG_WAY := 0.45
const FOLLOW := 10.0
const GUST := 0.85
const GUST_SECONDS := 0.6
## A gust shows which way it goes this long before it comes.
const WARNING := 0.4
const FIRST := 0.55
const REST := Vector2(0.85, 1.15)
## In here it is a perfect ride.
const GREEN := 0.45
## Hanging by one hand: this many presses of the right key within this time.
const GRASP_SECONDS := 1.6
const PRESSES := 3
const RELAXED := 0.8

var tip := 0.0
var is_green := true
## 1 or -1 while a gust comes or blows, or 0.
var gust := 0.0
## Seconds left to get the second hand back, or below 0 with both hands on the grips.
var grasp := -1.0
var presses := 0
var has_fallen := false
var is_relaxed := false
var random := RandomNumberGenerator.new()

var _speed := 0.0
var _time := 0.0
var _next := FIRST
var _strength := 0.0
var _saves := 1


## "steer" is -1 for left and 1 for right, "pressed" the same but only in the moment a key goes down.
func step(delta: float, steer: float, pressed := 0.0) -> void:
	_time += delta
	if has_fallen:
		return
	if is_hanging():
		_hang_on(delta, pressed)
		return
	if _time >= _next - WARNING and gust == 0.0:
		# Mostly the way they lean already, or two gusts would put them straight again.
		gust = signf(tip) if absf(tip) > 0.35 and random.randf() < 0.75 else (1.0 if random.randf() < 0.5 else -1.0)
		_strength = random.randf_range(0.8, 1.0)
	var blown := _time - _next
	if blown > GUST_SECONDS:
		gust = 0.0
		_next = maxf(_time, _next + random.randf_range(REST.x, REST.y))
	var ease := RELAXED if is_relaxed else 1.0
	var push := gust * _strength * GUST * ease * sin(PI * clampf(blown / GUST_SECONDS, 0.0, 1.0))
	var help := 1.0 if steer * tip <= 0.0 else WRONG_WAY * (0.5 if is_relaxed else 1.0)
	_speed += (tip * PULL * ease + push + steer * STEER * help - _speed) * minf(1.0, FOLLOW * delta)
	tip = clampf(tip + _speed * delta, -1.0, 1.0)
	is_green = is_green and absf(tip) <= GREEN
	if absf(tip) >= 1.0:
		gust = 0.0
		if _saves <= 0:
			has_fallen = true
			return
		_saves -= 1
		presses = 0
		grasp = GRASP_SECONDS * (1.5 if is_relaxed else 1.0)


## An owl takes off right beside them.
func shove(side: float) -> void:
	if not is_hanging() and gust == 0.0:
		gust = side
		_strength = 1.0
		_next = _time + 0.05


func is_hanging() -> bool:
	return grasp >= 0.0


func _hang_on(delta: float, pressed: float) -> void:
	if pressed != 0.0 and signf(pressed) == -signf(tip):
		presses += 1
	if presses >= PRESSES:
		grasp = -1.0
		tip = 0.3 * signf(tip)
		_speed = 0.0
		_next = _time + REST.y
		return
	grasp -= delta
	has_fallen = grasp < 0.0
