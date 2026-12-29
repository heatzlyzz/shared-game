class_name GooseModel
extends Node3D
## How a goose looks and moves. Somebody else decides where it goes. Faces +Z.

const MODEL := preload("res://shared/models/goose.glb")
const HIP := Vector3(0.085, 0.308, -0.06)
const THIGH := 0.145
const SHIN := 0.14
const LEGS := ["Leg", "Shin", "Foot"]
## How each pose bends the body, both halves of the neck and the head (0 is level), and how far the wings and the bill open.
const POSES := {
	"calm": [0.0, 0.02, -0.02, 0.0, 0.0, 0.0],
	"stare": [-0.05, -0.12, 0.1, 0.05, 0.12, 0.0],
	"nibble": [0.3, 1.12, 0.65, 1.25, 0.0, 0.12],
	"charge": [0.2, 0.85, 0.3, 0.04, 1.0, 0.42],
}
const MOODS := {"calm": "calm", "stare": "sly", "nibble": "sleepy", "charge": "angry"}

var face: Face
var pose := "calm"

var _parts := {}
var _body := Node3D.new()
var _gait := Gait.new(PackedVector3Array([Vector3(HIP.x, 0, HIP.z), Vector3(-HIP.x, 0, HIP.z)]), PackedFloat32Array([0.0, 0.5]))
var _last := Transform3D.IDENTITY
var _now := PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
var _time := randf() * 10.0
var _lean := 0.0
var _honk := 0.0


## Guards wear a collar with spikes. Some of the others have seen the crew at work, and wear a mask.
func _init(is_guard := false, has_mask := false) -> void:
	add_child(_body)
	var source: Node = MODEL.instantiate()
	for part: Node3D in source.find_children("*", "MeshInstance3D", true, false):
		part.owner = null
		part.get_parent().remove_child(part)
		var its_name := String(part.name)
		_parts[its_name] = part
		(self if LEGS.any(func(leg): return its_name.begins_with(leg)) else _body).add_child(part)
	source.free()
	face = Face.new(_parts, 0.95)
	for pair: Array in [["Beak", "Head"], ["Mask", "Head"], ["UnderL", "Head"], ["UnderR", "Head"], ["Head", "NeckB"], ["Collar", "NeckA"], ["NeckB", "NeckA"], ["FootL", "ShinL"], ["FootR", "ShinR"], ["ShinL", "LegL"], ["ShinR", "LegR"]]:
		if _parts.has(pair[0]):
			Face.hang(_parts[pair[0]], _parts[pair[1]])
	_parts["Collar"].visible = is_guard
	_parts["Mask"].visible = has_mask
	# Short legs and big flat feet, so every step is a whole performance.
	_gait.stride = 0.34
	_gait.duty = 0.6
	_gait.lift = 0.075
	_gait.strike = 0.4
	_gait.push = 0.5
	_gait.ball = 0.16
	_gait.heel = 0.02
	_gait.ankle = 0.04
	_gait.longest = 0.2
	_gait.highest = 0.16


func honk() -> void:
	_honk = 1.0


## "speed" is how fast it means to go, in meters per second.
func animate(delta: float, speed: float) -> void:
	_time += delta
	_honk = move_toward(_honk, 0.0, delta * 1.6)
	var went := Gait.moved(self, _last, speed, delta)
	if is_inside_tree():
		_last = global_transform
	_gait.stride = 0.34 if speed < 1.0 else 0.46
	_gait.update(delta, went[0], went[1])
	var weight := 1.0 - exp(-7.0 * delta)
	for i in _now.size():
		_now[i] = lerpf(_now[i], POSES[pose][i], weight)
	var amount := _gait.amount
	var step := sin((_gait.phase - _gait.duty * 0.5) * TAU + PI / 2.0)
	# The whole goose tips over the foot it stands on, and the tail tries to keep up.
	_lean = lerpf(_lean, step * amount, 1.0 - exp(-14.0 * delta))
	var height := HIP.y - 0.012 - 0.012 * amount - _now[4] * 0.018 + 0.02 * _honk * sin(_honk * PI)
	var hips := Basis(Vector3.BACK, -_lean * 0.17) * Basis(Vector3.UP, -_lean * 0.13)
	for i in 2:
		var hip := hips * Vector3(HIP.x - 2.0 * HIP.x * i, 0, 0) + Vector3(_lean * 0.03, 0, HIP.z)
		height = minf(height, Gait.highest_hip(hip, _gait.ankle_at(i), THIGH + SHIN - 0.002) - hip.y)
	for i in 2:
		var side: String = ["L", "R"][i]
		_parts["Leg" + side].position = hips * Vector3(HIP.x - 2.0 * HIP.x * i, 0, 0) + Vector3(_lean * 0.03, height, HIP.z)
		Gait.reach(_parts["Leg" + side], _parts["Shin" + side], _parts["Foot" + side], _gait.ankle_at(i), THIGH, SHIN, _gait.foot_basis(i), -1.0)
	var breath := sin(_time * 1.9)
	_body.basis = hips * Basis(Vector3.RIGHT, _now[0] - 0.12 * _honk)
	_body.position = Vector3(_lean * 0.03, height, HIP.z) - _body.basis * Vector3(0, 0.325, HIP.z)
	_body.scale = Vector3(1.0 + 0.012 * breath, 1.0 + 0.008 * breath, 1.0)
	_parts["Tail"].rotation = Vector3(0.12 * sin(_time * 0.9) - 0.25 * _now[4], _lean * 0.45 + _wag(), 0.0)
	_move_neck(amount, breath)
	_move_wings()
	face.mood = "angry" if _honk > 0.2 else MOODS[pose]
	face.update(delta)
	for side in ["L", "R"]:
		_parts["Brow" + side].rotation.z *= -0.3  # they frown well enough already
	face.head.rotation.z += _lean * 0.14


## A quick shake of the tail now and then, for no reason.
func _wag() -> float:
	return sin(_time * 24.0) * 0.22 * smoothstep(0.94, 0.98, sin(_time * 0.7))


func _move_neck(amount: float, breath: float) -> void:
	var jab := sin(_gait.phase * 2.0 * TAU) * 0.09 * amount
	var peck := 0.12 * sin(_time * 9.0) * smoothstep(0.75, 1.1, _now[1]) * float(pose == "nibble")
	var hiss := 0.03 * sin(_time * 31.0) * _now[4] * float(pose == "charge")
	var low := _now[1] + jab + peck + 0.015 * breath - 0.2 * _honk
	var high := _now[2] - jab * 1.6 + hiss + 0.12 * _honk
	_parts["NeckA"].rotation = Vector3(low, 0, _lean * 0.1)
	_parts["NeckB"].rotation = Vector3(high, 0, _lean * 0.08)
	face.nod = _now[3] - _now[0] - low - high - 0.3 * _honk
	_parts["Beak"].rotation.x = maxf(_now[5] + hiss * 2.0, 0.62 * smoothstep(0.0, 0.35, _honk) * (0.75 + 0.25 * sin(_time * 40.0)))


func _move_wings() -> void:
	var out := clampf(_now[4] + _honk * 0.7, 0.0, 1.0)
	var flap := sin(_time * 19.0) * 0.32 * smoothstep(0.4, 1.0, out)
	for side in ["L", "R"]:
		var way := 1.0 if side == "L" else -1.0
		_parts["Wing" + side].basis = Basis(Vector3.BACK, way * (0.42 * out + flap)) * Basis(Vector3.UP, way * -1.25 * out)
