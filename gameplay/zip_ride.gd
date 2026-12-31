class_name ZipRide
extends Node
## One ride on the zipline, on the computer of whoever rides: grab the grips, push off, stay upright, and in through the window.
## Friends see it through the emote "zip" and Player.tilt.

signal ended(has_arrived: bool)

const GRAB_SECONDS := 0.5
const SPEED := 2.75
const START_SECONDS := 0.9
## The last bit is slower, with the feet toward the window.
const ARRIVE := 0.86
const SLOW := 0.6
const HANGING_PACE := 0.45
const SWING_SECONDS := 0.42
const CLIMB_SECONDS := 0.55
## Near the window nobody tips over any more.
const SAFE_FROM := 0.93
const LET_GO := 1.3

## For tests: what the keys would say, called with the ride. Returns -1 to 1.
static var pilot := Callable()

var tree: TreeHouse
var player: Player
var balance := ZipBalance.new()
## How much of the cable lies behind them, from 0 to 1.
var part := 0.0
var bar: ZipBar

var _window: ClimbWindow
var _time := 0.0
var _from := Vector3.ZERO
var _turn := 0.0
var _end_turn := 0.0
var _landed := -1.0
var _last_steer := 0.0
var _has_met_owl := false


static func start(line: TreeHouse.Line, who: Player) -> ZipRide:
	var ride := ZipRide.new()
	ride.tree = line.tree
	ride.player = who
	ride._window = line.window
	ride._from = who.global_position
	ride._turn = line.tree.turn + PI
	ride._end_turn = atan2(-line.window.inward.x, -line.window.inward.z)
	ride.balance.is_relaxed = Modes.now() == "relaxed"
	line.tree.add_child(ride)
	who.begin_ride(ride)
	return ride


func _ready() -> void:
	bar = ZipBar.new()
	bar.balance = balance
	add_child(bar)


## Facing the window at the end.
func end_turn() -> float:
	return _end_turn


## Called by the player in every physics step.
func step(delta: float) -> void:
	_time += delta
	var grab := clampf(_time / GRAB_SECONDS, 0.0, 1.0)
	if _landed >= 0.0:
		_swing_in(delta)
		return
	var ramp := smoothstep(GRAB_SECONDS, GRAB_SECONDS + START_SECONDS, _time)
	if _time > GRAB_SECONDS:
		_steer(delta)
		if balance.has_fallen:
			_fall()
			return
		var pace := SPEED * maxf(0.12, ramp) * (HANGING_PACE if balance.is_hanging() else 1.0) * lerpf(1.0, SLOW, smoothstep(ARRIVE, 1.0, part))
		part = minf(1.0, part + pace * delta / tree.length())
	player.global_position = _from.lerp(tree.cable(part) + Vector3.DOWN * TreeHouse.HANG, smoothstep(0.0, 1.0, grab))
	player.rotation.y = lerp_angle(_turn, _end_turn, smoothstep(ARRIVE, 1.0, part))
	player.tilt = move_toward(player.tilt, _wanted_tilt(), delta * 6.0)
	bar.is_running = _time > GRAB_SECONDS
	if part >= 1.0:
		_landed = 0.0
		bar.finish(balance.is_green)


func _steer(delta: float) -> void:
	var steer := Input.get_axis("move_left", "move_right") if player.can_act else 0.0
	if pilot.is_valid():
		steer = pilot.call(self)
	steer = signf(steer) if absf(steer) > 0.3 else 0.0
	var pressed := steer if steer != _last_steer else 0.0
	_last_steer = steer
	if part > SAFE_FROM and not balance.is_hanging():
		balance.tip = move_toward(balance.tip, 0.0, delta * 1.5)
		return
	if not _has_met_owl and part > TreeHouse.OWL_AT - TreeHouse.OWL_WAKES:
		_has_met_owl = true
		balance.shove(tree.owl.side)
	balance.step(delta, steer, pressed)
	bar.steer = steer


## More than 1 shows as hanging by one hand.
func _wanted_tilt() -> float:
	if balance.is_hanging():
		return signf(balance.tip) * (1.5 - 0.06 * balance.presses)
	return balance.tip


## The feet swing up and in, then the hands let go.
func _swing_in(delta: float) -> void:
	_landed += delta
	player.tilt = move_toward(player.tilt, 0.0, delta * 3.0)
	if _landed < SWING_SECONDS:
		return
	var sill := Vector3(_window.global_position.x, _window.floor_y + ClimbWindow.SILL - 0.06, _window.global_position.z)
	player.end_ride()
	player.climb(PackedVector3Array([player.global_position, sill, sill + (_window.inside - sill).slide(Vector3.UP).limit_length(0.45), _window.inside]), CLIMB_SECONDS)
	Settings.win_trophy("window")
	player.rode_in.emit(balance.is_green)
	_end(true)


func _fall() -> void:
	var way := (tree.line_end() - tree.line_start()).slide(Vector3.UP).normalized()
	player.end_ride()
	player.drop(way * LET_GO)
	bar.finish(false)
	_end(false)


func _end(has_arrived: bool) -> void:
	set_physics_process(false)
	ended.emit(has_arrived)
	create_tween().tween_callback(queue_free).set_delay(1.4)
