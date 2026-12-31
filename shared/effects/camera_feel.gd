extends Node
## Gentle head bob, a dip when landing, and a slightly wider view when running outside.
## Only shifts the picture (h_offset, v_offset, fov), so aiming and carrying are not disturbed.

const BOB_UP := 0.014
const BOB_SIDE := 0.007
const RUN_FOV := 4.0
const SNEAK_FOV := -2.0
const MAX_DIP := 0.06
## Coming down hard after a fall goes deeper.
const THUD := 0.4
const FRIGHT_FOV := 14.0
const FRIGHT_SHAKE := 0.035

var player: Player

var _amount := 0.0
var _fov := 75.0
var _dip := 0.0
var _dip_speed := 0.0
var _air_time := 0.0
var _fall_speed := 0.0
var _deepest := MAX_DIP
## 1 right after a fright, and quickly calm again.
var _shiver := 0.0


func _ready() -> void:
	_fov = player.camera.fov
	player.startled.connect(func(strength: float): _shiver = maxf(_shiver, strength))
	player.landed.connect(func(drop: float, is_tough: bool):
		_deepest = MAX_DIP * 1.6 if is_tough else THUD
		_dip_speed += 1.5 if is_tough else minf(4.0 + drop, 8.0))


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var wide := SNEAK_FOV if player.is_sneaking else 0.0
	if player.third_person:
		wide = RUN_FOV * clampf(speed / Player.RUN_SPEED, 0.0, 1.0)
	_shiver = move_toward(_shiver, 0.0, delta * 1.5)
	wide -= FRIGHT_FOV * _shiver
	player.camera.fov = lerpf(player.camera.fov, _fov + wide, 1.0 - exp(-4.0 * delta))
	if player.third_person:
		return
	var walking := clampf(speed / Player.WALK_SPEED, 0.0, 1.0) if player.is_on_floor() else 0.0
	_amount = lerpf(_amount, walking, 1.0 - exp(-7.0 * delta))
	_land(delta)
	# Lowest when a foot comes down, highest halfway through the step.
	var step := player.stride * PI
	player.camera.v_offset = (pow(sin(step), 2.0) - 0.5) * BOB_UP * _amount - _dip - _limp(step)
	player.camera.h_offset = sin(step) * BOB_SIDE * _amount
	if _shiver > 0.0:
		var time := Time.get_ticks_msec() / 1000.0
		player.camera.h_offset += sin(time * 71.0) * FRIGHT_SHAKE * _shiver * _shiver
		player.camera.v_offset += sin(time * 53.0 + 1.0) * FRIGHT_SHAKE * _shiver * _shiver


## With a sore foot every other step sinks away.
func _limp(step: float) -> float:
	return Player.LIMP_DIP * minf(1.0, player.limp) * maxf(0.0, sin(step)) * _amount


func _land(delta: float) -> void:
	if player.is_on_floor():
		if _air_time > 0.12 and _fall_speed > 1.2:
			_dip_speed += minf(_fall_speed * 0.18, 0.9)
		_air_time = 0.0
		_fall_speed = 0.0
	else:
		_air_time += delta
		_fall_speed = -player.velocity.y
	# A soft spring back to normal.
	_dip_speed += (-_dip * 160.0 - _dip_speed * 20.0) * delta
	_deepest = move_toward(_deepest, MAX_DIP, delta * 0.5)
	_dip = clampf(_dip + _dip_speed * delta, -0.01, _deepest)
